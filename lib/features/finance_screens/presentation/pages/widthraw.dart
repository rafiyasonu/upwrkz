import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/localization/t.dart';
import '../../../../Utils/auth_user.dart';
import '../../../../core/widgets/popups/payment_method dialog.dart';
import '../../../../core/widgets/textfields/pill_text_field.dart';
import '../../data/models/withdraw_account_model.dart';
import '../../services/withdraw_service.dart';

class Withdraw extends StatefulWidget {
  const Withdraw({super.key});

  @override
  State<Withdraw> createState() => _WithdrawState();
}

class _WithdrawState extends State<Withdraw> {
  final TextEditingController _amountCtrl = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final WithdrawService _withdrawService = WithdrawService();
  final AuthUser _authUser = AuthUser();

  List<WithdrawAccount> withdrawAccounts = [];
  bool isLoading = false;
  bool isCheckingAuth = true;
  bool isWithdrawing = false;

  String? selectedAccountId;
  String? selectedPaymentType;

  @override
  void initState() {
    super.initState();
    _checkAuthAndLoadData();
  }

  Future<void> _checkAuthAndLoadData() async {
    final isAuthenticated = await _authUser.isAuthenticated();

    setState(() {
      isCheckingAuth = false;
    });

    if (isAuthenticated) {
      await _loadPaymentMethods();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t(
              'please_login_to_view_payment_methods',
              fallback: "Please login to view your payment methods",
            ),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _loadPaymentMethods() async {
    setState(() => isLoading = true);

    try {
      final list = await _withdrawService.getWithdrawAccounts();

      setState(() {
        withdrawAccounts = list;
        isLoading = false;
      });

      print("✅ Loaded ${list.length} payment methods");
    } catch (e) {
      print("❌ Error loading payment methods: $e");
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t(
              'error_loading_payment_methods',
              fallback: "Error loading payment methods: $e",
            ),
          ),
        ),
      );
    }
  }

  void _showDeleteDialog(String accountId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            t('delete_withdraw_method', fallback: "Delete Withdraw Method"),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          content: Text(
            t(
              'confirm_delete_withdraw_method',
              fallback: "Are you sure you want to delete this withdraw method?",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(t('cancel', fallback: "Cancel")),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);

                // Find the item to remove
                final removedItem = withdrawAccounts.firstWhere(
                  (e) => e.accountId == accountId,
                );

                // Optimistic update
                setState(() {
                  withdrawAccounts.removeWhere((e) => e.accountId == accountId);
                });

                // Call API
                final success = await _withdrawService.removeWithdrawAccount(
                  accountId: accountId,
                );

                // Rollback if failed
                if (!success) {
                  setState(() {
                    withdrawAccounts.add(removedItem);
                  });

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        t(
                          'failed_to_delete_account',
                          fallback: "Failed to delete account",
                        ),
                      ),
                      backgroundColor: Colors.red,
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        t(
                          'account_removed_successfully',
                          fallback: "Account removed successfully",
                        ),
                      ),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              },
              child: Text(
                t('delete', fallback: "Delete"),
                style: const TextStyle(color: Colors.red),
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
      barrierDismissible: true,
      builder: (_) => const PaymentMethodDialog(),
    );

    if (result == true) {
      await _loadPaymentMethods();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF6F4F1),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsGeometry.fromSTEB(15, 38, 15, 10),
            child: Row(
              children: [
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
                Text(
                  t('withdraw_amount', fallback: "Withdraw Amount"),
                  style: const TextStyle(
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
                    _sectionTitle(
                      t('add', fallback: "Add "),
                      t('amount', fallback: "Amount"),
                    ),
                    const SizedBox(height: 10),
                    PillTextField(
                      controller: _amountCtrl,
                      hintText: t('amount', fallback: "Amount"),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Text(
                          t('processing_fee', fallback: "Processing Fee:"),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          t(
                            'processing_fee_percentage',
                            fallback: "2.9% + \$0.30",
                          ),
                          style: const TextStyle(
                            color: Colors.black54,
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      t('payment_options', fallback: "Payment options"),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 15),
                    if (isCheckingAuth)
                      const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      )
                    else if (!isCheckingAuth &&
                        !isLoading &&
                        withdrawAccounts.isEmpty)
                      Column(
                        children: [
                          const Icon(
                            Icons.payment,
                            size: 64,
                            color: Colors.grey,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            t(
                              'no_payment_methods_found',
                              fallback: "No payment methods found",
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            t(
                              'tap_add_more_to_add_payment_method',
                              fallback:
                                  "Tap 'Add More' to add a payment method",
                            ),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      )
                    else if (isLoading)
                      const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      )
                    else
                      Column(
                        children: withdrawAccounts.map((account) {
                          return _paymentOptionWidget(
                            title: account.paymentType == 'paypal'
                                ? account.accountHeading
                                : "${t('ac', fallback: "A/C")}: ${account.accountHeading}",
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
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.add,
                              color: AppColors.primary,
                              size: 18,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              t('add_more', fallback: "Add More"),
                              style: const TextStyle(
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
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: isWithdrawing
                          ? null
                          : () async {
                              if (_amountCtrl.text.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      t(
                                        'please_enter_amount',
                                        fallback: "Please enter amount",
                                      ),
                                    ),
                                  ),
                                );
                                return;
                              }

                              if (selectedAccountId == null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      t(
                                        'please_select_payment_method',
                                        fallback:
                                            "Please select a payment method",
                                      ),
                                    ),
                                  ),
                                );
                                return;
                              }

                              setState(() => isWithdrawing = true);

                              final success = await _withdrawService
                                  .processWithdraw(
                                    amount: _amountCtrl.text.trim(),
                                    paymentType: selectedPaymentType!,
                                    accountId: selectedAccountId!,
                                  );

                              setState(() => isWithdrawing = false);

                              if (success) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      t(
                                        'withdrawal_successful',
                                        fallback: "Withdrawal successful",
                                      ),
                                    ),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                                _amountCtrl.clear();
                                await _loadPaymentMethods();
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      t(
                                        'withdrawal_failed',
                                        fallback: "Withdrawal failed",
                                      ),
                                    ),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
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
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.account_balance_wallet,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    t('withdraw_now', fallback: "Withdraw Now"),
                                    style: const TextStyle(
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
          ),
        ],
      ),
    );
  }

  Widget _paymentOptionWidget({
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
              child: const Icon(Icons.delete_outline, color: Colors.red),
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
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}
