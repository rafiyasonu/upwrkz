import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:upwrkz/core/localization/t.dart';

import '../../../../Utils/auth_user.dart';
import '../../../../Utils/sidebar_state.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/session/session.dart';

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
  bool isLoadingMore = false;
  bool hasMorePages = true;
  int currentPage = 1;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    fetchNotifications();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      loadMoreNotifications();
    }
  }

  Future<void> loadMoreNotifications() async {
    if (isLoadingMore || !hasMorePages) return;

    setState(() {
      isLoadingMore = true;
    });

    await fetchNotifications(page: currentPage + 1);
  }

  Future<void> fetchNotifications({int? page}) async {
    try {
      final pageToLoad = page ?? currentPage;

      final res = await AuthUser().callApi(
        method: "GET",
        api: "/user/notification",
        data: {
          "page": pageToLoad.toString(),
          "member_id": userSession.memberId ?? "",
          "originatesoft_lang": "en",
        },
      );

      print("📥 Notification API Response for page $pageToLoad = $res");

      if (!mounted) return;

      if (res != null && res["status"] == 1) {
        final list = res["response"]?["data"]?["list"] ?? [];
        final totalPages =
            res["response"]?["data"]?["total_pages"] ??
            res["response"]?["total_pages"] ??
            0;
        final currentPageFromResponse =
            res["response"]?["data"]?["current_page"] ??
            res["response"]?["current_page"] ??
            pageToLoad;

        setState(() {
          if (page == null || page == 1) {
            // First load or refresh
            notifications = List<Map<String, dynamic>>.from(list);
            currentPage = 1;
          } else {
            // Load more - append new notifications
            notifications.addAll(List<Map<String, dynamic>>.from(list));
            currentPage = page;
          }

          // Check if there are more pages
          if (totalPages > 0) {
            hasMorePages = currentPage < totalPages;
          } else {
            // If total_pages not provided, check if we got fewer items than expected
            // Assuming 10 items per page (adjust based on your API)
            hasMorePages = list.length >= 10;
          }

          isLoading = false;
          isLoadingMore = false;
        });

        // 🔔 update sidebar badge (only for unread count, not total)
        final unreadCount = notifications
            .where((n) => n["read_status"] != "1")
            .length;
        notificationCount.value = unreadCount;
      } else {
        isLoading = false;
        isLoadingMore = false;
        setState(() {});
      }
    } catch (e) {
      debugPrint("❌ Notification error: $e");
      if (mounted) {
        setState(() {
          isLoading = false;
          isLoadingMore = false;
        });
      }
    }
  }

  Future<void> _refreshNotifications() async {
    setState(() {
      currentPage = 1;
      hasMorePages = true;
      isLoading = true;
    });
    await fetchNotifications(page: 1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // ------------------ APP BAR ------------------
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(Icons.arrow_back, color: Colors.black),
        ),
        title: Text(
          t('notifications', fallback: "Notifications"),
          style: const TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // ------------------ BODY ------------------
      body: RefreshIndicator(
        onRefresh: _refreshNotifications,
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Colors.green),
              )
            : notifications.isEmpty
            ? Center(
                child: Text(
                  t(
                    'no_notifications_available',
                    fallback: "No notifications available",
                  ),
                ),
              )
            : ListView.separated(
                controller: _scrollController,
                itemCount: notifications.length + (hasMorePages ? 1 : 0),
                separatorBuilder: (_, __) => _divider(),
                itemBuilder: (context, index) {
                  // Show loading indicator at the bottom
                  if (index == notifications.length) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: isLoadingMore
                            ? const SizedBox(
                                height: 24,
                                width: 24,
                                child: CircularProgressIndicator(
                                  color: Colors.green,
                                  strokeWidth: 2,
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                    );
                  }

                  final item = notifications[index];

                  return _item(
                    initial: _getInitials(item),
                    color: _avatarColor(index),
                    text: item["notification"] ?? "",
                    senderName: _getSenderName(item),
                    time: item["time_ago"] ?? "",
                    isRead: item["read_status"] == "1",
                    logo: item["logo"],
                  );
                },
              ),
      ),
    );
  }

  String _getSenderName(dynamic item) {
    if (item is! Map) return "";

    var templateData = item["template_data"];
    if (templateData is String && templateData.isNotEmpty) {
      try {
        templateData = jsonDecode(templateData);
      } catch (e) {
        debugPrint("Error parsing templateData JSON: $e");
      }
    }

    if (templateData is Map) {
      return templateData["SENDER_NAME"]?.toString() ?? "";
    }
    return "";
  }

  String _getInitials(dynamic item) {
    if (item is! Map) return "?";

    var templateData = item["template_data"];
    if (templateData is String && templateData.isNotEmpty) {
      try {
        templateData = jsonDecode(templateData);
      } catch (e) {
        debugPrint("Error parsing templateData JSON: $e");
      }
    }

    // 1. Try SENDER_NAME
    if (templateData is Map) {
      final senderName = templateData["SENDER_NAME"]?.toString() ?? "";
      if (senderName.trim().isNotEmpty) {
        final clean = senderName.trim().replaceAll(RegExp(r'\s+'), ' ');
        final parts = clean.split(' ');
        if (parts.length >= 2) {
          final first = parts[0].isNotEmpty ? parts[0][0] : '';
          final second = parts[1].isNotEmpty ? parts[1][0] : '';
          return (first + second).toUpperCase();
        } else if (clean.length >= 2) {
          return clean.substring(0, 2).toUpperCase();
        } else {
          return clean.toUpperCase();
        }
      }
    }

    // 2. Fallback to notification text first 2 letters
    final text = item["notification"]?.toString() ?? "";
    if (text.trim().isNotEmpty) {
      final clean = text.trim();
      if (clean.length >= 2) {
        return clean.substring(0, 2).toUpperCase();
      }
      return clean.toUpperCase();
    }

    return "?";
  }

  // ---------------------------------------------------
  // NOTIFICATION ITEM
  // ---------------------------------------------------
  Widget _item({
    required String initial,
    required Color color,
    required String text,
    required String senderName,
    required String time,
    required bool isRead,
    String? logo,
  }) {
    final bool hasLogo =
        logo != null &&
        logo.isNotEmpty &&
        logo != "null" &&
        logo.trim().toLowerCase() != "null" &&
        logo.startsWith("http") &&
        !logo.endsWith("/") &&
        !logo.toLowerCase().contains("default") &&
        !logo.toLowerCase().contains("no-image") &&
        !logo.toLowerCase().contains("no_image") &&
        !logo.toLowerCase().contains("placeholder") &&
        !logo.toLowerCase().contains("noimage");

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // PROFILE / LOGO
          CircleAvatar(
            radius: 20,
            backgroundColor: color,
            backgroundImage: hasLogo ? NetworkImage(logo) : null,
            child: !hasLogo
                ? Text(
                    initial,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.black.withOpacity(0.75),
                    ),
                  )
                : null,
          ),

          const SizedBox(width: 14),

          // MESSAGE
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (senderName.isNotEmpty) ...[
                  Text(
                    senderName,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                Text(
                  text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: Colors.black87,
                    fontWeight: isRead ? FontWeight.w400 : FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // TIME + READ ICON
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                time,
                style: const TextStyle(fontSize: 10, color: Colors.black54),
              ),
              const SizedBox(height: 8),
              if (isRead)
                const Icon(Icons.done_all, size: 16, color: Color(0xFF64BE43))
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
