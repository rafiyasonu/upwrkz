import 'dart:convert';

import 'package:flutter/material.dart';

import '../../../../Utils/auth_user.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/session/session.dart';
import '../../../../core/widgets/bottom_navigation/bottom_navigation bar.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/cards/activity_card.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';
import 'activity_feed_screen.dart';

class ActivityFeedList extends StatefulWidget {
  const ActivityFeedList({Key? key}) : super(key: key);

  @override
  State<ActivityFeedList> createState() => _ActivityFeedListState();
}

class _ActivityFeedListState extends State<ActivityFeedList> {
  List notifications = [];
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

          notifications = List<Map<String, dynamic>>.from(
            data["notification_list"] ?? [],
          );

          isLoading = false;
        });
        print("🔔 NOTIFICATIONS LIST:");
        print(const JsonEncoder.withIndent('  ').convert(notifications));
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
                  const SizedBox(height: 20),
                  _sectionTitle("Activity ", "Feed"),
                  const SizedBox(height: 10),

                  if (isLoading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 30),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (notifications.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Text(
                        "No activity feed available",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                        ),
                      ),
                    )
                  else
                    ...notifications.map((item) {
                      return ActivityCard(
                        title: item["notification"] ?? "",
                        senderName: item["template_data"]?["SENDER_NAME"] ?? "",
                        date: item["sent_date"] ?? "",
                        timeAgo: item["time_ago"] ?? "",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ActivityFeedScreen(),
                            ),
                          );
                        },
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
