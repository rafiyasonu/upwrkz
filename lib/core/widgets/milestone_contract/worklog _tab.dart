import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upwrkz/core/constants/colors.dart';
import '../../../Utils/auth_user.dart';
import '../../../features/contract/data/models/worklog_model.dart';

class WorklogsContent extends StatefulWidget {
  final String contractId;
  final bool refreshData;
  final VoidCallback? onRefreshRequested;

  const WorklogsContent({
    super.key,
    required this.contractId,
    this.refreshData = false,
    this.onRefreshRequested,
  });

  @override
  State<WorklogsContent> createState() => _WorklogsContentState();
}

class _WorklogsContentState extends State<WorklogsContent> {
  final TextEditingController reasonController = TextEditingController();
  final AuthUser _auth = AuthUser();
  String memberType = '';
  bool isLoading = true;
  List<WorkLog> allLogs = [];
  String? selectedLogId;
  bool _showRefreshMessage = false;
  
  // For checkbox selection in completed tab
  Set<String> selectedLogIds = {};
  bool isSelectAll = false;
  bool isBatchProcessing = false;
  
  // Track current tab
  int _currentTabIndex = 0;
  final List<String> _tabTypes = ['all', 'pending', 'completed', 'rejected'];

  @override
  void initState() {
    super.initState();
    _loadMemberType();
    _fetchWorkLogs(_tabTypes[_currentTabIndex]);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // You could add logic here if needed
  }

  @override
  void didUpdateWidget(WorklogsContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Refresh data when refreshData prop changes
    if (widget.refreshData != oldWidget.refreshData) {
      _fetchWorkLogs(_tabTypes[_currentTabIndex]);
      // Clear selections when refreshing
      selectedLogIds.clear();
      isSelectAll = false;
    }
  }

