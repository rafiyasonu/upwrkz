import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

import '../../../../core/widgets/bottom_navigation/bottom_navigation bar.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';

class MilestoneContract extends StatefulWidget {
  const MilestoneContract({Key? key}) : super(key: key);

  @override
  State<MilestoneContract> createState() => _MilestoneContractState();
}

class _MilestoneContractState extends State<MilestoneContract>
    with SingleTickerProviderStateMixin {
  int selectedIndex = 0; // Profile tab active by default
  final navItems = buildNavItems();
  int tabIndex = 0;
  late TabController _tabController;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging == false) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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
            onNotificationTap: () {},
            onLanguageTap: () {
              // Open language selection popup
            },
          ),
          // TOP CARD
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsetsGeometry.fromSTEB(15, 25, 15, 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle(
                      "Looking for an Experienced Web Developer to Build a Modern Responsive Website",
                    ),
                    const SizedBox(height: 15),
                    _buildTabs(),
                    const SizedBox(height: 10),
                    (tabIndex == 0)
                        ? _milestonesContent()
                        : (tabIndex == 1)
                        ? _messageContent()
                        : _termsContent(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNavigationBar(
        selectedIndex: selectedIndex,
        items: navItems,
        onItemSelected: (index) {
          setState(() => selectedIndex = index);
        },
      ),
    );
  }

  // TITLE CARD
  Widget _titleCard() {
    return _whiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            "Looking for an Experienced Web Developer to Build a Modern Responsive Website",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          Divider(),
          SizedBox(height: 2),
          Text(
            "Employee Learning & Development,\nEducation & Training",
            style: TextStyle(fontSize: 14, color: Colors.black54),
          ),
          SizedBox(height: 12),
          Text(
            "Fixed Budget:  \$100.00",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  // COMMON WHITE CARD
  Widget _whiteCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  // SECTION TITLE
  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 0),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
    );
  }

  // SKILL CHIP
  Widget _skillChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: Colors.green),
      ),
      child: Text(text, style: const TextStyle(color: Colors.green)),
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

  // CLIENT ROW
  Widget _clientRow(IconData icon, String text, Color iconColor) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      children: [
        Icon(icon, size: 20, color: iconColor), // <-- custom color added
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 15))),
      ],
    ),
  );

  Widget _buildTabs() {
    return Container(
      height: 45,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.black12),
      ),
      child: Row(
        children: [
          _tabItem("Milestones", 0),
          _verticalDivider(),
          _tabItem("Message", 1),
          _verticalDivider(),
          _tabItem("Terms", 2),
        ],
      ),
    );
  }

  Widget _tabItem(String title, int index) {
    final bool isActive = tabIndex == index;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => tabIndex = index),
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

  Widget _statCard(String title, String value, Color color) {
    return Container(
      width: 110, // optional: keeps slider consistent
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.black87,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.left,
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              color: color,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.left,
          ),
        ],
      ),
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
                      padding: const EdgeInsetsGeometry.fromSTEB(
                        0,
                        15,
                        10,
                        0,
                      ),                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Text(
                                "Rafiya Parween",
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Image.asset("assets/images/flag.png", width: 20, height: 20),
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
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(2),
      ),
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
                    fontSize: 16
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
      children: [Text("message"), const SizedBox(height: 15)],
    );
  }

  Widget _termsContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [Text("message"), const SizedBox(height: 15)],
    );
  }
}

// ---------- Activity Row ----------
class _activityRow extends StatelessWidget {
  final String title;
  final String value;

  const _activityRow(this.title, this.value, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontSize: 15)),
          Text(value,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
