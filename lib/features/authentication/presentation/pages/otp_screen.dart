import 'dart:convert';
import 'dart:io';
import 'package:onesignal_flutter/onesignal_flutter.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upwrkz/features/job_post/presentation/pages/job_post_step_one.dart';
import 'package:upwrkz/features/profile_onboarding/presentation/pages/upload_profile.dart';
import '../../../../Utils/auth_user.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/localization/t.dart';
import '../../../../core/routes/smooth_route.dart';
import '../../../../core/session/session.dart';
import '../../../../core/widgets/buttons/dynamic_button.dart';

import 'dart:async';

class OtpScreen extends StatefulWidget {
  final String memberId;
  final bool isFreelancer;
  final String name;
  // final String? countryCode;
  final String countryCode;
  final String countryName;

  const OtpScreen({
    super.key,
    required this.memberId,
    required this.isFreelancer,
    required this.name,
    // required this.countryCode,
    required this.countryCode,
    required this.countryName,
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final List<TextEditingController> otpControllers = List.generate(
    4,
    (_) => TextEditingController(),
  );

  bool isButtonEnabled = false;
  bool isVerifying = false;
  bool isResending = false;

  Timer? _timer;
  int _secondsRemaining = 60;
  bool _showResend = false;

  final AuthUser _authUser = AuthUser();

  final List<FocusNode> otpFocusNodes = List.generate(4, (_) => FocusNode());

  Future<void> _registerDeviceWithOneSignal() async {
    try {
      final memberId = userSession.memberId;
      if (memberId == null || memberId.isEmpty) return;

      // 1️⃣ Login to OneSignal
      OneSignal.login(memberId);
      debugPrint("🔔 OneSignal login called for: $memberId");

      final granted = await OneSignal.Notifications.requestPermission(true);
      debugPrint("🔔 Notification permission granted: $granted");

      if (!granted) return;

      final pushSub = OneSignal.User.pushSubscription;
      final playerId = pushSub.id;

      debugPrint("🆔 OneSignal Player ID: $playerId");

      if (playerId == null || playerId.isEmpty) return;

      final response = await AuthUser().callApi(
        method: "POST",
        api: "/user/add_device",
        requireAuth: true,
        data: {
          "device_type": Platform.isIOS ? "ios" : "android",
          "device_token": playerId,
        },
      );

      debugPrint("📱 Add device response: $response");
    } catch (e) {
      debugPrint("❌ Add device failed: $e");
    }
  }

  Future<void> _verifyOtp() async {
    final otp = otpControllers.map((c) => c.text).join();

    setState(() => isVerifying = true);

    final response = await _authUser.callApi(
      method: "POST",
      api: "/verify_otp",
      requireAuth: false,
      data: {"otp": otp},
      extraQuery: {"member_id": widget.memberId},
    );

    if (response != null && response["status"] == 1) {
      final prefs = await SharedPreferences.getInstance();

      // 1️⃣ CLEAR OLD SESSION
      await prefs.remove("member_data");
      userSession.reset();

      // 2️⃣ SAVE RESPONSE
      await saveMemberData(response);

      // ✅ 3️⃣ SAVE MEMBER TYPE (🔥 THIS WAS MISSING)
      await prefs.setString("member_type", widget.isFreelancer ? "F" : "E");

      print("🔥 SAVED MEMBER TYPE: ${widget.isFreelancer ? 'F' : 'E'}");

      final data = response["response"]["data"];

      // 4️⃣ SET SESSION
      userSession.setUser(
        isFreelancer: widget.isFreelancer,
        memberId: data["member_id"].toString(),
        name: widget.name,
        countryCode: widget.countryCode,
        countryName: widget.countryName,
        authToken: data["member_token"],
      );

      print(
        "🔥 ACTIVE SESSION => "
        "memberId=${userSession.memberId}, "
        "name=${userSession.name}, "
        "country=${userSession.countryCode}",
      );

      // 4️⃣ SAVE NAME & COUNTRY TO BACKEND
      _authUser.callApi(
        method: "POST",
        api: "/user/save_profile",
        extraQuery: {"for": "basic_info"},
        data: {
          "member_id": widget.memberId,
          "profile_id": widget.memberId,
          "member_name": widget.name,
          "country": widget.countryCode, // ✅ THIS IS CRITICAL
        },
      );

      // 5️⃣ REGISTER DEVICE WITH ONESIGNAL
      _registerDeviceWithOneSignal();

      // 6️⃣ NAVIGATE
      final targetPage = widget.isFreelancer
          ? UploadProfile()
          : const JobPostStepOne(projectId: '');

      Navigator.pushAndRemoveUntil(
        context,
        smoothRoute(targetPage),
        (_) => false,
      );
    } else {
      setState(() => isVerifying = false);

      // 🔴 Show error message from backend
      if (mounted) {
        String errorMessage = response?["message"] ?? t('invalid_otp', fallback: "Invalid OTP");

        // ✅ EXTRACT FROM ERRORS ARRAY IF PRESENT
        if (response != null &&
            response["response"] != null &&
            response["response"]["errors"] != null) {
          final errors = response["response"]["errors"] as List;
          if (errors.isNotEmpty) {
            errorMessage = errors[0]["message"] ?? errorMessage;
          }
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              errorMessage,
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> saveMemberData(Map<String, dynamic> response) async {
    final prefs = await SharedPreferences.getInstance();
    final data = response["response"]["data"];

    await prefs.setString("member_data", jsonEncode(response));
    await prefs.setString("member_id", data["member_id"].toString());
    await prefs.setString("country_code", widget.countryCode);
    await prefs.setString("country_name", widget.countryName);

    // ✅ SAVE TOKEN ONLY IF PRESENT
    if (data["member_token"] != null) {
      await prefs.setString("member_token", data["member_token"]);
    }
  }

  Future<void> _resendOtpApi() async {
    setState(() => isResending = true);

    final response = await _authUser.callApi(
      method: "POST",
      api: "/resend_otp",
      requireAuth: false,
      data: {
        "resend": "1", // 🔑 required by backend
      },
      extraQuery: {
        "member_id": widget.memberId, // 🔑 query param
      },
    );

    setState(() => isResending = false);

    if (response != null && response["status"] == 1) {
      final otp = response["response"]?["code"];
      if (otp != null) {
        debugPrint("🔁 RESENT OTP: $otp");
      }

      _startTimer();

      // 🧹 Clear existing fields for the new OTP
      for (var controller in otpControllers) {
        controller.clear();
      }
      _validateOtp();
      if (mounted) {
        FocusScope.of(context).requestFocus(otpFocusNodes[0]);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.primary,
          content: Text(
            t(
              'otp_resent_success',
              fallback: "OTP has been resent successfully",
            ),
          ),
        ),
      );
    } else {
      if (mounted) {
        String errorMessage = response?["message"] ?? t('failed_resend_otp', fallback: "Failed to resend OTP");

        // ✅ EXTRACT FROM ERRORS ARRAY IF PRESENT
        if (response != null &&
            response["response"] != null &&
            response["response"]["errors"] != null) {
          final errors = response["response"]["errors"] as List;
          if (errors.isNotEmpty) {
            errorMessage = errors[0]["message"] ?? errorMessage;
          }
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              errorMessage,
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _validateOtp() {
    bool complete = otpControllers.every((c) => c.text.isNotEmpty);
    setState(() {
      isButtonEnabled = complete;
    });

    // 🚀 AUTO-VERIFY: If all fields are filled, trigger verification automatically
    if (complete && !isVerifying && !isResending) {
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
                    color: AppColors.textColor,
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
                isEnabled: isButtonEnabled && !isResending,
                isLoading: isVerifying,
                onPressed: _verifyOtp,
              ),

              const SizedBox(height: 20),

              _resendOtp(),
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

  Widget _resendOtp() {
    return Center(
      child: _showResend
          ? GestureDetector(
              onTap: (isVerifying || isResending) ? null : _resendOtpApi,
              child: Text(
                isResending
                    ? t('resending', fallback: "Resending...")
                    : t('resend_otp', fallback: "Resend OTP"),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.primary,
                ),
              ),
            )
          : Text(
              t(
                'resend_otp_in',
                fallback:
                    "Resend OTP in 00:${_secondsRemaining.toString().padLeft(2, '0')}",
              ),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
    );
  }
}
