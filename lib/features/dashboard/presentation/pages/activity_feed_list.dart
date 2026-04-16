import 'dart:convert';

import 'package:flutter/material.dart';

import '../../../../Utils/auth_user.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/localization/t.dart';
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
            padding: const EdgeInsets.fromLTRB(15, 38, 15, 22),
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
                  t('activity_feed', fallback: "Activity Feed"),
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
                  else if (notifications.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Text(
                        t('no_activity_feed', fallback: "No activity feed available"),
                        style: const TextStyle(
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
                        // onTap: () {
                        //   Navigator.push(
                        //     context,
                        //     MaterialPageRoute(
                        //       builder: (_) => const ActivityFeedScreen(projectId: '',),
                        //     ),
                        //   );
                        // },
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