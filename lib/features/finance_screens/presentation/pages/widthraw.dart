import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

import '../../../../core/widgets/bottom_navigation/bottom_navigation bar.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/buttons/full_width_button.dart';
import '../../../../core/widgets/buttons/two_action_button.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/popups/payment_method dialog.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../../core/widgets/textfields/pill_text_field.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';
import '../../data/models/withdraw_account_model.dart';
import '../../services/withdraw_service.dart';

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

  final WithdrawService _withdrawService = WithdrawService();

  List<WithdrawAccount> withdrawAccounts = [];
  bool isLoading = false;

  String? selectedAccountId;
  String? selectedPaymentType;
  bool isWithdrawing = false;

  void _showDeleteDialog(String accountId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            "Delete Withdraw Method",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          content: const Text(
            "Are you sure you want to delete this withdraw method?",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);

                // 🔥 1. Remove immediately
                final removedItem = withdrawAccounts.firstWhere(
                      (e) => e.accountId == accountId,
                );

                setState(() {
                  withdrawAccounts.removeWhere(
                        (e) => e.accountId == accountId,
                  );
                });

                // 🔥 2. Call API in background
                final success =
                await _withdrawService.removeWithdrawAccount(
                  memberId: 1, // later auth user
                  accountId: accountId,
                );

                // 🔥 3. If API fails, rollback
                if (!success) {
                  setState(() {
                    withdrawAccounts.add(removedItem);
                  });

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Failed to delete account"),
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Account removed successfully"),
                    ),
                  );
                }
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


  Future<void> _showAddPaymentMethodPopup() async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true, // ✅ allow outside tap
      builder: (_) => const PaymentMethodDialog(),
    );

    if (result == true) {
      _loadPaymentMethods(); // 🔁 refresh list
    }
  }

  @override
  void initState() {
    super.initState();
    _loadPaymentMethods();
  }

  Future<void> _loadPaymentMethods() async {
    setState(() => isLoading = true);

    final list = await _withdrawService.getWithdrawAccounts(
      memberId: 1, // later from auth user
    );

    setState(() {
      withdrawAccounts = list;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Color(0xFFF6F4F1),
      drawer: const Sidebar(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Padding(
            padding: const EdgeInsetsGeometry.fromSTEB(15, 38, 15, 10),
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
                const Text(
                  "Withdraw Amount",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),

              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 5),
                    _sectionTitle("Add ", "Amount"),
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

                    const SizedBox(height: 20),

                    const Text(
                      "Payment options",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 15),

                    if (isLoading)
                      const Center(child: CircularProgressIndicator())
                    else if (withdrawAccounts.isEmpty)
                      const Text("No payment methods found")
                    else
                      Column(
                        children: withdrawAccounts.map((account) {
                          return paymentOptionWidget(
                            title: account.paymentType == 'paypal'
                                ? account.accountHeading
                                : "A/C: ${account.accountHeading}",
                            img: account.paymentType == 'paypal'
                                ? "assets/images/paypal.png"
                                : "assets/images/bank.png",
                            value: account.accountId,
                            paymentType: account.paymentType,
                          );
                        }).toList(),
                      ),
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(15, 0, 15, 10),
              child: Row(
                children: [
                  /// ADD MORE
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: _showAddPaymentMethodPopup,
                      child: Container(
                        height: 52,
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.primary),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add, color: AppColors.primary, size: 18),
                            SizedBox(width: 6),
                            Text(
                              "Add More",
                              style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  /// WITHDRAW BUTTON
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: isWithdrawing
                          ? null
                          : () async {
                        if (_amountCtrl.text.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Please enter amount")),
                          );
                          return;
                        }

                        if (selectedAccountId == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Please select a payment method")),
                          );
                          return;
                        }

                        setState(() => isWithdrawing = true);

                        final success = await _withdrawService.processWithdraw(
                          memberId: 1,
                          amount: _amountCtrl.text.trim(),
                          paymentType: selectedPaymentType!,
                          accountId: selectedAccountId!,
                        );

                        setState(() => isWithdrawing = false);

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              success ? "Withdrawal successful" : "Withdrawal failed",
                            ),
                          ),
                        );

                        if (success) _amountCtrl.clear();
                      },
                      child: Container(
                        height: 52,
                        decoration: BoxDecoration(
                          color: const Color(0xFF64BE43),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF64BE43).withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: isWithdrawing
                            ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                            : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.account_balance_wallet,
                                color: Colors.white, size: 18),
                            SizedBox(width: 6),
                            Text(
                              "Withdraw Now",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )

        ],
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
    required String paymentType,
  }) {
    final isSelected = selectedAccountId == value;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedAccountId = value;
          selectedPaymentType = paymentType;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Image.asset(img, width: 30, height: 30),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            GestureDetector(
              onTap: () => _showDeleteDialog(value),
              child: const Icon(
                Icons.delete_outline,
                color: Colors.red,
              ),
            ),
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
        fontSize: 14,
        color: Colors.black87,
        fontWeight: FontWeight.w600,
      ),
      children: [
        TextSpan(
          text: bold,
          style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
        )
      ],
    ),
  );
}

