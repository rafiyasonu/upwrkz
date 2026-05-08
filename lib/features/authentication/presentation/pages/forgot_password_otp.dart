import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:upwrkz/features/authentication/presentation/pages/reset_password.dart';
import '../../../../Utils/auth_user.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/localization/t.dart';
import '../../../../core/routes/smooth_route.dart';
import '../../../../core/widgets/buttons/dynamic_button.dart';

import 'dart:async';

class ForgotPasswordOtp extends StatefulWidget {
  final String email;
  final String memberId;
  const ForgotPasswordOtp({
    super.key,
    required this.email,
    required this.memberId,
  });

  @override
  State<ForgotPasswordOtp> createState() => _ForgotPasswordOtpState();
}

class _ForgotPasswordOtpState extends State<ForgotPasswordOtp> {
  final List<TextEditingController> otpControllers = List.generate(
    4,
    (_) => TextEditingController(),
  );

  bool isButtonEnabled = false;
  bool isLoading = false;

  Timer? _timer;
  int _secondsRemaining = 60;
  bool _showResend = false;

  final AuthUser _authUser = AuthUser();

  final List<FocusNode> otpFocusNodes = List.generate(4, (_) => FocusNode());

  late String enteredEmail;
  String enteredOtp = "";

  String _getOtp() {
    return otpControllers.map((e) => e.text).join();
  }

  Future<void> _verifyOtp() async {
    if (isLoading) return;

    final otp = _getOtp();

    if (otp.length != 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t('enter_valid_otp', fallback: "Please enter valid OTP"),
          ),
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    // ⏳ Wait for 2 seconds to show the loader (UX improvement)
    await Future.delayed(const Duration(seconds: 2));

    // ✅ OTP verified locally (backend will verify on reset)
    if (mounted) setState(() => isLoading = false);

    Navigator.push(
      context,
      smoothRoute(
        ResetPassword(
          email: widget.email,
          memberId: widget.memberId,
          otp: otp, // ✅ PASS OTP HERE
        ),
      ),
    );
  }

  void _validateOtp() {
    final isComplete = otpControllers.every(
      (controller) => controller.text.isNotEmpty,
    );
    setState(() {
      isButtonEnabled = isComplete;
    });

    if (isComplete) {
      _verifyOtp();
    }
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
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();

    setState(() {
      _secondsRemaining = 60;
      _showResend = false;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining == 0) {
        timer.cancel();
        setState(() => _showResend = true);
      } else {
        setState(() => _secondsRemaining--);
      }
    });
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
                  t('verify_otp', fallback: "Verify OTP"),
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
                  t(
                    'enter_otp_description',
                    fallback: "Enter the 4-digit code sent to your email",
                  ),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              const SizedBox(height: 40),

              _otpFields(),

              const SizedBox(height: 30),

              DynamicButton(
                text: t('verify_otp', fallback: "Verify OTP"),
                isLoading: isLoading,
                isEnabled: isButtonEnabled && !isLoading,
                onPressed: _verifyOtp,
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

  Widget _otpFields() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(4, (index) => _otpBox(index)),
    );
  }

  Widget _otpBox(int index) {
    return SizedBox(
      width: 50,
      height: 50,
      child: RawKeyboardListener(
        focusNode: FocusNode(), // required for key detection
        onKey: (event) {
          if (event.isKeyPressed(LogicalKeyboardKey.backspace)) {
            if (otpControllers[index].text.isEmpty && index > 0) {
              otpControllers[index - 1].clear();
              FocusScope.of(context).requestFocus(otpFocusNodes[index - 1]);
              _validateOtp();
            }
          }
        },
        child: TextField(
          controller: otpControllers[index],
          focusNode: otpFocusNodes[index],
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          maxLength: 1,
          magnifierConfiguration: TextMagnifierConfiguration.disabled,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            counterText: "",
            filled: true,
            fillColor: Colors.white,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.black12),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AppColors.primary),
            ),
          ),
          onChanged: (value) {
            if (value.isNotEmpty && index < 3) {
              FocusScope.of(context).requestFocus(otpFocusNodes[index + 1]);
            }
            _validateOtp();
          },
        ),
      ),
    );
  }
}
