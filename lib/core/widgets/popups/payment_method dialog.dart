import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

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

  final TextEditingController paypalEmailCtrl = TextEditingController();

  final TextEditingController bankNameCtrl = TextEditingController();
  final TextEditingController accountNumberCtrl = TextEditingController();
  final TextEditingController swiftCodeCtrl = TextEditingController();
  final TextEditingController ibanCtrl = TextEditingController();

  final WithdrawService _withdrawService = WithdrawService();

  Future<bool> savePaymentMethod() async {
    try {
      if (selectedMethod == 'Paypal') {
        if (paypalEmailCtrl.text.trim().isEmpty) {
          _showError("Please enter PayPal email");
          return false;
        }

        return await _withdrawService.savePaypal(
          memberId: 1,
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
          memberId: 1,
          bankName: bankNameCtrl.text.trim(),
          accountNumber: accountNumberCtrl.text.trim(),
          swiftCode: swiftCodeCtrl.text.trim(),
          iban: ibanCtrl.text.trim(),
        );
      }
    } catch (e) {
      _showError("Something went wrong");
      return false;
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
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
                    title: "Save",
                    onTap: () async {
                      final success = await savePaymentMethod();
                      if (success) {
                        Navigator.pop(context, true);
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

  /// HEADER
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

  /// DROPDOWN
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


  /// PAYPAL FIELDS
  Widget _paypalFields() {
    return OnboardingTextField(
      controller: paypalEmailCtrl,
      label: "Account Email ID",
    );
  }

  /// BANK FIELDS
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

  void _onSave() {
    if (selectedMethod == 'Paypal') {
      print('Paypal Email: ${paypalEmailCtrl.text}');
    } else {
      print('Bank Name: ${bankNameCtrl.text}');
      print('Account No: ${accountNumberCtrl.text}');
      print('Swift: ${swiftCodeCtrl.text}');
      print('IBAN: ${ibanCtrl.text}');
    }

    Navigator.pop(context);
  }
}
