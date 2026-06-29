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
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFFFEE2E2),
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.warning_amber_rounded,
                    color: Color(0xFFEF4444),
                    size: 28,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  t(
                    'delete_withdraw_method',
                    fallback: "Delete Withdraw Method",
                  ),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF111827),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  t(
                    'confirm_delete_withdraw_method',
                    fallback:
                        "Are you sure you want to delete this withdraw method?",
                  ),
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF6B7280),
                    height: 1.3,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF4B5563),
                          side: const BorderSide(color: Color(0xFFE5E7EB)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        child: Text(
                          t('cancel', fallback: "Cancel"),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          Navigator.pop(context);

                          // Find the item to remove
                          final removedItem = withdrawAccounts.firstWhere(
                            (e) => e.accountId == accountId,
                          );

                          // Optimistic update
                          setState(() {
                            withdrawAccounts.removeWhere(
                              (e) => e.accountId == accountId,
                            );
                          });

                          // Call API
                          final success = await _withdrawService
                              .removeWithdrawAccount(accountId: accountId);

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
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFEF4444),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        child: Text(
                          t('delete', fallback: "Delete"),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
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
      backgroundColor: const Color.fromARGB(255, 253, 252, 250),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsGeometry.fromSTEB(15, 45, 15, 20),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: const Icon(
                    Icons.arrow_back,
                    size: 20,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(width: 15),
                Text(
                  t('withdraw_amount', fallback: "Withdraw Amount"),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF111827),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 5),
                    Text(
                      t('add_amount', fallback: "Add Amount"),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF111827),
                      ),
                    ),
                    const SizedBox(height: 10),
                    PillTextField(
                      controller: _amountCtrl,
                      hintText: t('amount', fallback: "Amount"),
                    ),
                    const SizedBox(height: 12),

                    /// Processing fee badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFDBEAFE)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            size: 14,
                            color: Color(0xFF1E40AF),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            t('processing_fee', fallback: "Processing Fee:"),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: Color(0xFF1E40AF),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            t(
                              'processing_fee_percentage',
                              fallback: "2.9% + \$0.30",
                            ),
                            style: const TextStyle(
                              color: Color(0xFF1E40AF),
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 25),
                    Text(
                      t('payment_options', fallback: "Payment options"),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF111827),
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (isCheckingAuth)
                      const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      )
                    else if (!isCheckingAuth &&
                        !isLoading &&
                        withdrawAccounts.isEmpty)
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(height: 30),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF3F4F6),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.payment_rounded,
                                size: 48,
                                color: Colors.black26,
                              ),
                            ),
                            const SizedBox(height: 15),
                            Text(
                              t(
                                'no_payment_methods_found',
                                fallback: "No payment methods found",
                              ),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.black54,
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
                                color: Colors.black38,
                              ),
                            ),
                          ],
                        ),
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
              padding: const EdgeInsets.fromLTRB(15, 10, 15, 10),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: _showAddPaymentMethodPopup,
                      child: Container(
                        height: 48,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: AppColors.primary,
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(10),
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
                                fontWeight: FontWeight.w700,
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
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(
                                0xFF10B981,
                              ).withValues(alpha: 0.2),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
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
                                      fontWeight: FontWeight.w700,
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
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected ? AppColors.primary : const Color(0xFFF1F3F5),
            width: isSelected ? 2 : 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Image.asset(img, width: 32, height: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF111827),
                ),
              ),
            ),
            if (isSelected)
              Container(
                margin: const EdgeInsets.only(right: 12),
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 14),
              ),
            GestureDetector(
              onTap: () => _showDeleteDialog(value),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  color: Color(0xFFEF4444),
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
