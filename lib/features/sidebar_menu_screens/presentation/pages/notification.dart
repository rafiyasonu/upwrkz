import 'package:flutter/material.dart';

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
      body: ListView(
        children: [
          _item(
            initial: "H",
            color: Colors.green.shade100,
            text: "A new job matches your skills. ",
            bold: "Apply now!",
            time: "06:20",
            isRead: false,
          ),
          _divider(),

          _item(
            initial: "J",
            color: Colors.red.shade100,
            text: "A new job matches your skills. ",
            bold: "Apply now!",
            time: "10:30",
            isRead: false,
          ),
          _divider(),

          _item(
            initial: "T",
            color: Colors.green.shade100,
            text: "A new job matches your skills. ",
            bold: "Apply now!",
            time: "23:12",
            isRead: true,
          ),
          _divider(),

          _item(
            initial: "K",
            color: Colors.cyan.shade100,
            text: "A new job matches your skills. ",
            bold: "Apply now!",
            time: "Yesterday",
            isRead: true,
          ),
          _divider(),

          _item(
            initial: "M",
            color: Colors.pink.shade100,
            text: "A new job matches your skills. ",
            bold: "Apply now!",
            time: "Yesterday",
            isRead: true,
          ),
          _divider(),

          _item(
            initial: "B",
            color: Colors.orange.shade100,
            text: "A new job matches your skills. ",
            bold: "Apply now!",
            time: "2nd Aug, 2025",
            isRead: true,
          ),
          _divider(),

          _item(
            initial: "L",
            color: Colors.red.shade100,
            text: "A new job matches your skills. ",
            bold: "Apply now!",
            time: "31st Jul, 2025",
            isRead: true,
          ),
          _divider(),

          _item(
            initial: "A",
            color: Colors.blue.shade100,
            text: "A new job matches your skills. ",
            bold: "Apply now!",
            time: "23rd Jul, 2025",
            isRead: true,
          ),
        ],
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
    bool isRead = false,
    String? badge,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // PROFILE CIRCLE
          CircleAvatar(
            radius: 20,
            backgroundColor: color,
            child: Text(
              initial,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
          ),

          const SizedBox(width: 14),

          // MESSAGE + BOLD
          Expanded(
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: text,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 15,
                      height: 1.4,
                    ),
                  ),
                  TextSpan(
                    text: bold,
                    style: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(width: 8),

          // TIME + ICON/BADGE
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                time,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 8),
                const Icon(
                  Icons.done_all,
                  size: 20,
                  color: Color(0xFF64BE43),
                ),
            ],
          ),
        ],
      ),
    );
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
