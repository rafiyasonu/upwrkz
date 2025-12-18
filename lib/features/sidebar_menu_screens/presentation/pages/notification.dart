import 'package:flutter/material.dart';

import '../../../../Utils/auth_user.dart';
import '../../../../Utils/sidebar_state.dart';
import '../../../../core/widgets/bottom_navigation/bottom_navigation bar.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}
class _NotificationScreenState extends State<NotificationScreen> {
  int selectedIndex = 0;
  final navItems = buildNavItems();

  List notifications = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchNotifications();
  }

  Future<void> fetchNotifications() async {
    try {
      final res = await AuthUser().callApi(
        method: "GET",
        api: "/user/notification",
        data: {
          "page": "1", // ✅ REQUIRED
        },
      );

      print("📥 Notification API Response = $res");

      if (!mounted) return;

      if (res != null && res["status"] == 1) {
        final list = res["response"]?["data"]?["list"] ?? [];

        setState(() {
          notifications = List<Map<String, dynamic>>.from(list);
          isLoading = false;
        });

// 🔔 update sidebar badge
        notificationCount.value = notifications.length;
      } else {
        isLoading = false;
        setState(() {});
      }
    } catch (e) {
      debugPrint("❌ Notification error: $e");
      if (mounted) setState(() => isLoading = false);
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // ------------------ APP BAR ------------------
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(Icons.arrow_back, color: Colors.black),
        ),
        title: const Text(
          "Notifications",
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // ------------------ BODY ------------------
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : notifications.isEmpty
          ? const Center(child: Text("No notifications available"))
          : ListView.separated(
        itemCount: notifications.length,
        separatorBuilder: (_, __) => _divider(),
        itemBuilder: (context, index) {
          final item = notifications[index];

          return _item(
            initial: item["notification"] != null
                ? item["notification"][0].toUpperCase()
                : "?",
            color: _avatarColor(index),
            text: item["notification"] ?? "",
            bold: "",
            time: item["time_ago"] ?? "",
            isRead: item["read_status"] == "1",
            logo: item["logo"],
          );
        },
      ),

      bottomNavigationBar: AppBottomNavigationBar(
        selectedIndex: selectedIndex,
        items: navItems,
        onItemSelected: (index) => setState(() => selectedIndex = index),
      ),
    );
  }

  // ---------------------------------------------------
  // NOTIFICATION ITEM
  // ---------------------------------------------------
  Widget _item({
    required String initial,
    required Color color,
    required String text,
    required String bold,
    required String time,
    required bool isRead,
    String? logo,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // PROFILE / LOGO
          CircleAvatar(
            radius: 20,
            backgroundColor: color,
            backgroundImage:
            logo != null && logo.isNotEmpty ? NetworkImage(logo) : null,
            child: logo == null
                ? Text(
              initial,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            )
                : null,
          ),

          const SizedBox(width: 14),

          // MESSAGE
          Expanded(
            child: Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                height: 1.4,
                fontWeight: isRead ? FontWeight.w400 : FontWeight.w600,
              ),
            ),
          ),

          const SizedBox(width: 8),

          // TIME + READ ICON
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                time,
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 8),
              if (isRead)
                const Icon(Icons.done_all,
                    size: 16, color: Color(0xFF64BE43))
              else
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Color _avatarColor(int index) {
    final colors = [
      Colors.green.shade100,
      Colors.red.shade100,
      Colors.blue.shade100,
      Colors.orange.shade100,
      Colors.cyan.shade100,
      Colors.pink.shade100,
    ];
    return colors[index % colors.length];
  }

  // ---------------------------------------------------
  // DIVIDER
  // ---------------------------------------------------
  Widget _divider() {
    return Container(
      height: 1,
      margin: const EdgeInsets.only(left: 70, right: 20),
      color: Colors.grey.shade200,
    );
  }
}
