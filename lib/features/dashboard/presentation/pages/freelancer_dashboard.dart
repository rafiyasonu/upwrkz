import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/features/dashboard/presentation/pages/activity_feed_list.dart';
import 'package:upwrkz/features/dashboard/presentation/pages/activity_feed_screen.dart';
import 'package:upwrkz/features/dashboard/presentation/pages/bid_list.dart';
import 'package:upwrkz/features/sidebar_menu_screens/presentation/pages/notification.dart';

import '../../../../Utils/auth_user.dart';
import '../../../../Utils/date_formatter.dart';
import '../../../../core/session/session.dart';
import '../../../../core/widgets/bottom_navigation/bottom_navigation bar.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/cards/activity_card.dart';
import '../../../../core/widgets/cards/bid_card.dart';
import '../../../../core/widgets/cards/contract_card.dart';
import '../../../../core/widgets/cards/offer_card.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../project_screens_freelancer/presentation/pages/my_contracts.dart';
import '../../../project_screens_freelancer/presentation/pages/my_offers.dart';
import '../../../project_screens_freelancer/presentation/pages/my_proposals.dart';
import '../../../contract/presentation/pages/contract_screen.dart';

class FreelancerDashboard extends StatefulWidget {
  final String? contractId;
  const FreelancerDashboard({Key? key, this.contractId}) : super(key: key);

  @override
  State<FreelancerDashboard> createState() => _FreelancerDashboardState();
}

