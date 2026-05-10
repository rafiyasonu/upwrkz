import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../Utils/auth_user.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/localization/t.dart';
import '../../../../core/routes/smooth_route.dart';
import '../../../../core/widgets/buttons/dynamic_button.dart';

import 'dart:async';

import '../../../../core/widgets/textfields/my_text_field.dart';
import 'login.dart';

class ResetPassword extends StatefulWidget {
  final String email;
  final String memberId;
  final String otp;
  const ResetPassword({
    super.key,
    required this.email,
    required this.memberId,
    required this.otp,
  });

  @override
  State<ResetPassword> createState() => _ResetPasswordState();
}

class _ResetPasswordState extends State<ResetPassword> {
  final TextEditingController passwordController = TextEditingController();
  bool isPasswordVisible = false;
  final List<TextEditingController> otpControllers = List.generate(
    4,
        (_) => TextEditingController(),
  );

  bool isButtonEnabled = false;
  bool isLoading = false;

  Timer? _timer;
  final int _secondsRemaining = 60;
  final bool _showResend = false;

  final AuthUser _authUser = AuthUser();

  final List<FocusNode> otpFocusNodes = List.generate(4, (_) => FocusNode());

  late String enteredEmail;
  String enteredOtp = "";

  String _getOtp() {
    return otpControllers.map((e) => e.text).join();
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (var c in otpControllers) {
      c.dispose();
    }
    for (var f in otpFocusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    enteredEmail = widget.email;

    passwordController.addListener(_validateForm);
  }

  void _validateForm() {
    setState(() {
      isButtonEnabled = passwordController.text.length >= 6;
    });
  }

  Future<void> _resetPassword() async {
    if (!isButtonEnabled || isLoading) return;

    setState(() => isLoading = true);

    final response = await _authUser.callApi(
      method: "POST",
      api: "/reset_password",
      requireAuth: false, // 🔴 IMPORTANT
      data: {
        "email": widget.email,
        "otp": widget.otp, // ✅ now NOT empty
        "password": passwordController.text.trim(),
      },
    );

    setState(() => isLoading = false);

    if (response != null && response["status"] == 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
           backgroundColor: AppColors.primary,
          content: Text(t('password_reset_success', fallback: "Password reset successfully"))),
      );

      // 🔁 Navigate to Login screen
      Navigator.pushAndRemoveUntil(
        context,
        smoothRoute(const Login()),
            (route) => false,
      );
    } else {
      String errorMessage = response?["message"] ?? t('failed_reset_password', fallback: "Failed to reset password");

      // Check if there are specific field errors
      final errors = response?["response"]?["errors"];
      if (errors is List && errors.isNotEmpty) {
        errorMessage = errors.first["message"] ?? errorMessage;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(errorMessage),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(15, 10, 15, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _backButton(),

              const SizedBox(height: 40),

              Center(
                child: Text(
                  t('reset_password', fallback: "Reset Password"),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
              ),

              const SizedBox(height: 10),

              Center(
                child: Text(
                  t('create_new_password', fallback: "Create your new password"),
                  style: const TextStyle(
                    color: AppColors.textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              const SizedBox(height: 40),

              MyTextField(
                controller: passwordController,
                label: t('set_password', fallback: "Set Password"),
                prefixIcon: Icons.lock,
                obscureText: !isPasswordVisible,
                suffixIcon: isPasswordVisible
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                onSuffixTap: () {
                  setState(() {
                    isPasswordVisible = !isPasswordVisible;
                  });
                },
              ),

              const SizedBox(height: 30),

              DynamicButton(
                text: t('reset_password', fallback: "Reset Password"),
                isLoading: isLoading,
                isEnabled: isButtonEnabled && !isLoading,
                onPressed: _resetPassword,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // -------------------- UI COMPONENTS --------------------

  Widget _backButton() {
    return GestureDetector(
      onTap: () => Navigator.pop(context),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: const Padding(
          padding: EdgeInsetsDirectional.only(start: 6),
          child: Icon(Icons.arrow_back_ios, size: 18, color: Colors.white),
        ),
      ),
    );
  }
}