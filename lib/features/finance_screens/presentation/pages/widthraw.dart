import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

import '../../../../core/widgets/bottom_navigation/bottom_navigation bar.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/buttons/full_width_button.dart';
import '../../../../core/widgets/buttons/two_action_button.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../../core/widgets/textfields/pill_text_field.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';

class Withdraw extends StatefulWidget {
  const Withdraw({super.key});

  @override
  State<Withdraw> createState() => _WithdrawState();
}

class _WithdrawState extends State<Withdraw> {
  String selectedMethod = "paypal";
  final TextEditingController amountController = TextEditingController();
  final _amountCtrl = TextEditingController();
  int selectedIndex = 0;
  final navItems = buildNavItems();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // ------------------------------------------------------
  // FIX: Dialog function placed inside the class correctly
  // ------------------------------------------------------
  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            "Delete Withdraw Method",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
          ),
          content: const Text(
            "Are you sure you want to delete this withdraw method?",
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text(
                "Cancel",
                style: TextStyle(color: Colors.black54),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                print("Withdraw method deleted!");
                // TODO: Delete Method API
              },
              child: const Text(
                "Delete",
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.backgroundColor,
      drawer: const Sidebar(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          AppHeader(
            onMenuTap: () {
              _scaffoldKey.currentState!.openDrawer();
            },
            onNotificationTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const NotificationScreen(),
                ),
              );
            },
            onLanguageTap: () {},
          ),

          Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                _sectionTitle("Add Fund to your ", "wallet"),
                const SizedBox(height: 10),

                PillTextField(controller: _amountCtrl, hintText: "Amount"),
                const SizedBox(height: 10),

                const Row(
                  children: [
                    Text(
                      "Processing Fee:",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    SizedBox(width: 5),
                    Text(
                      "2.9% + \$0.30",
                      style: TextStyle(
                        color: Colors.black54,
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                const Text(
                  "Payment options",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 10),

                paymentOptionWidget(
                  title: "PayPal",
                  img: "assets/images/paypal.png",
                  value: "paypal",
                ),

                paymentOptionWidget(
                  title: "A/C: 345DHDK79965",
                  img: "assets/images/bank.png",
                  value: "A/C: 345DHDK79965",
                ),

                const SizedBox(height: 30),

                TwoActionButtons(
                  leftText: "+ Add More",
                  rightText: "Withdraw Now",
                  onLeftTap: () {
                    // Navigator.push(
                    //   context,
                    //   MaterialPageRoute(
                    //     builder: (_) => const AddEducation(),
                    //     settings: const RouteSettings(name: '/add_education'),
                    //   ),
                    // );
                  },
                  onRightTap: () {
                    // Navigator.push(
                    //   context,
                    //   MaterialPageRoute(
                    //     builder: (_) => PersonalDetails(),
                    //     settings: const RouteSettings(name: '/personal_details'),
                    //   ),
                    // );
                  },
                ),
              ],
            ),
          ),
        ],
      ),

      bottomNavigationBar: AppBottomNavigationBar(
        selectedIndex: selectedIndex,
        items: navItems,
        onItemSelected: (index) {
          setState(() => selectedIndex = index);
        },
      ),
    );
  }

  // ------------------------------------------------------
  // PAYMENT OPTION WIDGET WITH DELETE ICON
  // ------------------------------------------------------
  Widget paymentOptionWidget({
    required String title,
    required String img,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Image.asset(img, width: 40, height: 40, fit: BoxFit.contain),
          const SizedBox(width: 15),
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),

          GestureDetector(
            onTap: _showDeleteDialog,
            child: const Icon(
              Icons.delete_outline,
              color: AppColors.secondary,
              size: 28,
            ),
          ),
        ],
      ),
    );
  }
}

Widget _sectionTitle(String normal, String bold) {
  return RichText(
    text: TextSpan(
      text: normal,
      style: const TextStyle(
        fontSize: 24,
        color: Colors.black,
        fontWeight: FontWeight.w700,
      ),
      children: [
        TextSpan(
          text: bold,
          style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w800),
        )
      ],
    ),
  );
}

