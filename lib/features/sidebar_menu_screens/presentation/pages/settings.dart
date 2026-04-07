import 'package:flutter/material.dart';
import 'package:upwrkz/features/sidebar_menu_screens/presentation/pages/notification.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/routes/smooth_route.dart';
import '../../../../core/session/session.dart';
import '../../../../core/widgets/bottom_navigation/bottom_navigation bar.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';

class Settings extends StatefulWidget {
  const Settings({super.key});

  @override
  State<Settings> createState() => _SettingsState();
}

class _SettingsState extends State<Settings> {
  int selectedIndex = 0; // Profile tab active by default
  final navItems = buildNavItems();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.backgroundColor, // Light green background
      drawer: const Sidebar(), // Light green background
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ------- TOP NAV BAR (Menu, Flag, Bell, Profile) ---------
          AppHeader(
            onMenuTap: () {
              _scaffoldKey.currentState!.openDrawer(); // <<< OPEN SIDEBAR
            },
            onNotificationTap: () {
              Navigator.push(
                context,
                smoothRoute(const NotificationScreen()),
              );
            },
            onLanguageTap: () {
              // Open language selection popup
            },
          ),

          // Added more space between header and content
          const SizedBox(height: 24),

          // Content with left and right padding
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ============================================================
                // ====================== ACCOUNT BLOCK ========================
                // ============================================================
                _sectionCard(
                  title: "Account",
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsetsGeometry.fromSTEB(0, 8, 0, 0),
                        child: Row(
                          children: [
                            const CircleAvatar(
                              radius: 22,
                              backgroundImage: AssetImage(
                                "assets/images/profileimg.png",
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text(
                                  "Rafiya Parween",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  "Client",
                                  style: TextStyle(color: Colors.grey, fontSize: 14),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // ==================== COMPANY ==========================
                _sectionCard(
                  title: "Company",
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        "Originate Soft Pvt. Ltd.",
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                      SizedBox(height: 4),
                      Text(
                        "https://originatesoft.com",
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                    ],
                  ),
                ),

                // ==================== CONTACT =========================
                _sectionCard(
                  title: "Contact",
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      _infoText(label: "Phone", value: "8976453421"),
                      SizedBox(height: 6),
                      _infoText(label: "Email", value: "asish9735_biz@gmail.com"),
                      SizedBox(height: 6),
                      _infoText(label: "Address", value: "Kolkata, India"),
                    ],
                  ),
                ),

                // ================= PASSWORD & SECURITY ==================
                _sectionCard(
                  title: "Password & Security",
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.green, size: 20),
                          SizedBox(width: 6),
                          Text(
                            "Password has been set",
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 6),
                      Text(
                        "Choose a strong, unique password that’s at least 6 characters long.",
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 80),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================= SECTION CARD COMPONENT ===================
  Widget _sectionCard({
    required String title,
    required Widget child,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Divider(height: 10, color: Colors.black12),
          child,
        ],
      ),
    );
  }
}

// ============= SMALL COMPONENT FOR CONTACT TEXT ==================
class _infoText extends StatelessWidget {
  final String label;
  final String value;
  const _infoText({required this.label, required this.value, super.key});

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        text: "$label: ",
        style: const TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
        children: [
          TextSpan(
            text: value,
            style: const TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}