  // Add this method
  Future<void> refreshWorkLogs() async {
    await _fetchWorkLogs(_tabTypes[_currentTabIndex]);
    setState(() {
      _showRefreshMessage = true;
      selectedLogIds.clear();
      isSelectAll = false;
    });

    // Hide the message after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _showRefreshMessage = false;
        });
      }
    });
  }

  Future<void> _loadMemberType() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      memberType = prefs.getString('member_type') ?? '';
    });
  }

  Future<void> _fetchWorkLogs(String showType) async {
    setState(() => isLoading = true);

    final response = await _auth.callApi(
      method: "GET",
      api: "/workroom/worklog",
      extraQuery: {
        "contract_id": widget.contractId,
        "page": 1,
        "show": showType
      },
    );

    if (response != null && response['status'] == 1) {
      final list = response['response']?['data']?['list'] ?? [];

      setState(() {
        allLogs = List<WorkLog>.from(
          list.map((e) => WorkLog.fromJson(e)),
        );
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  // ---------------- ACCEPT WORKLOG ----------------
  Future<void> _acceptWorkLog(String logId) async {
    try {
      final response = await _auth.callApi(
        method: "CUSTOM_POST",
        api: "/workroom/workaction_hourly",
        data: {
          "sid": logId,
          "cid": widget.contractId,
          "action_type": 'accept',
          "pushtarget": '1', // ✅ Enable Push Notification
        },
        requireAuth: true,
      );

      if (response != null && response['status'] == 1) {
        // Refresh the worklogs list
        await _fetchWorkLogs(_tabTypes[_currentTabIndex]);

        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Work log approved successfully!"),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        final errorMessage =
            response?['response']?['message'] ?? "Failed to approve work log";
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Error approving work log"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // ---------------- REJECT WORKLOG ----------------
  Future<void> _rejectWorkLog(String logId, String reason) async {
    try {
      final response = await _auth.callApi(
        method: "CUSTOM_POST",
        api: "/workroom/workaction_hourly",
        data: {
          "sid": logId,
          "cid": widget.contractId,
          "action_type": 'deny',
          "reason": reason,
          "pushtarget": '1', // ✅ Enable Push Notification
        },
        requireAuth: true,
      );

      if (response != null && response['status'] == 1) {
        // Refresh the worklogs list
        await _fetchWorkLogs(_tabTypes[_currentTabIndex]);

        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Work log rejected successfully!"),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        final errorMessage =
            response?['response']?['message'] ?? "Failed to reject work log";
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Error rejecting work log"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // ---------------- NEW: BATCH PROCESS WORKLOGS ----------------
  Future<void> _batchProcessWorkLogs(String action) async {
    if (selectedLogIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Please select at least one work log to $action"),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      isBatchProcessing = true;
    });

    try {
      Map<String, dynamic> requestData = {
        "cid": widget.contractId,
        "pushtarget": '1', // ✅ Enable Push Notification
      };

      List<String> pidList = selectedLogIds.toList();
      for (int i = 0; i < pidList.length; i++) {
        requestData['plog[$i]'] = pidList[i];
      }
      print('Sending batch request data: $requestData');
      
      final response = await _auth.callApi(
        method: "CUSTOM_POST",
        api: "/workroom/create_invoice_hourly",
        data: requestData,
        requireAuth: true,
      );
  
      print('Batch API response: $response');

      await _fetchWorkLogs(_tabTypes[_currentTabIndex]);
      
      int selectedCount = selectedLogIds.length;
      
      setState(() {
        selectedLogIds.clear();
        isSelectAll = false;
      });

      if (mounted) {
        if (response != null && response['status'] == 1) {
          String message = "Invoice created for $selectedCount work log(s) successfully!";
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 3),
            ),
          );
        } else {
          final errorMessage = response?['response']?['message'] ?? "Failed to create invoice";
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    } catch (error) {
      print('Batch process error: $error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error creating invoice: $error"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        isBatchProcessing = false;
      });
    }
  }

  // ---------------- CONFIRM ACCEPT ----------------
  void _confirmAccept(BuildContext context, String logId) {
    selectedLogId = logId;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text("Approve Work Log"),
        content: const Text("Are you sure you want to approve this work log?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
            ),
            onPressed: () async {
              Navigator.pop(context);
              if (selectedLogId != null) {
                await _acceptWorkLog(selectedLogId!);
              }
            },
            child: const Text(
              "Approve",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- REJECT BOTTOM SHEET ----------------
  void _openRejectSheet(BuildContext context, String logId) {
    selectedLogId = logId;
    reasonController.clear();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 18,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Reject Work Log",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: reasonController,
              maxLines: 3,
              cursorHeight: 18,
              decoration: InputDecoration(
                hintText: "Enter rejection reason",
                hintStyle: const TextStyle(fontSize: 14, color: Colors.grey),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppColors.primary, width: 1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppColors.primary, width: 1.2),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Cancel"),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () async {
                      if (reasonController.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Please enter a rejection reason"),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }
                      Navigator.pop(context);
                      if (selectedLogId != null) {
                        await _rejectWorkLog(
                            selectedLogId!, reasonController.text.trim());
                      }
                    },
                    child: const Text(
                      "Submit",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- TOGGLE SELECTION ----------------
  void _toggleSelection(String logId) {
    setState(() {
      if (selectedLogIds.contains(logId)) {
        selectedLogIds.remove(logId);
      } else {
        selectedLogIds.add(logId);
      }
    });
  }

  // ---------------- TOGGLE SELECT ALL ----------------
  void _toggleSelectAll(List<WorkLog> logs) {
    setState(() {
      if (isSelectAll) {
        selectedLogIds.clear();
        isSelectAll = false;
      } else {
        selectedLogIds = Set.from(logs.map((log) => log.logId));
        isSelectAll = true;
      }
    });
  }

  // ---------------- BUILD ----------------
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        DefaultTabController(
          length: 4,
          child: SizedBox(
            height: 560,
            child: Column(
              children: [
                // Add refresh indicator
                if (_showRefreshMessage)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    color: Colors.green.withOpacity(0.1),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.refresh, size: 16, color: Colors.green),
                        SizedBox(width: 8),
                        Text(
                          "Work logs refreshed",
                          style: TextStyle(color: Colors.green),
                        ),
                      ],
                    ),
                  ),

                _worklogsInnerTabs(),
                
                // Batch action buttons (only for completed tab when items are selected AND is freelancer)
                if (selectedLogIds.isNotEmpty && _currentTabIndex == 2 && memberType == 'F')
                  _buildBatchActionBar(),
                
                const SizedBox(height: 10),
                Expanded(
                  child: isLoading
                      ? const Center(child: CircularProgressIndicator(color: AppColors.primary,))
                      : TabBarView(
                          children: [
                            _workLogList(context, allLogs, "All"),
                            _workLogList(context, allLogs, "Pending"),
                            _completedWorkLogList(context, allLogs),
                            _workLogList(context, allLogs, "Rejected"),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),

        // Add a floating refresh button
        if (!isLoading)
          Positioned(
            bottom: 20,
            right: 20,
            child: FloatingActionButton(
              onPressed: refreshWorkLogs,
              backgroundColor: AppColors.primary,
              mini: true,
              child: const Icon(Icons.refresh, color: Colors.white),
            ),
          ),
      ],
    );
  }

  // ---------------- BATCH ACTION BAR ----------------
  Widget _buildBatchActionBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: AppColors.primary.withOpacity(0.1),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "${selectedLogIds.length} selected",
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
          Row(
            children: [
              if (isBatchProcessing)
                const Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                  ),
                ),
              ElevatedButton.icon(
                onPressed: isBatchProcessing
                    ? null
                    : () {
                        _batchProcessWorkLogs('accept');
                      },
                label: const Text("Create Invoice" ,
                style: TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------- TABS ----------------
  Widget _worklogsInnerTabs() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: TabBar(
        isScrollable: true,
        dividerColor: Colors.transparent,
        labelColor: Colors.green,
        unselectedLabelColor: Colors.grey,
        labelStyle: const TextStyle(
          fontWeight: FontWeight.w700, // bold active tab
        ),
        indicator: const UnderlineTabIndicator(
          borderSide: BorderSide(
            color: Colors.green, // ✅ underline color
            width: 2,            // thickness
          ),
        ),
        labelPadding: EdgeInsets.symmetric(horizontal: 8),
        onTap: (index) {
          setState(() {
            _currentTabIndex = index;
            selectedLogIds.clear();
            isSelectAll = false;
          });
          _fetchWorkLogs(_tabTypes[index]);
        },
        tabs: const [
          Tab(text: "All"),
          Tab(text: "Pending"),
          Tab(text: "Completed"),
          Tab(text: "Rejected"),
        ],
      ),
    );
  }

  // NEW: Special widget for Completed tab with checkboxes
  Widget _completedWorkLogList(BuildContext context, List<WorkLog> logs) {
    // Filter completed logs from the API response
    List<WorkLog> completedLogs = logs.where((e) => e.isApproved).toList();
    
    if (completedLogs.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.only(bottom: 50),
          child: Text(
            "No Completed Work Logs",
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        // Select All checkbox header (only for freelancer)
        if (completedLogs.isNotEmpty && memberType == 'F')
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.grey[50],
            child: Row(
              children: [
                Checkbox(
                  value: isSelectAll,
                  onChanged: (value) {
                    _toggleSelectAll(completedLogs);
                  },
                  activeColor: AppColors.primary,
                ),
                const SizedBox(width: 8),
                const Text(
                  "Select All",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                Text(
                  "${completedLogs.length} items",
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(
              left: 2,
              right: 2,
              bottom: 20,
            ),
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 16),
              itemCount: completedLogs.length,
              itemBuilder: (context, index) {
                final log = completedLogs[index];
                bool isSelected = selectedLogIds.contains(log.logId);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _completedWorkLogCard(
                    context: context,
                    logId: log.logId,
                    title: log.title,
                    details: log.details,
                    date: log.regDate,
                    duration: log.formattedDuration,
                    startDate: log.startTime,
                    endDate: log.endTime,
                    isSelected: isSelected,
                    onSelectionChanged: () {
                      _toggleSelection(log.logId);
                    },
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  // NEW: Card widget for completed work logs with checkbox
  Widget _completedWorkLogCard({
    required BuildContext context,
    required String logId,
    required String title,
    required String details,
    required String date,
    required String duration,
    required String startDate,
    required String endDate,
    required bool isSelected,
    required VoidCallback onSelectionChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primary.withOpacity(0.05) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            spreadRadius: 2,
            offset: const Offset(0, 2),
          ),
        ],
        border: isSelected
            ? Border.all(
                color: AppColors.primary.withOpacity(0.3),
                width: 2,
              )
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Checkbox and Date row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (memberType == 'F') ...[
                Checkbox(
                  value: isSelected,
                  onChanged: (value) {
                    onSelectionChanged();
                  },
                  activeColor: AppColors.primary,
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      date,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Duration section with green background
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _completedInfo("Start Date", startDate),
                Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        duration,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      "Duration",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
                _completedInfo("End Date", endDate),
              ],
            ),
          ),

          // Details section
          if (details.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Details",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    details,
                    style: const TextStyle(
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // NEW: Info widget for completed tab
  Widget _completedInfo(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // Original work log list for other tabs
  Widget _workLogList(BuildContext context, List<WorkLog> logs, String tabName) {
    // Filter logs based on tab
    List<WorkLog> filteredLogs;
    switch (tabName) {
      case "Pending":
        filteredLogs = logs.where((e) => e.isPending).toList();
        break;
      case "Rejected":
        filteredLogs = logs.where((e) => e.isRejected).toList();
        break;
      case "All":
      default:
        filteredLogs = logs;
        break;
    }

    if (filteredLogs.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 50),
          child: Text(
            "No $tabName Work Logs",
            style: const TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(
        left: 2,
        right: 2,
        bottom: 20,
      ),
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 16),
        itemCount: filteredLogs.length,
        itemBuilder: (context, index) {
          final log = filteredLogs[index];

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _workLogCard(
              context: context,
              logId: log.logId,
              title: log.title,
              details: log.details,
              date: log.regDate,
              status: log.status,
              duration: log.formattedDuration,
              startDate: log.startTime,
              endDate: log.endTime,
              rejectReason: log.rejectReason,
              canApprove: log.isPending && memberType == 'C',
            ),
          );
        },
      ),
    );
  }

  // ---------------- CARD ----------------
  Widget _workLogCard({
    required BuildContext context,
    required String logId,
    required String title,
    required String details,
    required String date,
    required String status,
    required String duration,
    required String startDate,
    required String endDate,
    required String rejectReason,
    required bool canApprove,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            spreadRadius: 2,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with title and date
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
              Text(
                date,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Time information
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _info("Start", startDate),
                Column(
                  children: [
                    Text(
                      duration,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const Text(
                      "Total Hours",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
                _info("End", endDate),
              ],
            ),
          ),

          // Details
          if (details.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Details",
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    details,
                    style: const TextStyle(
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Rejection reason
          if (status == "2") ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Colors.red.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Submission Rejected",
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Reason: ${rejectReason.isNotEmpty ? rejectReason : "Not specified"}",
                    style: const TextStyle(
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Action buttons (only show if canApprove is true)
          if (canApprove) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _openRejectSheet(context, logId),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.grey[300]!),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text(
                      "Reject",
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _confirmAccept(context, logId),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text(
                      "Approve",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _info(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}