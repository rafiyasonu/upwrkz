import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/widgets/milestone_contract/invoice_tab.dart';
import '../../../../Utils/auth_user.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/milestone_contract/message_tab.dart';
import '../../../../core/widgets/milestone_contract/milestones_tab.dart';
import '../../../../core/widgets/milestone_contract/overview_tab.dart';
import '../../../../core/widgets/milestone_contract/term_tab.dart';
import '../../../../core/widgets/milestone_contract/worklog _tab.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';
import '../../data/models/overview_model.dart';

class MilestoneContract extends StatefulWidget {
  final String contractId;
  const MilestoneContract({
    Key? key,
    this.isHourly, required this.contractId,
  }) : super(key: key);

  final bool? isHourly;

  @override
  State<MilestoneContract> createState() => _MilestoneContractState();
}

class _MilestoneContractState extends State<MilestoneContract>
    with SingleTickerProviderStateMixin {
  ContractDetails? contract;
  bool isOverviewLoading = true;

  int selectedIndex = 0; // Profile tab active by default
  final navItems = buildNavItems();
  int tabIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int messageTabIndex = 0;
  int worklogsTabIndex = 0;
  bool get isHourly => widget.isHourly ?? false;

  // Member type variable
  String memberType = '';

  // Form variables for Add Hour
  DateTime? selectedDate;
  String title = '';
  String description = '';
  List<String> attachments = [];

  // Define tabs based on contract type
  List<String> get tabs {
    if (isHourly) {
      return [
        "Overview",
        "Work Logs",
        "Messages & Files",
        "Terms",
        "Invoice",
      ];
    } else {
      return [
        "Milestone",
        "Messages & Files",
        "Terms",
      ];
    }
  }

  @override
  void initState() {
    super.initState();
    print("🔥🔥🔥 THIS IS MY MilestoneContract FILE 🔥🔥🔥");
    print("🔥 contractId = ${widget.contractId}");
    _loadMemberType();
    _fetchOverview();
    selectedDate = DateTime.now(); // Set default date to today
  }

  // Load member type from shared preferences
  Future<void> _loadMemberType() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      memberType = prefs.getString('member_type') ?? '';
    });
  }
  Future<void> _fetchOverview() async {
    final auth = AuthUser();

    final response = await auth.callApi(
      method: "GET",
      api: "/workroom/overview",
      extraQuery: {
        "contract_id": widget.contractId,
      },
    );

    if (response != null && response['status'] == 1) {
      final parsed = WorkroomOverviewResponse.fromJson(response);

      setState(() {
        contract = parsed.data?.contractDetails;
        isOverviewLoading = false;
      });
    } else {
      setState(() => isOverviewLoading = false);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final maxIndex = isHourly ? 4 : 2;
    if (tabIndex > maxIndex) {
      setState(() => tabIndex = 0);
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant MilestoneContract oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (tabIndex >= tabs.length) {
      setState(() {
        tabIndex = 0;
      });
    }
  }

  // Show Add Hour bottom sheet
  void _showAddHourBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildAddHourBottomSheet(),
    );
  }

  // Build Add Hour bottom sheet component (Updated to match image)
  Widget _buildAddHourBottomSheet() {
    final dateStr = selectedDate != null
        ? "${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')}"
        : "Select Date";

    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Add Manual Hour",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: Colors.black54),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Start Date Section
            const Text(
              "Start Date:",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () async {
                final DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: selectedDate ?? DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2030),
                );
                if (picked != null && picked != selectedDate) {
                  setState(() {
                    selectedDate = picked;
                  });
                }
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Text(
                  dateStr,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade800,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Title Section
            const Text(
              "Title",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: TextField(
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: "Enter work title...",
                  hintStyle: TextStyle(
                    color: Colors.grey.shade600,
                  ),
                ),
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade800,
                ),
                onChanged: (value) {
                  setState(() {
                    title = value;
                  });
                },
              ),
            ),

            const SizedBox(height: 20),

            // End Date Section
            const Text(
              "End Date:",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () async {
                final DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: selectedDate ?? DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2030),
                );
                if (picked != null && picked != selectedDate) {
                  setState(() {
                    selectedDate = picked;
                  });
                }
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Text(
                  dateStr,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade800,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Description Section
            const Text(
              "Description",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: TextField(
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: "Describe your work...",
                  hintStyle: TextStyle(
                    color: Colors.grey.shade600,
                  ),
                ),
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade800,
                ),
                maxLines: 3,
                onChanged: (value) {
                  setState(() {
                    description = value;
                  });
                },
              ),
            ),

            const SizedBox(height: 20),

            // Duration Section
            const Text(
              "Duration:",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Text(
                "0 hr 0 min",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade800,
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Attachments Section
            const Text(
              "Attachments",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () {
                // Handle file selection
                print("Select file tapped");
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 30),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Colors.grey.shade300,
                    width: 2,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.cloud_upload,
                      size: 50,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      "Drag and Drop file here",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      "Or",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      "Click to select file",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.blue,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Show selected files
            if (attachments.isNotEmpty) ...[
              const SizedBox(height: 10),
              Column(
                children: attachments.map((file) => Container(
                  margin: const EdgeInsets.only(bottom: 5),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.insert_drive_file, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          file,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 16),
                        onPressed: () {
                          setState(() {
                            attachments.remove(file);
                          });
                        },
                      ),
                    ],
                  ),
                )).toList(),
              ),
            ],

            const SizedBox(height: 30),

            // Submit Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // Validate and submit
                  if (title.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please enter a title'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  if (selectedDate == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please select a date'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  // Handle add hour submission
                  final hourData = {
                    'date': dateStr,
                    'title': title,
                    'description': description,
                    'attachments': attachments,
                    'duration': '0 hr 0 min', // This should be calculated based on time inputs
                  };

                  print("Manual hour data: $hourData");

                  Navigator.pop(context);

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Manual hours added successfully!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  "Add Hours",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.backgroundColor,
      drawer: const Sidebar(),
      body: Column(
        children: [
          AppHeader(
            onMenuTap: () {
              _scaffoldKey.currentState!.openDrawer();
            },
            onNotificationTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificationScreen()),
              );
            },
            onLanguageTap: () {
              // Open language selection popup
            },
          ),
          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (isOverviewLoading)
                            const SizedBox(height: 20)
                          else
                            Text(
                              contract?.contractTitle ?? "Contract",
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                height: 1.3,
                              ),
                            ),
                          const SizedBox(height: 15),
                          _buildTabs(),
                          const SizedBox(height: 10),
                          _getTabContent(),
                        ],
                      ),
                    ),
                  ),
                ),

                // BOTTOM BUTTONS - Only show on Work Logs tab
                if (isHourly && tabIndex == 1)
                  memberType == 'F'
                      ? _buildBottomButtons()
                      : _buildBottomButtons(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Build bottom buttons for Work Logs tab (Client)
  Widget _buildBottomButtons() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Colors.grey.shade300, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _bottomButton(
              text: "+ Add Fund",
              icon: Icons.add_circle_outline,
              onPressed: () {
                print("Add Fund pressed");
                // Add Fund functionality
              },
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _bottomButton(
              text: "+ New Contract",
              icon: Icons.assignment_outlined,
              onPressed: () {
                print("New Contract pressed");
                // New Contract functionality
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomButton({
    required String text,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        elevation: 0,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return Container(
      height: 45,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.black12),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(tabs.length, (index) {
            return Row(
              children: [
                _tabItem(tabs[index], index),
                if (index != tabs.length - 1) _verticalDivider(),
              ],
            );
          }),
        ),
      ),
    );
  }

// First, update the _getTabContent() method to properly display InvoiceTab:
  Widget _getTabContent() {
    if (isHourly) {
      switch (tabIndex) {
        case 0:
          return OverviewTab(contractId: widget.contractId,);
        case 1:
          return WorklogsContent(contractId: widget.contractId);
        case 2:
          return MessagesTab(contractId: widget.contractId);
        case 3:
          return TermsTab(contractId: widget.contractId);
        case 4:
          return InvoiceTab(isHourly: isHourly);
        default:
          return const SizedBox();
      }
    } else {
      switch (tabIndex) {
        case 0:
          return MilestonesTab(contractId: widget.contractId);
        case 1:
          return MessagesTab(contractId: widget.contractId);
        case 2:
          return TermsTab(contractId: widget.contractId);
        default:
          return const SizedBox();
      }
    }
  }

  Widget _tabItem(String title, int index) {
    final bool isActive = tabIndex == index;

    return GestureDetector(
      onTap: () => setState(() => tabIndex = index),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              color: isActive ? AppColors.primary : Colors.black54,
            ),
          ),
        ),
      ),
    );
  }

  Widget _verticalDivider() {
    return Container(width: 1, height: 25, color: Colors.black12);
  }


}