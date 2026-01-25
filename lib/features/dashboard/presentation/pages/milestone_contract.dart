import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/widgets/milestone_contract/invoice_tab.dart';
import 'package:upwrkz/features/dashboard/presentation/pages/end_contract_screen.dart';
import 'package:upwrkz/features/dashboard/presentation/pages/milestone_details.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/buttons/full_width_button.dart';
import '../../../../core/widgets/chat_room/chat_room.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/milestone_contract/worklog _tab.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';

class MilestoneContract extends StatefulWidget {
  const MilestoneContract({
    Key? key,
    this.isHourly,
  }) : super(key: key);

  final bool? isHourly;

  @override
  State<MilestoneContract> createState() => _MilestoneContractState();
}

class _MilestoneContractState extends State<MilestoneContract>
    with SingleTickerProviderStateMixin {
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
    _loadMemberType();
    selectedDate = DateTime.now(); // Set default date to today
  }

  // Load member type from shared preferences
  Future<void> _loadMemberType() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      memberType = prefs.getString('member_type') ?? '';
    });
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
                          Text(
                            "Looking for an Experienced Web Developer to Build a Modern Responsive Website",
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
                      ? _buildBottomHourButtons()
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

  // Build bottom button for Work Logs tab (Freelancer)
  Widget _buildBottomHourButtons() {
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
              text: "+ Add Hour",
              icon: Icons.add_circle_outline,
              onPressed: _showAddHourBottomSheet,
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

  // ACTIVITY ROW
  Widget _activityRow(String title, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(fontSize: 15)),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      );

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

  Widget _getTabContent() {
    // For hourly contracts
    if (isHourly) {
      switch (tabIndex) {
        case 0: // Overview
          return _overviewContent();
        case 1: // Work Logs
          return WorklogsContent(); // Use the separate WorklogsContent widget
        case 2: // Messages & Files
          return _messageContent();
        case 3: // Terms
          return _termsContent();
       case 4: // Invoice
        return InvoiceTab(isHourly: isHourly);
        default:
          return _overviewContent();
      }
    } else {
      // For milestone contracts
      switch (tabIndex) {
        case 0: // Milestone
          return _milestonesContent();
        case 1: // Messages & Files
          return _messageContent();
        case 2: // Terms
          return _termsContent();
        default:
          return _milestonesContent();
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

  // OVERVIEW CONTENT (For Hourly Contracts)
  Widget _overviewContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// PROFILE IMAGE
              const Padding(
                padding: EdgeInsets.fromLTRB(15, 15, 0, 0),
                child: CircleAvatar(
                  radius: 22.5,
                  backgroundImage: AssetImage("assets/images/profileimg.png"),
                ),
              ),

              const SizedBox(width: 12),

              /// MAIN CONTENT
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// NAME + FLAG + STATUS BADGE
                    Padding(
                      padding: const EdgeInsets.fromLTRB(0, 15, 10, 0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Text(
                                "Rafiya Parween",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Image.asset(
                                "assets/images/flag.png",
                                width: 20,
                                height: 20,
                              ),
                            ],
                          ),

                          /// MENU BUTTON
                          GestureDetector(
                            onTapDown: (TapDownDetails details) {
                              _showInvoiceMenu(context, details.globalPosition);
                            },
                            child: const Icon(
                              Icons.more_vert,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.fromLTRB(0, 0, 10, 0),
                      child: Text(
                        "Mobile App Developer",
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 14,
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Budget/Stats Card for Hourly
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _activityRow("Hourly Rate", "\$12.00/hour"),
              _activityRow("This Week", "5hr 30min"),
              _activityRow("This Month", "45hr 15min"),
              _activityRow("Total Earned", "\$542.80"),
              _activityRow("Pending Payment", "\$66.00"),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Recent Work Log Summary
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: const Padding(
            padding: EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Recent Work Log",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 10),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: Color(0xFFEFFCE9),
                    child: Icon(Icons.access_time, color: Color(0xFF3FB85F)),
                  ),
                  title: Text(
                    "Jan 21, 2026 • 05:45 AM",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text("5hr 5min • Pending"),
                  trailing: Chip(
                    label: Text("Pending"),
                    backgroundColor: Colors.orangeAccent,
                  ),
                ),
              ],
            ),
          ),
        ),

        // End Contract Button for Hourly
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 15, 10, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "End Contract",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 10),
                FullWidthButton(
                  title: "End Contract",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const EndContractScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 15),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _milestonesContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// PROFILE IMAGE
              const Padding(
                padding: EdgeInsets.fromLTRB(15, 15, 0, 0),
                child: CircleAvatar(
                  radius: 22.5,
                  backgroundImage: AssetImage("assets/images/profileimg.png"),
                ),
              ),

              const SizedBox(width: 12),

              /// MAIN CONTENT
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// NAME + FLAG + STATUS BADGE
                    Padding(
                      padding: const EdgeInsets.fromLTRB(0, 15, 10, 0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Text(
                                "Rafiya Parween",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Image.asset(
                                "assets/images/flag.png",
                                width: 20,
                                height: 20,
                              ),
                            ],
                          ),

                          /// MENU BUTTON
                          GestureDetector(
                            onTapDown: (TapDownDetails details) {
                              _showInvoiceMenu(context, details.globalPosition);
                            },
                            child: const Icon(
                              Icons.more_vert,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.fromLTRB(0, 0, 10, 0),
                      child: Text(
                        "Mobile App Developer",
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 14,
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),
                  ],
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _activityRow("Budget", "\$12.00"),
              _activityRow("In Escrow", "\$12.00"),
              _activityRow("Milestones Paid:", "\$0"),
              _activityRow("Remaining", "\$12.00"),
              _activityRow("Total Spent", "\$0"),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 15, 10, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// MAIN CONTENT
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// NAME + FLAG + STATUS BADGE
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "End Contract",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      FullWidthButton(
                        title: "End Contract",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const EndContractScreen(),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 15),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        buildMilestonesSection(),
      ],
    );
  }

  void _showInvoiceMenu(BuildContext context, Offset position) async {
    final selected = await showMenu(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx,
        position.dy,
        position.dx,
        position.dy,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
      color: Colors.white,
      items: [
        PopupMenuItem(
          value: "view",
          child: Row(
            children: [
              const Icon(Icons.close, size: 20, color: Colors.black54),
              const SizedBox(width: 6),
              Text(
                "Close Project",
                style: TextStyle(
                  color: Colors.black54,
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
        PopupMenuItem(
          value: "accept",
          child: Row(
            children: [
              const Icon(Icons.add, size: 20, color: Colors.black54),
              const SizedBox(width: 6),
              Text(
                "New Contract",
                style: const TextStyle(
                  color: Colors.black54,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        PopupMenuItem(
          value: "reject",
          child: Row(
            children: [
              const Icon(Icons.error_outline, size: 20, color: Colors.black54),
              const SizedBox(width: 6),
              Text(
                "Make Dispute",
                style: const TextStyle(
                  color: Colors.black54,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    if (selected == null) return;

    if (selected == "view") {
      print("View Invoice");
    } else if (selected == "accept") {
      print("Accept Invoice");
    } else if (selected == "reject") {
      print("Reject Invoice");
    }
  }

  Widget _messageContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// PROFILE IMAGE
              const Padding(
                padding: EdgeInsets.fromLTRB(15, 15, 0, 0),
                child: CircleAvatar(
                  radius: 22.5,
                  backgroundImage: AssetImage("assets/images/profileimg.png"),
                ),
              ),

              const SizedBox(width: 12),

              /// MAIN CONTENT
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// NAME + FLAG + STATUS BADGE
                    Padding(
                      padding: const EdgeInsets.fromLTRB(0, 15, 10, 0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Text(
                                "Rafiya Parween",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Image.asset(
                                "assets/images/flag.png",
                                width: 20,
                                height: 20,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.fromLTRB(0, 0, 10, 0),
                      child: Text(
                        "Mobile App Developer",
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 14,
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        SizedBox(
          height: 500, // 🔥 give bounded height ONCE
          child: _messageTabs(),
        ),

        const SizedBox(height: 15),
      ],
    );
  }

  Widget _messageTabs() {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: TabBar(
              dividerColor: Colors.transparent,
              labelPadding: EdgeInsets.zero,
              indicator: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              labelColor: Colors.white,
              unselectedLabelColor: Colors.black87,
              tabs: const [
                Tab(
                  child: SizedBox(
                    height: 40,
                    child: Center(child: Text("Messages")),
                  ),
                ),
                Tab(
                  child: SizedBox(
                    height: 40,
                    child: Center(child: Text("Attachments")),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          /// ✅ Bounded by parent SizedBox
          Expanded(
            child: TabBarView(
              children: [ChatRoomWidget(), _attachmentstabContent()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _attachmentstabContent() {
    return Align(
      alignment: Alignment.topLeft,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            _fileItem(fileName: "Project.pdf", icon: Icons.insert_drive_file),
            const SizedBox(width: 12),
            _fileItem(fileName: "work.pdf", icon: Icons.insert_drive_file),
            const SizedBox(width: 12),
            _imageItem(
              fileName: "attachment_image.jpg",
              imagePath: "assets/images/attachment_image.jpg",
            ),
          ],
        ),
      ),
    );
  }

  Widget _fileItem({required String fileName, required IconData icon}) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 85,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(
            color: const Color(0xfff5f5f5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 40, color: Colors.grey.shade600),
              const SizedBox(height: 4),
              Text(
                fileName,
                style: const TextStyle(fontSize: 12),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),

        /// Delete (X)
        Positioned(
          top: -6,
          right: -6,
          child: GestureDetector(
            onTap: () {},
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, size: 12, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _imageItem({required String fileName, required String imagePath}) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 85,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(
            color: const Color(0xfff5f5f5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.asset(
                  imagePath,
                  width: 40,
                  height: 50,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                fileName,
                style: const TextStyle(fontSize: 12),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),

        /// Delete (X)
        Positioned(
          top: -6,
          right: -6,
          child: GestureDetector(
            onTap: () {},
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, size: 12, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _termsContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// PROFILE IMAGE
              const Padding(
                padding: EdgeInsets.fromLTRB(15, 15, 0, 0),
                child: CircleAvatar(
                  radius: 22.5,
                  backgroundImage: AssetImage("assets/images/profileimg.png"),
                ),
              ),

              const SizedBox(width: 12),

              /// MAIN CONTENT
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// NAME + FLAG + STATUS BADGE
                    Padding(
                      padding: const EdgeInsets.fromLTRB(0, 15, 10, 0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Text(
                                "Rafiya Parween",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Image.asset(
                                "assets/images/flag.png",
                                width: 20,
                                height: 20,
                              ),
                            ],
                          ),

                          /// MENU BUTTON
                          GestureDetector(
                            onTapDown: (TapDownDetails details) {
                              _showInvoiceMenu(context, details.globalPosition);
                            },
                            child: const Icon(
                              Icons.more_vert,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.fromLTRB(0, 0, 10, 0),
                      child: Text(
                        "Mobile App Developer",
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 14,
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),
                  ],
                ),
              ),
            ],
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Header Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Contract Info",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  const Text(
                    "Contract ID: 143",
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                ],
              ),

              const SizedBox(height: 12),
              Container(height: 1, color: Colors.grey.shade300),

              const SizedBox(height: 12),

              /// Your Feedback
              const Text(
                "Your feedback",
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              const Text(
                "Excellent work! The freelancer delivered the project on time",
                style: TextStyle(fontSize: 14),
              ),

              const SizedBox(height: 16),

              /// Freelancer Feedback
              const Text(
                "Freelancer feedback",
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              const Text(
                "Excellent work! The freelancer delivered the project on time",
                style: TextStyle(fontSize: 14),
              ),

              const SizedBox(height: 16),

              /// Contract Date
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    "Contract Date: ",
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  Expanded(
                    child: Text(
                      "2025-11-07 12:52:00",
                      style: TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              /// Description
              const Text(
                "Description",
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              const Text(
                "Excellent work! The freelancer delivered the project on time",
                style: TextStyle(fontSize: 14),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // --- Milestones Section UI ---
  Widget buildMilestonesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Milestones",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const Divider(color: Colors.black12),
              const SizedBox(height: 6),

              // CARD 1
              _milestoneCard(),
              const SizedBox(height: 10),
              // CARD 2
              _milestoneCard(),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ],
    );
  }

  Widget _milestoneCard() {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const MilestoneDetailsScreen(),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFEFFCE9), // light green
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    "1st Milestone",
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: 2),
                  Row(
                    children: [
                      Text(
                        "Budget: ",
                        style: TextStyle(
                          color: Colors.black54,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        "\$12.00",
                        style: TextStyle(color: Colors.black87, fontSize: 13),
                      ),
                      SizedBox(width: 16),
                      Text(
                        "Due date: ",
                        style: TextStyle(
                          color: Colors.black54,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        "19/11/2025",
                        style: TextStyle(color: Colors.black87, fontSize: 13),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Color(0xFF3FB85F),
            ),
          ],
        ),
      ),
    );
  }
}