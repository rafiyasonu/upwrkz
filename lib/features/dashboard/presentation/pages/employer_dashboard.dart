import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/features/dashboard/presentation/pages/activity_feed_screen.dart';
import 'package:upwrkz/features/contract/presentation/pages/contract_screen.dart';

import '../../../../Utils/auth_user.dart';
import '../../../../Utils/date_formatter.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/cards/activity_card.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';
import 'activity_feed_list.dart';
import 'contract_list.dart';

class EmployerDashboard extends StatefulWidget {
  final String? contractId;
  const EmployerDashboard({Key? key, this.isHourly, this.contractId,}) : super(key: key);
  final bool? isHourly;
  @override
  State<EmployerDashboard> createState() => _EmployerDashboardState();
}

class _EmployerDashboardState extends State<EmployerDashboard>
    with SingleTickerProviderStateMixin {

  int selectedIndex = 0; // Profile tab active by default
  final navItems = buildNavItems();
  bool get isHourly => widget.isHourly??false;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  bool isLoading = true;

  List notifications = [];
  List contracts = [];

  Map<String, dynamic>? stats;
  Map<String, dynamic>? wallet;

  @override
  void initState() {
    super.initState();
    fetchDashboard();
  }

  Future<void> fetchDashboard() async {
    try {
      final res = await AuthUser().callApi(
        method: "GET",
        api: "/dashboard",
      );

      if (!mounted) return;

      if (res["status"] == 1) {
        final data = res["response"];

        setState(() {
          notifications = List<Map<String, dynamic>>.from(
              data["notification_list"] ?? []);

          contracts = List<Map<String, dynamic>>.from(
              data["contract_list"] ?? []);

          stats = data["stat"];
          wallet = data["member_wallet"];

          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      print("❌ Employer Dashboard error: $e");
      if (mounted) setState(() => isLoading = false);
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

          /// HEADER
          AppHeader(
            onMenuTap: () => _scaffoldKey.currentState!.openDrawer(),
            onNotificationTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificationScreen()),
              );
            },
            onLanguageTap: () {},
          ),

          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  /// STATS
                  _statsGrid(),

                  const SizedBox(height: 20),

                  /// ACTIVITY FEED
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

                    ...notifications.take(3).map((n) {
                      return ActivityCard(
                        title: n["notification"] ?? "",
                        senderName: n["template_data"]?["SENDER_NAME"] ?? "",
                        date: DateFormatter.formatDateTime(n["sent_date"]),
                        timeAgo: n["time_ago"] ?? "",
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

                  /// RECENT CONTRACTS
                  if (contracts.isNotEmpty) ...[
                    _sectionTitle(
                      "Recent ",
                      "Contracts",
                      onSeeAllTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MilestoneContract(
                              isHourly: isHourly, contractId: widget.contractId.toString(),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 10),

                    ...contracts.take(3).map((c) {
                      /// APPROVAL STATUS
                      // final bool approved =
                      //     c["contract_status"] == "1";

                      /// PROGRESS STATUS
                      final bool completed =
                          c["is_contract_ended"] == "1";

                      return EmployerContractCard(
                        title: c["contract_title"] ?? "",
                        budget: "\$${c["contract_amount"]}",
                        date: DateFormatter.formatDateTime(
                            c["contract_date"]),

                        // approvalStatus:
                        // approved ? "Approved" : "Pending",
                        // approvalBg: approved
                        //     ? const Color(0xFFD7EECE)
                        //     : const Color(0xFFFFE6C7),
                        // approvalText: approved
                        //     ? const Color(0xFF64BE43)
                        //     : const Color(0xFFFF9800),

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


  Widget _statItem(String title, String value, String icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            blurRadius: 6,
            color: Colors.black.withOpacity(0.05),
          ),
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
          )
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

  Widget _infoCard({
    required String imagePath,   // <-- replaced IconData with imagePath
    required String title,
    required String amount,
  }) {
    return Container(
      width: 120,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            spreadRadius: 1,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Image.asset(
            imagePath,
            height: 28,
            width: 28,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 5),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            amount,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 17,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }
  Widget _statsGrid() {
    if (stats == null) return const SizedBox();

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 13,
      childAspectRatio: 2.2,
      children: [
        _statItem(
          "Open Contracts",
          stats!["open_contract"].toString(),
          "assets/images/money2.png",
        ),
        _statItem(
          "Completed Contracts",
          stats!["complete_contract"].toString(),
          "assets/images/money5.png",
        ),
        _statItem(
          "Total Spent",
          "\$${stats!["total_spent"]}",
          "assets/images/money1.png",
        ),
        _statItem(
          "Wallet Balance",
          "\$${wallet?["balance"] ?? "0"}",
          "assets/images/money4.png",
        ),
      ],
    );
  }

}


class EmployerContractCard extends StatelessWidget {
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

  const EmployerContractCard({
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
              style: const TextStyle(
                fontSize: 13,
                color: Colors.black54,
              ),
            ),

            const SizedBox(height: 10),

            /// STATUS BADGES
            Row(
              children: [
                // _statusChip(approvalStatus, approvalBg, approvalText),
                // const SizedBox(width: 8),
                _statusChip(progressStatus, progressBg, progressText),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusChip(String label, Color bg, Color text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: text,
        ),
      ),
    );
  }
}