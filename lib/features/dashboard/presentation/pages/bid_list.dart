import 'dart:convert';

import 'package:flutter/material.dart';

import '../../../../Utils/auth_user.dart';
import '../../../../Utils/date_formatter.dart';
import '../../../../core/constants/colors.dart';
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
      backgroundColor: AppColors.backgroundColor, // green background
      drawer: const Sidebar(),
      body: Column(
        children: [
          // --- REUSABLE HEADER ---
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

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 25),

                  // Invitation for Bids
                  _sectionTitle("Invitation for ", "Bids"),
                  const SizedBox(height: 10),

                  if (isLoading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 30),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (bidInvites.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Text(
                        "No Bids available",
                        style: TextStyle(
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
