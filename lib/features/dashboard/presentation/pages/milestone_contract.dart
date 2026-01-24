import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/features/dashboard/presentation/pages/milestone_details.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/buttons/full_width_button.dart';
import '../../../../core/widgets/chat_room/chat_room.dart';
import '../../../../core/widgets/header/header.dart';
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
  bool get isHourly => widget.isHourly ?? false;// 1 = hourly, 0 = milestone
  List<String> get tabs {
    if (isHourly == 1) {
      return [
        "Overview"
        "Work Logs",
        "Message",
        "Terms",
        "Invoice",
      ];
    } else {
      return [
        "Milestone",
        "Message",
        "Terms",
      ];
    }
  }
  @override
  void initState() {
    super.initState();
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
              _scaffoldKey.currentState!.openDrawer(); // <<< OPEN SIDEBAR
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
          // TOP CARD
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsetsGeometry.fromSTEB(15, 15, 15, 15),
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
        ],
      ),
    );
  }

  // ACTIVITY ROW
  Widget _activityRow(String title, String value) => Padding(
    padding: EdgeInsets.only(bottom: 6),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: TextStyle(fontSize: 15)),
        Text(value, style: TextStyle(fontWeight: FontWeight.w600)),
      ],
    ),
  );

  Widget _buildTabs() {
    final tabs = [
      "Milestones",
      "Message",
      "Terms",
      if (isHourly) "Work Logs",
      if (isHourly) "Invoice",
    ];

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
    switch (tabIndex) {
      case 0:
        return _milestonesContent();
      case 1:
        return _messageContent();
      case 2:
        return _termsContent();
      case 3:
        return isHourly ? _worklogsContent() : const SizedBox();
      case 4:
        return isHourly ? _invoiceContent() : const SizedBox();
      default:
        return const SizedBox();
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
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// PROFILE IMAGE
              Padding(
                padding: const EdgeInsetsGeometry.fromSTEB(15, 15, 0, 0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(40),
                  child: Image.asset(
                    "assets/images/profileimg.png",
                    width: 45,
                    height: 45,
                    fit: BoxFit.cover,
                  ),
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
                      padding: const EdgeInsetsGeometry.fromSTEB(0, 15, 10, 0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Text(
                                "Rafiya Parween",
                                style: const TextStyle(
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
                      padding: const EdgeInsetsGeometry.fromSTEB(0, 0, 10, 0),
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
                offset: Offset(0, 3),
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
        SizedBox(height: 12),
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 6,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsetsGeometry.fromSTEB(10, 15, 10, 8),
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
                          Text(
                            "End Contract",
                            style: const TextStyle(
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
                          // Navigator.pop(context, {
                          //
                          // });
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
              Icon(Icons.close, size: 20, color: Colors.black54),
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
              Icon(Icons.add, size: 20, color: Colors.black54),
              const SizedBox(width: 6),
              Text(
                "New Contract",
                style: TextStyle(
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
              Icon(Icons.error_outline, size: 20, color: Colors.black54),
              const SizedBox(width: 6),
              Text(
                "Make Dispute",
                style: TextStyle(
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
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// PROFILE IMAGE
              Padding(
                padding: const EdgeInsetsGeometry.fromSTEB(15, 15, 0, 0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(40),
                  child: Image.asset(
                    "assets/images/profileimg.png",
                    width: 45,
                    height: 45,
                    fit: BoxFit.cover,
                  ),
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
                      padding: const EdgeInsetsGeometry.fromSTEB(0, 15, 10, 0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Text(
                                "Rafiya Parween",
                                style: const TextStyle(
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
                      padding: const EdgeInsetsGeometry.fromSTEB(0, 0, 10, 0),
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
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// PROFILE IMAGE
              Padding(
                padding: const EdgeInsetsGeometry.fromSTEB(15, 15, 0, 0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(40),
                  child: Image.asset(
                    "assets/images/profileimg.png",
                    width: 45,
                    height: 45,
                    fit: BoxFit.cover,
                  ),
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
                      padding: const EdgeInsetsGeometry.fromSTEB(0, 15, 10, 0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Text(
                                "Rafiya Parween",
                                style: const TextStyle(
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
                      padding: const EdgeInsetsGeometry.fromSTEB(0, 0, 10, 0),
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
                offset: Offset(0, 3),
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
              Divider(color: Colors.black12),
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

  Widget _worklogsContent() {
    return DefaultTabController(
      length: 4,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _worklogsinnerTabs(), // TabBar inside container

          SizedBox(
            height: 50,
            child: TabBarView(
              children: [
                _allContent(),
                _pendingContent(),
                _worklogsinvoiceContent(),
                _rejectedContent(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _worklogsTabs() {
    return DefaultTabController(
      length: 4, // number of tabs
      child: Column(
        children: [
          _worklogsinnerTabs(), // container with TabBar only

          SizedBox(
            height: 50,
            child: TabBarView(
              children: [
                _allContent(),
                _pendingContent(),
                _worklogsinvoiceContent(),
                _rejectedContent(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _worklogsinnerTabs() {
    return Container(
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
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        dividerColor: Colors.transparent,
        labelPadding: EdgeInsets.zero,
        indicatorPadding: EdgeInsets.zero,
        indicator: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(10),
        ),
        labelColor: Colors.white,
        unselectedLabelColor: Colors.black87,
        tabs: [
          _worklogtabItem("All"),
          _worklogtabItem("Pending"),
          _worklogtabItem("Invoice"),
          _worklogtabItem("Rejected"),
        ],
      ),
    );
  }

  Widget _worklogtabItem(String text) {
    return Tab(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Text(text),
      ),
    );
  }

  Widget _allContent() {
    return Center(
      child: Padding(
        padding: const EdgeInsetsGeometry.fromSTEB(0, 10, 0, 0),
        child: Text(
          "No Result",
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.red,
          ),
        ),
      ),
    );
  }

  Widget _pendingContent() {
    return Center(
      child: Padding(
        padding: const EdgeInsetsGeometry.fromSTEB(0, 10, 0, 0),
        child: Text(
          "No Result Found",
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.red,
          ),
        ),
      ),
    );
  }

  Widget _worklogsinvoiceContent() {
    return Center(
      child: Padding(
        padding: const EdgeInsetsGeometry.fromSTEB(0, 10, 0, 0),
        child: Text(
          "No Result Found here",
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.red,
          ),
        ),
      ),
    );
  }

  Widget _rejectedContent() {
    return Center(
      child: Padding(
        padding: const EdgeInsetsGeometry.fromSTEB(0, 10, 0, 0),
        child: Text(
          "No Result Found here now",
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.red,
          ),
        ),
      ),
    );
  }

  Widget _invoiceContent() {
    return DefaultTabController(
      length: 4,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _invoiceinnerTabs(), // TabBar inside container

          SizedBox(
            height: 50,
            child: TabBarView(
              children: [
                _invoiceallContent(),
                _invoicependingContent(),
                _invoiceinvoiceContent(),
                _invoicerejectedContent(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _invoiceTabs() {
    return DefaultTabController(
      length: 4, // number of tabs
      child: Column(
        children: [
          _invoiceinnerTabs(), // container with TabBar only

          SizedBox(
            height: 50,
            child: TabBarView(
              children: [
                _invoiceallContent(),
                _invoicependingContent(),
                _invoiceinvoiceContent(),
                _invoicerejectedContent(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _invoiceinnerTabs() {
    return Container(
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
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        dividerColor: Colors.transparent,
        labelPadding: EdgeInsets.zero,
        indicatorPadding: EdgeInsets.zero,
        indicator: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(10),
        ),
        labelColor: Colors.white,
        unselectedLabelColor: Colors.black87,
        tabs: [
          _invoicetabItem("All"),
          _invoicetabItem("Pending"),
          _invoicetabItem("Invoice"),
          _invoicetabItem("Rejected"),
        ],
      ),
    );
  }

  Widget _invoicetabItem(String text) {
    return Tab(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Text(text),
      ),
    );
  }

  Widget _invoiceallContent() {
    return Center(
      child: Padding(
        padding: const EdgeInsetsGeometry.fromSTEB(0, 10, 0, 0),
        child: Text(
          "No Result",
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.red,
          ),
        ),
      ),
    );
  }

  Widget _invoicependingContent() {
    return Center(
      child: Padding(
        padding: const EdgeInsetsGeometry.fromSTEB(0, 10, 0, 0),
        child: Text(
          "No Result Found",
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.red,
          ),
        ),
      ),
    );
  }

  Widget _invoiceinvoiceContent() {
    return Center(
      child: Padding(
        padding: const EdgeInsetsGeometry.fromSTEB(0, 10, 0, 0),
        child: Text(
          "No Result Found here",
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.red,
          ),
        ),
      ),
    );
  }

  Widget _invoicerejectedContent() {
    return Center(
      child: Padding(
        padding: const EdgeInsetsGeometry.fromSTEB(0, 10, 0, 0),
        child: Text(
          "No Result Found here now",
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.red,
          ),
        ),
      ),
    );
  }
}
