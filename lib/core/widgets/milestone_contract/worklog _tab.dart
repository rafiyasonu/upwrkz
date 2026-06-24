import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/localization/t.dart';
import '../../../Utils/auth_user.dart';
import '../../../features/contract/data/models/worklog_model.dart';
import '../../../Utils/date_formatter.dart';

class WorklogsContent extends StatefulWidget {
  final String contractId;
  final bool refreshData;
  final VoidCallback? onRefreshRequested;
  final bool showAddHourButton;

  const WorklogsContent({
    super.key,
    required this.contractId,
    this.refreshData = false,
    this.onRefreshRequested,
    this.showAddHourButton = false,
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
        "show": showType,
      },
    );

    if (response != null && response['status'] == 1) {
      final list = response['response']?['data']?['list'] ?? [];

      setState(() {
        allLogs = List<WorkLog>.from(list.map((e) => WorkLog.fromJson(e)));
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
            SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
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
            SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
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
          String message =
              "Invoice created for $selectedCount work log(s) successfully!";

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 3),
            ),
          );
        } else {
          final errorMessage =
              response?['response']?['message'] ?? "Failed to create invoice";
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
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () async {
              Navigator.pop(context);
              if (selectedLogId != null) {
                await _acceptWorkLog(selectedLogId!);
              }
            },
            child: const Text("Approve", style: TextStyle(color: Colors.white)),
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
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 1,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 1.2,
                  ),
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
                          selectedLogId!,
                          reasonController.text.trim(),
                        );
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
                const SizedBox(height: 5),
                // Batch action buttons (only for completed tab when items are selected AND is freelancer)
                if (selectedLogIds.isNotEmpty &&
                    _currentTabIndex == 2 &&
                    memberType == 'F')
                  _buildBatchActionBar(),

                const SizedBox(height: 5),
                Expanded(
                  child: isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        )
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      color: Color(0xFF1D4ED8).withOpacity(0.1),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "${selectedLogIds.length} selected",
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Color(0xFF1D4ED8),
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
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF1D4ED8),
                    ),
                  ),
                ),
              ElevatedButton.icon(
                onPressed: isBatchProcessing
                    ? null
                    : () {
                        _batchProcessWorkLogs('accept');
                      },
                label: const Text(
                  "Create Invoice",
                  style: TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF1D4ED8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _worklogsInnerTabs() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: const Color.fromARGB(
          255,
          240,
          250,
          241,
        ), // Modern light track background
        borderRadius: BorderRadius.circular(10),
      ),
      child: SizedBox(
        height: 32, // Constrained decreased height
        child: TabBar(
          isScrollable: false, // Not scrollable
          dividerColor: Colors.transparent,
          labelColor: Colors.white,
          unselectedLabelColor: const Color.fromARGB(255, 64, 72, 84),
          labelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
          unselectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
          indicatorSize: TabBarIndicatorSize.tab,
          indicator: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: AppColors.primary,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.2),
                blurRadius: 3,
                offset: const Offset(0, 1.5),
              ),
            ],
          ),
          labelPadding: EdgeInsets.zero,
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
      ),
    );
  }

  // NEW: Special widget for Completed tab with checkboxes
  Widget _completedWorkLogList(BuildContext context, List<WorkLog> logs) {
    // Filter completed logs from the API response
    List<WorkLog> completedLogs = logs.where((e) => e.isApproved).toList();

    if (completedLogs.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 0),
        alignment: Alignment.center,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t('no_work_logs', fallback: "No Work Logs"),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.showAddHourButton
                        ? t(
                            'no_work_logs_description',
                            fallback:
                                "You haven't added any work logs for this project. Would you like to add a work log?",
                          )
                        : t(
                            'no_work_logs_till_yet',
                            fallback:
                                "There is no work logs, No contract found",
                          ),
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                      height: 1.4,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 90,
              height: 90,
              child: CustomPaint(painter: _ClipboardIllustrationPainter()),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Select All checkbox header (only for freelancer)
        if (completedLogs.isNotEmpty && memberType == 'F')
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 1),
            color: Colors.transparent,
            child: Row(
              children: [
                Checkbox(
                  value: isSelectAll,
                  onChanged: (value) {
                    _toggleSelectAll(completedLogs);
                  },

                  activeColor: Color(0xFF1D4ED8),
                ),
                const SizedBox(width: 0),
                const Text(
                  "Select All",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsetsGeometry.fromSTEB(0, 0, 5, 0),
                  child: Text(
                    "${completedLogs.length} items",
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(left: 2, right: 2, bottom: 20),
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
      padding: const EdgeInsetsDirectional.fromSTEB(12, 0, 12, 12),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFFEFF6FF) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? const Color(0xFF3B82F6) : const Color(0xFFEEEEEE),
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Checkbox and Date row
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (memberType == 'F') ...[
                Checkbox(
                  value: isSelected,
                  onChanged: (value) {
                    onSelectionChanged();
                  },
                  activeColor: const Color(0xFF1D4ED8),
                ),
                const SizedBox(width: 0),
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
                      DateFormatter.formatDateTime(date),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF1976D2),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),

          // Duration section with blue background
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _completedInfo("Start Date", startDate),
                Column(
                  children: [
                    const Text(
                      "Duration",
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      duration,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1D4ED8),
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
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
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
                      color: Color(0xFF1D4ED8),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    details,
                    style: const TextStyle(fontSize: 14, color: Colors.black54),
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
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  // Original work log list for other tabs
  Widget _workLogList(
    BuildContext context,
    List<WorkLog> logs,
    String tabName,
  ) {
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
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 0),
        alignment: Alignment.center,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t('no_work_logs', fallback: "No Work Logs"),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.showAddHourButton
                        ? t(
                            'no_work_logs_description',
                            fallback:
                                "You haven't added any work logs for this project. Would you like to add a work log?",
                          )
                        : t(
                            'no_work_logs_till_yet',
                            fallback:
                                "You don't have any work logs for this project, No contract found",
                          ),
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                      height: 1.4,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 90,
              height: 90,
              child: CustomPaint(painter: _ClipboardIllustrationPainter()),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(left: 2, right: 2, bottom: 20),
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
    final Color accentBgColor;
    final Color accentTextColor;
    final Color dateTextColor;

    if (_currentTabIndex == 1) {
      // Pending -> Orangish
      accentBgColor = const Color.fromARGB(255, 254, 243, 227);
      accentTextColor = const Color(0xFFE65100);
      dateTextColor = const Color(0xFFEF6C00);
    } else if (_currentTabIndex == 2) {
      // Completed -> Blueish
      accentBgColor = const Color.fromARGB(255, 235, 245, 255);
      accentTextColor = const Color(0xFF1565C0);
      dateTextColor = const Color(0xFF1976D2);
    } else if (_currentTabIndex == 3) {
      // Rejected -> Reddish
      accentBgColor = const Color.fromARGB(255, 255, 235, 235);
      accentTextColor = const Color(0xFFC62828);
      dateTextColor = const Color(0xFFD32F2F);
    } else {
      // All -> Greenish
      accentBgColor = const Color.fromARGB(255, 239, 253, 239);
      accentTextColor = AppColors.primary;
      dateTextColor = const Color(0xFF2E7D32);
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEEEEEE), width: 1),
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
                DateFormatter.formatDateTime(date),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: dateTextColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Time information
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: accentBgColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _info("Start", startDate),
                Column(
                  children: [
                    const Text(
                      "Total Hours",
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      duration,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: accentTextColor,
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
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: accentBgColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Details",
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: accentTextColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(details, style: const TextStyle(fontSize: 13)),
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
                    style: const TextStyle(fontSize: 13),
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
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _ClipboardIllustrationPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // 1. Draw soft leaves/accents in background bottom-right
    final leafPaint = Paint()
      ..color = const Color(0xFFC8E6C9).withOpacity(0.4)
      ..style = PaintingStyle.fill;

    // Draw leaf 1
    final leaf1Path = Path();
    leaf1Path.moveTo(size.width * 0.8, size.height * 0.85);
    leaf1Path.quadraticBezierTo(
      size.width * 0.95,
      size.height * 0.65,
      size.width * 0.95,
      size.height * 0.5,
    );
    leaf1Path.quadraticBezierTo(
      size.width * 0.8,
      size.height * 0.65,
      size.width * 0.8,
      size.height * 0.85,
    );
    canvas.drawPath(leaf1Path, leafPaint);

    // Draw leaf 2
    final leaf2Path = Path();
    leaf2Path.moveTo(size.width * 0.75, size.height * 0.85);
    leaf2Path.quadraticBezierTo(
      size.width * 0.9,
      size.height * 0.75,
      size.width * 0.9,
      size.height * 0.6,
    );
    leaf2Path.quadraticBezierTo(
      size.width * 0.75,
      size.height * 0.7,
      size.width * 0.75,
      size.height * 0.85,
    );
    canvas.drawPath(leaf2Path, leafPaint);

    // 2. Draw Clipboard Board
    final boardPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final boardBorderPaint = Paint()
      ..color = const Color(0xFFC8E6C9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final RRect boardRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.15,
        size.height * 0.15,
        size.width * 0.55,
        size.height * 0.75,
      ),
      const Radius.circular(8),
    );
    canvas.drawRRect(boardRect, boardPaint);
    canvas.drawRRect(boardRect, boardBorderPaint);

    // 3. Draw Clip on Top
    final clipPaint = Paint()
      ..color = const Color(0xFF78909C)
      ..style = PaintingStyle.fill;

    final clipRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.32,
        size.height * 0.1,
        size.width * 0.21,
        size.height * 0.08,
      ),
      const Radius.circular(2),
    );
    canvas.drawRRect(clipRect, clipPaint);

    // 4. Draw list items inside clipboard
    final activePaint = Paint()
      ..color = const Color(0xFF4CAF50)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final activeFillPaint = Paint()
      ..color = const Color(0xFF4CAF50)
      ..style = PaintingStyle.fill;

    final inactivePaint = Paint()
      ..color = const Color(0xFFB0BEC5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final linePaint = Paint()
      ..color = const Color(0xFFECEFF1)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3;

    final activeLinePaint = Paint()
      ..color = const Color(0xFF37474F)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3;

    double startY = size.height * 0.3;
    double spacing = size.height * 0.14;

    for (int i = 0; i < 4; i++) {
      double y = startY + i * spacing;
      if (i == 0) {
        // Active item
        canvas.drawCircle(Offset(size.width * 0.28, y), 4.5, activePaint);
        canvas.drawCircle(Offset(size.width * 0.28, y), 2, activeFillPaint);
        canvas.drawLine(
          Offset(size.width * 0.38, y),
          Offset(size.width * 0.62, y),
          activeLinePaint,
        );
      } else {
        // Inactive item
        canvas.drawCircle(Offset(size.width * 0.28, y), 4.5, inactivePaint);
        canvas.drawLine(
          Offset(size.width * 0.38, y),
          Offset(size.width * 0.62, y),
          linePaint,
        );
      }
    }

    // 5. Draw Question mark chat bubble on top-right
    final bubblePaint = Paint()
      ..color = const Color(0xFFA5D6A7)
      ..style = PaintingStyle.fill;

    // Bubble body circle
    canvas.drawCircle(
      Offset(size.width * 0.72, size.height * 0.22),
      12,
      bubblePaint,
    );

    // Little triangle path for tail
    final bubbleTailPath = Path();
    bubbleTailPath.moveTo(size.width * 0.65, size.height * 0.25);
    bubbleTailPath.lineTo(size.width * 0.6, size.height * 0.32);
    bubbleTailPath.lineTo(size.width * 0.72, size.height * 0.3);
    bubbleTailPath.close();
    canvas.drawPath(bubbleTailPath, bubblePaint);

    // Draw question mark text inside bubble
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    textPainter.text = const TextSpan(
      text: '?',
      style: TextStyle(
        color: Colors.white,
        fontSize: 14,
        fontWeight: FontWeight.bold,
      ),
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        size.width * 0.72 - textPainter.width / 2,
        size.height * 0.22 - textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