class _FreelancerDashboardState extends State<FreelancerDashboard>
    with SingleTickerProviderStateMixin {
  int selectedIndex = 0; // Profile tab active by default
  final navItems = buildNavItems();

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  Map<String, dynamic>? dashboardData;

  List notifications = [];
  List contracts = [];
  List bidInvites = [];
  List offerInvites = [];

  Map<String, dynamic>? stats;
  Map<String, dynamic>? wallet;

  bool isLoading = true;

  String get totalEarned =>
      stats?["total_earning"]?.toString() ?? "0";

  String get totalJobs =>
      stats?["total_jobs"]?.toString() ?? "0";

  String get totalHours =>
      stats?["total_working_hour"]?.toString() ?? "0";

  @override
  void initState() {
    super.initState();
    fetchDashboard();
  }

  Future<void> fetchDashboard() async {
    try {
      final res = await AuthUser().callApi(method: "GET", api: "/dashboard");

      if (!mounted) return;

      if (res["status"] == 1) {
        final data = res["response"];

        setState(() {
          dashboardData = data;

          notifications = List<Map<String, dynamic>>.from(
            data["notification_list"] ?? [],
          );

          contracts = List<Map<String, dynamic>>.from(
            data["contract_list"] ?? [],
          );

          bidInvites = List<Map<String, dynamic>>.from(
            data["bid_invitation_list"] ?? [],
          );

          offerInvites = List<Map<String, dynamic>>.from(
            data["offer_invitation_list"] ?? [],
          );

          stats = data["stat"];
          wallet = data["member_wallet"];

          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.backgroundColor, // green background
      drawer: const Sidebar(),
      body: Column(
        children: [
          // --- REUSABLE HEADER ---
          Container(
            padding: const EdgeInsets.only(
              top: 50,
              left: 16,
              right: 16,
              bottom: 25,
            ),
            decoration: const BoxDecoration(
              color: AppColors.primary,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                /// Top Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    /// MENU ICON
                    GestureDetector(
                      onTap: () {
                        _scaffoldKey.currentState!.openDrawer();
                      },
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.20),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.menu,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),

                    const SizedBox(width: 15),

                    /// GREETING TEXT (Expanded takes middle space)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            "Hi, John  👋",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                          SizedBox(height: 1),
                          Text(
                            "Good Morning",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),

                    /// NOTIFICATION ICON
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const NotificationScreen(),
                          ),
                        );
                      },
                      child: Stack(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.20),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.notifications_none,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          Positioned(
                            right: 2,
                            top: 0,
                            child: Container(
                              height: 8,
                              width: 8,
                              decoration: const BoxDecoration(
                                color: Color(0xFF73CA1D),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                /// Search
                Container(
                  height: 46,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.20),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.search, color: Colors.white70),
                      SizedBox(width: 10),
                      Text(
                        "Search Jobs...",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                /// PROFILE CARD (THIS WAS MISSING 👇)
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    children: [

                      /// Profile Image + Circular Border
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            height: 45,
                            width: 45,
                            child: CircularProgressIndicator(
                              value: 0.82,
                              strokeWidth: 8,
                              backgroundColor: Colors.grey.shade400,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Color(0xFF1B5E20),
                              ),
                            ),
                          ),
                          const CircleAvatar(
                            radius: 24,
                            backgroundImage: AssetImage("assets/images/profileimg.png"), // change if needed
                          ),
                        ],
                      ),

                      const SizedBox(width: 15),

                      /// Name + Completion
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            Row(
                              children: [
                                const Text(
                                  "John’s profile",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Color(0xFFC7FFB2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Text(
                                    "82%",
                                    style: TextStyle(
                                      color: Colors.green,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 2),

                            const Text(
                              "Updated 14 days ago...",
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),

                      /// Edit Button
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.edit,
                          size: 20,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        // ------------------------------
                        // STATS GRID
                        // ------------------------------
                        _statsGrid(),

                        const SizedBox(height: 20),

                        if (offerInvites.isNotEmpty) ...[
                          _sectionTitle(
                            "Invitation for ",
                            "Offer",
                            onSeeAllTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const MyOffers(),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 10),

                          ...offerInvites.take(3).map((o) {
                            return OfferCard(
                              title: o["project_title"] ?? "Project",
                              budget: o["is_hourly"] == "1"
                                  ? "Hourly"
                                  : "\$${o["budget"] ?? ''}",
                              date: o["invite_date"] ?? "",
                              status: "Pending",
                              statusBg: const Color(0xFFFDE6BF),
                              statusColor: const Color(0xFFFFA91D),
                            );
                          }).toList(),

                          const SizedBox(height: 10),
                        ],

                        if (bidInvites.isNotEmpty) ...[
                          _sectionTitle(
                            "Invitation for ",
                            "Bids",
                            onSeeAllTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const BidList(),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 10),

                          ...bidInvites.take(3).map((b) {
                            final bidId = b["bid_id"];
                            final hasBid =
                                bidId != null &&
                                bidId.toString().isNotEmpty &&
                                bidId.toString() != "0";

                            return BidCard(
                              title: b["project_title"] ?? "",
                              posted:
                              yearsAgoFromDate(b["project_posted_date"] ?? ""),
                              date: DateFormatter.formatDateTime(
                                b["invite_date"],
                              ),
                              tag1: b["is_hourly"] == "1"
                                  ? "Hourly"
                                  : b["is_fixed"] == "1"
                                  ? "Fixed"
                                  : "",
                              tag1Bg: const Color(0xFFFDE6BF),
                              tag1Color: const Color(0xFFFFA91D),

                              // ✅ UPDATED TAG 2
                              tag2: hasBid ? "Already Bid" : "Pending",
                              tag2Bg: hasBid
                                  ? const Color(0xFFD7EECE)
                                  : const Color(0xFFFDE6BF),
                              tag2Color: hasBid
                                  ? const Color(0xFF64BE43)
                                  : const Color(0xFFFFA91D),
                            );
                          }).toList(),

                          const SizedBox(height: 10),
                        ],

                        if (notifications.isNotEmpty) ...[
                          _sectionTitle(
                            "Activity ",
                            "Feed",
                            onSeeAllTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const ActivityFeedList(),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 10),

                          ...notifications.take(3).map((item) {
                            return ActivityCard(
                              title: item["notification"] ?? "",
                              senderName: item["template_data"]?["SENDER_NAME"] ?? "",
                              date: DateFormatter.formatDateTime(
                                item["sent_date"],
                              ),
                              timeAgo: item["time_ago"] ?? "",
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const ActivityFeedScreen(projectId: '',),
                                  ),
                                );
                              },
                            );
                          }).toList(),

                          const SizedBox(height: 10),
                        ],

                        if (contracts.isNotEmpty) ...[
                          _sectionTitle(
                            "Recent ",
                            "Contracts",
                            onSeeAllTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => MyContracts(contractId: widget.contractId,),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 10),

                          ...contracts.take(3).map((c) {
                            final bool completed =
                                c["is_contract_ended"] == "1";

                            /// Freelancer usually doesn’t need approval status,
                            /// but we keep it future-safe
                            // final bool approved =
                            //     c["contract_status"] == "1";

                            return FreelancerContractCard(
                              title: c["contract_title"] ?? "",
                              budget: "\$${c["contract_amount"]}",
                              date: DateFormatter.formatDateTime(
                                c["contract_date"],
                              ),

                              // approvalStatus:
                              // approved ? "Approved" : "Active",
                              // approvalBg: approved
                              //     ? const Color(0xFFD7EECE)
                              //     : const Color(0xFFE3F2FD),
                              // approvalText: approved
                              //     ? const Color(0xFF64BE43)
                              //     : const Color(0xFF1976D2),

                              progressStatus:
                              completed ? "Completed" : "In Process",
                              progressBg: completed
                                  ? const Color(0xFFBDE9F8)
                                  : const Color(0xFFD7EECE),
                              progressText: completed
                                  ? const Color(0xFF02A9E5)
                                  : const Color(0xFF64BE43),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                    MilestoneContract(contractId: widget.contractId.toString(),),
                                  ),
                                );
                              },
                            );
                          }).toList(),

                          const SizedBox(height: 20),
                        ],
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  // ---------------------------
  // COMPONENTS
  // ---------------------------

  Widget _statsGrid() {
    if (stats == null) return const SizedBox();

    return GridView.count(
      shrinkWrap: true,
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 13,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 2.2,
      children: [
        _statItem(
          "Total Earned",
          "\$$totalEarned",
          "assets/images/money1.png",
        ),
        _statItem(
          "Total Jobs",
          totalJobs,
          "assets/images/money2.png",
        ),
        _statItem(
          "Total Offers",
          stats?["total_offer"]?.toString() ?? "0",
          "assets/images/money3.png",
        ),
        _statItem(
          "Working Hours",
          totalHours,
          "assets/images/money4.png",
        ),
      ],
    );
  }

  Widget _statItem(String title, String value, String icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(blurRadius: 6, color: Colors.black.withOpacity(0.05)),
        ],
      ),
      child: Row(
        children: [
          Image.asset(icon, width: 26, height: 26),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: Colors.black54,
                  ),
                ),

                const SizedBox(height: 2),

                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(
    String normal,
    String bold, {
    VoidCallback? onSeeAllTap,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        RichText(
          text: TextSpan(
            text: normal,
            style: const TextStyle(
              fontSize: 19,
              color: Colors.black,
              fontWeight: FontWeight.w700,
            ),
            children: [
              TextSpan(
                text: bold,
                style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),

        if (onSeeAllTap != null)
          GestureDetector(
            onTap: onSeeAllTap,
            child: const Text(
              "See All",
              style: TextStyle(
                fontSize: 13,
                color: Colors.green,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}


class FreelancerContractCard extends StatelessWidget {
  final String title;
  final String budget;
  final String date;

  // final String approvalStatus;
  // final Color approvalBg;
  // final Color approvalText;

  final String progressStatus;
  final Color progressBg;
  final Color progressText;
  final VoidCallback? onTap;

  const FreelancerContractCard({
    super.key,
    required this.title,
    required this.budget,
    required this.date,
    // required this.approvalStatus,
    // required this.approvalBg,
    // required this.approvalText,
    required this.progressStatus,
    required this.progressBg,
    required this.progressText,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              blurRadius: 6,
              color: Colors.black.withOpacity(0.06),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// TITLE
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Icon(Icons.keyboard_arrow_right,
                    color: AppColors.primary),
              ],
            ),

            const SizedBox(height: 4),

            /// BUDGET + DATE
            Text(
              "Budget: $budget • $date",
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, color: Colors.black54),
            ),

            const SizedBox(height: 10),

            /// STATUS CHIPS
            Row(
              children: [
                // _chip(approvalStatus, approvalBg, approvalText),
                // const SizedBox(width: 8),
                _chip(progressStatus, progressBg, progressText),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, Color bg, Color text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration:
      BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(label,
          style: TextStyle(
              fontSize: 12, fontWeight: FontWeight.w600, color: text)),
    );
  }
}

String yearsAgoFromDate(String dateString) {
  if (dateString.isEmpty) return "";

  final postedDate = DateTime.parse(dateString);
  final now = DateTime.now();

  int years = now.year - postedDate.year;

  // Adjust if the anniversary hasn't occurred yet this year
  if ((now.month == postedDate.month && now.day < postedDate.day)) {
    years--;
  }

  if (years <= 0) return "Posted less than a year ago";
  if (years == 1) return "Posted about 1 year ago";

  return "Posted about $years years ago";
}
