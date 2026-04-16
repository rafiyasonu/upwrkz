import 'dart:convert';

import 'package:flutter/material.dart';

import '../../../../Utils/auth_user.dart';
import '../../../../Utils/date_formatter.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/localization/t.dart';
import '../../../../core/session/session.dart';
import '../../../../core/widgets/bottom_navigation/bottom_navigation bar.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/cards/activity_card.dart';
import '../../../../core/widgets/cards/bid_card.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';
import 'activity_feed_screen.dart';
import 'employer_dashboard.dart';
import 'freelancer_dashboard.dart';
import '../../../contract/presentation/pages/contract_screen.dart';

class BidList extends StatefulWidget {
  const BidList({Key? key}) : super(key: key);

  @override
  State<BidList> createState() => _ActivityFeedListState();
}

class _ActivityFeedListState extends State<BidList> {
  List bidInvites = [];
  int selectedIndex = 0; // Profile tab active by default
  final navItems = buildNavItems();
  Map<String, dynamic>? dashboardData;
  bool isLoading = true;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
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

          bidInvites = List<Map<String, dynamic>>.from(
            data["bid_invitation_list"] ?? [],
          );

          isLoading = false;
        });
        print("🔔 NOTIFICATIONS LIST:");
        print(const JsonEncoder.withIndent('  ').convert(bidInvites));
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      print("❌ Dashboard error: $e");
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Color(0xFFF6F4F1), // green background
      drawer: const Sidebar(),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(15, 35, 15, 20),
            child: Row(
              children: [
                /// Back
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: const Icon(
                    Icons.arrow_back,
                    size: 24,
                    color: Colors.black,
                  ),
                ),

                const SizedBox(width: 12),

                /// Title
                Text(
                  t('my_bid_list', fallback: "My Bid List"),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                //
                // const Spacer(),
                //
                // /// Notification icon
                // GestureDetector(
                //   onTap: () {
                //     Navigator.push(
                //       context,
                //       MaterialPageRoute(
                //         builder: (context) => const NotificationScreen(),
                //       ),
                //     );
                //   },
                //   child: Stack(
                //     clipBehavior: Clip.none,
                //     children: [
                //       Container(
                //         height: 38,
                //         width: 38,
                //         decoration: const BoxDecoration(
                //           shape: BoxShape.circle,
                //           color: Color(0xFF1F5F1A),
                //         ),
                //         child: const Icon(
                //           Icons.notifications_none,
                //           color: Colors.white,
                //           size: 22,
                //         ),
                //       ),
                //       Positioned(
                //         top: -2,
                //         right: -2,
                //         child: Container(
                //           height: 13,
                //           width: 13,
                //           decoration: BoxDecoration(
                //             color: const Color(0xFF7ED321),
                //             shape: BoxShape.circle,
                //             border: Border.all(
                //               color: Colors.white,
                //               width: 2,
                //             ),
                //           ),
                //         ),
                //       ),
                //     ],
                //   ),
                // )
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  if (isLoading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 30),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (bidInvites.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Text(
                        t('no_bids_available', fallback: "No Bids available"),
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                        ),
                      ),
                    )
                  else
                    ...bidInvites.map((b) {
                      final bidId = b["bid_id"];
                      final hasBid =
                          bidId != null &&
                              bidId.toString().isNotEmpty &&
                              bidId.toString() != "0";

                      return BidCard(
                        title: b["project_title"] ?? "",
                        posted: yearsAgoFromDate(b["project_posted_date"] ?? ""),
                        date: DateFormatter.formatDateTime(b["invite_date"]),
                        tag1: b["is_hourly"] == "1"
                            ? t('hourly', fallback: "Hourly")
                            : b["is_fixed"] == "1"
                            ? t('fixed', fallback: "Fixed")
                            : "",
                        tag1Bg: const Color(0xFFFDE6BF),
                        tag1Color: const Color(0xFFFFA91D),

                        tag2: hasBid ? t('already_bid', fallback: "Already Bid") : t('pending', fallback: "Pending"),
                        tag2Bg: hasBid
                            ? const Color(0xFFD7EECE)
                            : const Color(0xFFFDE6BF),
                        tag2Color: hasBid
                            ? const Color(0xFF64BE43)
                            : const Color(0xFFFFA91D),

                        hasSubmittedProposal: hasBid, // ✅ ADD THIS
                      );
                    }).toList(),


                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String normal, String bold) {
    return RichText(
      text: TextSpan(
        text: normal,
        style: const TextStyle(
          fontSize: 22,
          color: Colors.black,
          fontWeight: FontWeight.w600,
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
    );
  }
}