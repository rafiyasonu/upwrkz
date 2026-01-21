import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

import '../../../../core/session/session.dart';
import '../../../../core/widgets/bottom_navigation/bottom_navigation bar.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';

class ActivityFeedScreen extends StatefulWidget {
  const ActivityFeedScreen({Key? key}) : super(key: key);

  @override
  State<ActivityFeedScreen> createState() => _ActivityFeedScreenState();
}

class _ActivityFeedScreenState extends State<ActivityFeedScreen>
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
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(70),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.12),
                blurRadius: 3,
                offset: const Offset(0, 3), // 👈 bottom shadow
              ),
            ],
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,

            leadingWidth: 40,
            leading: IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              icon: const Icon(Icons.arrow_back, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),

            titleSpacing: 12,
            title: const Text(
              "Looking for an Experienced Web Developer to Build a Modern Responsive Website",
              maxLines: 3,
              softWrap: true,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // TOP CARD
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsetsGeometry.fromSTEB(15, 30, 15, 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // _titleCard(),
                    _buildTabs(),
                    const SizedBox(height: 15),
                    tabIndex == 0
                        ? _buildDetailsContent() // <-- your existing UI
                        : _application(),
                  ],
                ),
              ),
            ),
          ),
        ],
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
          _tabItem("Details", 0),
          _verticalDivider(),
          _tabItem("Application", 1),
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

  Widget _buildDetailsContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _whiteCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle("Project description"),
              Divider(),
              SizedBox(height: 2),
              const Text(
                "I need a digital marketing specialist for my business "
                "social media marketing. I want a experienced digital "
                "marketer for my long term goals.",
                style: TextStyle(fontSize: 15),
              ),
              SizedBox(height: 10),
              const Row(
                children: [
                  Icon(Icons.access_time, size: 18, color: Colors.black54),
                  SizedBox(width: 6),
                  Text(
                    "Posted 3 days ago",
                    style: TextStyle(color: Colors.black54),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 15),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _statCard('Payment type', 'Fixed', Color(0xFF64BE43)),
              SizedBox(width: 10),
              _statCard('Experience level', 'Expert', Color(0xFF02A9E5)),
              SizedBox(width: 10),
              _statCard('Type of project', 'One time', Color(0xFFFFA91D)),
              SizedBox(width: 10),
              _statCard('No. of freelancer', '3', Color(0xFFFFA91D)),
            ],
          ),
        ),

        const SizedBox(height: 15),
        _whiteCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle("Skills"),
              Divider(),
              SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 12,
                children: [
                  _skillChip("Content Creation"),
                  _skillChip("Strategic Planning"),
                  _skillChip("Analytics & Optimization"),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 15),
        _whiteCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle("Activities on this job"),
              Divider(),
              SizedBox(height: 4),
              _activityRow("Proposals:", "5 to 10"),
              _activityRow("Invite:", "2"),
              _activityRow("Interview:", "1"),
              _activityRow("Hires:", "0"),
            ],
          ),
        ),

        const SizedBox(height: 15),
        _whiteCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle("Client details"),
              Divider(),
              SizedBox(height: 4),
              _clientRow(
                Icons.business,
                "Originate Soft Pvt. Ltd",
                Colors.blue,
              ),
              _clientRow(Icons.location_on, "India", Colors.red),
              _clientRow(Icons.verified, "Payment Verified", Colors.green),
              _clientRow(Icons.wallet, "\$1499.00 Spent", Colors.purple),
              _clientRow(
                Icons.file_copy,
                "167 Project posted • 74 hires",
                Colors.yellow,
              ),
              _clientRow(Icons.star, "4.4 rating • 239 reviews", Colors.orange),
            ],
          ),
        ),

        const SizedBox(height: 15),
        _whiteCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle("Attachments"),
              Divider(),
              SizedBox(height: 2),
              Row(
                children: const [
                  Icon(
                    Icons.insert_drive_file,
                    size: 40,
                    color: Colors.black54,
                  ),
                  SizedBox(width: 6),
                  Text("Project.pdf", style: TextStyle(fontSize: 18)),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 15),
        _whiteCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle("Screening questions"),
              Divider(),
              SizedBox(height: 6),
              Text("1. Are you experienced ?", style: TextStyle(fontSize: 15)),
              SizedBox(height: 8),
              Text(
                "2. How many years of experience do you have?",
                style: TextStyle(fontSize: 15),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _application() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _segmentedTabs(),
        const SizedBox(height: 15),

        /// TAB CONTENT
        SizedBox(
          height: 600, // adjust as needed
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildProposalsTab(),
              _buildArchiveTab(),
              _buildShortlistedTab(),
              _buildInterviewTab(),
              _buildInviteTab(),
              _buildHireTab(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _segmentedTabs() {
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
      child: Align(
        alignment: Alignment.centerLeft,
        child: TabBar(
          controller: _tabController,
          isScrollable: true,
          dividerColor: Colors.transparent,
          tabAlignment: TabAlignment.start,
          labelPadding: EdgeInsets.zero,
          indicator: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(10),
          ),
          labelColor: Colors.white,
          unselectedLabelColor: Colors.black87,
          tabs: const [
            Tab(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                child: Text('Proposals'),
              ),
            ),
            Tab(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                child: Text('Archive'),
              ),
            ),
            Tab(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                child: Text('Shortlisted'),
              ),
            ),
            Tab(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                child: Text('Interview'),
              ),
            ),
            Tab(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                child: Text('Invite'),
              ),
            ),
            Tab(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                child: Text('Hire'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProposalsTab() {
    return Column(
      children: [
        _applicantCard(
          name: "Rafiya Sheikh",
          role: "Sr. Mobile App Developer",
          profile: "assets/images/profileimg.png",
          flag: "assets/images/flag.png",
          status: "Hired",
          statusColor: AppColors.primary,
          rating: 4.4,
          price: 10.00,
        ),
        _applicantCard(
          name: "John Carter",
          role: "Full-Stack Developer",
          profile: "assets/images/profileimg.png",
          flag: "assets/images/flag.png",
          status: "Hired",
          statusColor: AppColors.primary,
          rating: 4.8,
          price: 18.00,
        ),
      ],
    );
  }

  Widget _buildArchiveTab() {
    return Column(
      children: [
        _applicantCard(
          name: "Amelia Rose",
          role: "UI/UX Designer",
          profile: "assets/images/profileimg.png",
          flag: "assets/images/flag.png",
          status: "Archived",
          statusColor: Colors.grey,
          rating: 4.2,
          price: 12.00,
        ),
      ],
    );
  }

  Widget _buildShortlistedTab() {
    return Column(
      children: [
        _applicantCard(
          name: "Michael Liam",
          role: "Flutter Developer",
          profile: "assets/images/profileimg.png",
          flag: "assets/images/flag.png",
          status: "Shortlisted",
          statusColor: Colors.blue,
          rating: 4.7,
          price: 15.00,
        ),
      ],
    );
  }

  Widget _buildInterviewTab() {
    return Column(
      children: [
        _applicantCard(
          name: "Sophia Bright",
          role: "Backend Engineer",
          profile: "assets/images/profileimg.png",
          flag: "assets/images/flag.png",
          status: "Interview",
          statusColor: Colors.purple,
          rating: 4.9,
          price: 22.00,
        ),
      ],
    );
  }

  Widget _buildInviteTab() {
    return Column(
      children: [
        _applicantCard(
          name: "David Wilson",
          role: "React Developer",
          profile: "assets/images/profileimg.png",
          flag: "assets/images/flag.png",
          status: "Invited",
          statusColor: Colors.teal,
          rating: 4.5,
          price: 13.00,
        ),
      ],
    );
  }

  Widget _buildHireTab() {
    return Column(
      children: [
        _applicantCard(
          name: "Rafiya Sheikh",
          role: "Sr. Mobile App Developer",
          profile: "assets/images/profileimg.png",
          flag: "assets/images/flag.png",
          status: "Hired",
          statusColor: AppColors.primary,
          rating: 4.4,
          price: 8.00,
        ),
      ],
    );
  }

  Widget _applicantCard({
    required String name,
    required String role,
    required String profile,
    required String flag,
    required String status,
    required Color statusColor,
    required double rating,
    required double price,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// PROFILE IMAGE
          Padding(
            padding: const EdgeInsetsGeometry.fromSTEB(12, 12, 0, 0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(40),
              child: Image.asset(
                profile,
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Padding(
                      padding: const EdgeInsetsGeometry.fromSTEB(0, 12, 0, 0),
                      child: Row(
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Image.asset(flag, width: 20, height: 20),
                        ],
                      ),
                    ),

                    /// STATUS TAG
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(0),
                          topRight: Radius.circular(0),
                          bottomLeft: Radius.circular(12),
                          bottomRight: Radius.circular(0),
                        ),
                      ),
                      child: Text(
                        status,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                Padding(
                  padding: const EdgeInsetsGeometry.fromSTEB(0, 0, 10, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        role,
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 10),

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

                const SizedBox(height: 10),

                /// RATING + PRICE
                Padding(
                  padding: const EdgeInsetsGeometry.fromSTEB(0, 0, 0, 12),
                  child: Row(
                    children: [
                      const Icon(Icons.star, size: 18, color: Colors.orange),
                      const SizedBox(width: 6),
                      Text(rating.toString()),

                      const SizedBox(width: 20),

                      const Icon(
                        Icons.attach_money_rounded,
                        size: 18,
                        color: Colors.pink,
                      ),
                      const SizedBox(width: 4),
                      Text("\$${price.toStringAsFixed(2)}/hr"),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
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
              Icon(
                Icons.contact_page_outlined,
                size: 20,
                color: Colors.black54,
              ),
              const SizedBox(width: 6),
              Text(
                "Proposal",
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
              Icon(Icons.list_alt_outlined, size: 20, color: Colors.black54),
              const SizedBox(width: 6),
              Text(
                "Shortlist",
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
              Icon(Icons.video_call_outlined, size: 20, color: Colors.black54),
              const SizedBox(width: 6),
              Text(
                "Interview",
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
              Icon(Icons.archive_outlined, size: 20, color: Colors.black54),
              const SizedBox(width: 6),
              Text(
                "Archive",
                style: TextStyle(
                  color: Colors.black54,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        PopupMenuItem(
          value: "Hire",
          child: Row(
            children: [
              Icon(Icons.work_outline, size: 20, color: Colors.black54),
              const SizedBox(width: 6),
              Text(
                "Interview",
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
              Icon(Icons.message_outlined, size: 20, color: Colors.black54),
              const SizedBox(width: 6),
              Text(
                "Message",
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
}
