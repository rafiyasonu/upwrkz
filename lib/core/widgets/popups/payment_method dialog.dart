import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

import '../../../Utils/auth_user.dart';
import '../../../features/finance_screens/services/withdraw_service.dart';
import '../buttons/full_width_button.dart';
import '../textfields/onboarding_dropdown_field.dart';
import '../textfields/onboarding_textfield.dart';

class PaymentMethodDialog extends StatefulWidget {
  const PaymentMethodDialog({super.key});

  @override
  State<PaymentMethodDialog> createState() => _PaymentMethodDialogState();
}

class _PaymentMethodDialogState extends State<PaymentMethodDialog> {
  String selectedMethod = 'Paypal';
  bool isSaving = false;

  final TextEditingController paypalEmailCtrl = TextEditingController();

  final TextEditingController bankNameCtrl = TextEditingController();
  final TextEditingController accountNumberCtrl = TextEditingController();
  final TextEditingController swiftCodeCtrl = TextEditingController();
  final TextEditingController ibanCtrl = TextEditingController();

  final WithdrawService _withdrawService = WithdrawService();
  final AuthUser _authUser = AuthUser();

  Future<bool> savePaymentMethod() async {
    final isAuthenticated = await _authUser.isAuthenticated();
    if (!isAuthenticated) {
      _showError("Please login to add payment method");
      return false;
    }

    try {
      if (selectedMethod == 'Paypal') {
        if (paypalEmailCtrl.text.trim().isEmpty) {
          _showError("Please enter PayPal email");
          return false;
        }

        return await _withdrawService.savePaypal(
          paypalEmail: paypalEmailCtrl.text.trim(),
        );
      } else {
        if (bankNameCtrl.text.isEmpty ||
            accountNumberCtrl.text.isEmpty ||
            swiftCodeCtrl.text.isEmpty ||
            ibanCtrl.text.isEmpty) {
          _showError("Please fill all bank details");
          return false;
        }

        return await _withdrawService.saveBank(
          bankName: bankNameCtrl.text.trim(),
          accountNumber: accountNumberCtrl.text.trim(),
          swiftCode: swiftCodeCtrl.text.trim(),
          iban: ibanCtrl.text.trim(),
        );
      }
    } catch (e) {
      print("❌ Error saving payment method: $e");
      _showError("Something went wrong");
      return false;
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showSuccess(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: Colors.white,
      child: SizedBox(
        width: 500,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _header(context),
            Padding(
              padding: const EdgeInsetsGeometry.fromSTEB(10, 20, 10, 20),
              child: Column(
                children: [
                  _methodDropdown(),
                  const SizedBox(height: 12),
                  if (selectedMethod == 'Paypal') _paypalFields(),
                  if (selectedMethod == 'Bank') _bankFields(),
                  const SizedBox(height: 20),
                  FullWidthButton(
                    title: isSaving ? "Saving..." : "Save",
                    onTap: isSaving ? null : () async {
                      setState(() => isSaving = true);

                      final success = await savePaymentMethod();

                      setState(() => isSaving = false);

                      if (success) {
                        _showSuccess("Payment method saved successfully");
                        Future.delayed(const Duration(milliseconds: 500), () {
                          if (mounted) {
                            Navigator.pop(context, true);
                          }
                        });
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: const BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Payment Method',
            style: TextStyle(
              color: Colors.black87,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const Icon(
              Icons.close,
              size: 18,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _methodDropdown() {
    return OnboardingDropdownField(
      value: selectedMethod,
      hintText: 'Select Method',
      items: const ['Paypal', 'Bank'],
      onChanged: (value) {
        setState(() {
          selectedMethod = value!;
        });
      },
    );
  }

  Widget _paypalFields() {
    return OnboardingTextField(
      controller: paypalEmailCtrl,
      label: "Account Email ID",
      keyboardType: TextInputType.emailAddress,
    );
  }

  Widget _bankFields() {
    return Column(
      children: [
        OnboardingTextField(
          controller: bankNameCtrl,
          label: "Bank Name",
        ),
        const SizedBox(height: 12),
        OnboardingTextField(
          controller: accountNumberCtrl,
          label: "Account Number",
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 12),
        OnboardingTextField(
          controller: swiftCodeCtrl,
          label: "Swift Code",
        ),
        const SizedBox(height: 12),
        OnboardingTextField(
          controller: ibanCtrl,
          label: "IBAN",
        ),
      ],
    );
  }

  @override
  void dispose() {
    paypalEmailCtrl.dispose();
    bankNameCtrl.dispose();
    accountNumberCtrl.dispose();
    swiftCodeCtrl.dispose();
    ibanCtrl.dispose();
    super.dispose();
  }
}