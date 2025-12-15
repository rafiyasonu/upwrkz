import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

import '../../../../core/widgets/bottom_navigation/bottom_navigation bar.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/buttons/full_width_button.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../../core/widgets/textfields/pill_text_field.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';

class AddFund extends StatefulWidget {
  const AddFund({super.key});

  @override
  State<AddFund> createState() => _AddFundState();
}

class _AddFundState extends State<AddFund> {
  String selectedMethod = "paypal";
  final TextEditingController amountController = TextEditingController();
  final _amountCtrl = TextEditingController();
  int selectedIndex = 0; // Profile tab active by default
  final navItems = buildNavItems();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.backgroundColor, // Light green background
      drawer: const Sidebar(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          AppHeader(
            onMenuTap: () {
              _scaffoldKey.currentState!.openDrawer(); // <<< OPEN SIDEBAR
            },
            onNotificationTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const NotificationScreen(),
                ),
              );
            },
            onLanguageTap: () {
              // Open language selection popup
            },
          ),
          Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                // ------------ TITLE TEXT ------------
                _sectionTitle("Add Fund to your ", "wallet"),
                const SizedBox(height: 10),

                // ------------ AMOUNT FIELD ------------
                PillTextField(controller: _amountCtrl, hintText: "Amount"),
                const SizedBox(height: 10),

                // ------------ PROCESSING FEE TEXT ------------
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

                // ------------ PAYMENT OPTIONS TITLE ------------
                const Text(
                  "Payment options",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 10),

                // ------------ PAYPAL OPTION ------------
                paymentOptionWidget(
                  title: "PayPal",
                  img: "assets/images/paypal.png",
                  value: "paypal",
                ),

                // ------------ STRIPE OPTION ------------
                paymentOptionWidget(
                  title: "Stripe",
                  img: "assets/images/stripe.png",
                  value: "stripe",
                ),

                const SizedBox(height: 35),

                // ------------ PAY NOW BUTTON ------------
                FullWidthButton(
                  title: "Pay Now",
                  onTap: () {
                  },
                ),

                const SizedBox(height: 100),
              ],
            ),
          ),
            ],
          ),
      // Bottom navigation with centered action button
      bottomNavigationBar: AppBottomNavigationBar(
        selectedIndex: selectedIndex,
        items: navItems,
        onItemSelected: (index) {
          setState(() => selectedIndex = index);
        },
      ),

    );
  }

  // ---------------- PAYMENT OPTION TILE ----------------
  Widget paymentOptionWidget({
    required String title,
    required String img,
    required String value,
  }) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedMethod = value;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Image.asset(img, width: 40, height: 40),
            const SizedBox(width: 15),
            Text(
              title,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            Container(
              height: 24,
              width: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selectedMethod == value
                      ? Colors.green
                      : Colors.grey.shade400,
                  width: 2,
                ),
              ),
              child: selectedMethod == value
                  ? Container(
                margin: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.green,
                ),
              )
                  : null,
            )
          ],
        ),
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