import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/features/authentication/presentation/pages/signup.dart';
import '../../../../Utils/auth_user.dart';

import 'dart:io';
import 'package:onesignal_flutter/onesignal_flutter.dart';

import '../../../../core/session/session.dart';
import '../../../../core/widgets/buttons/dynamic_button.dart';
import '../../../../core/widgets/textfields/my_text_field.dart';
import '../../../bottom_navigation/base_nav_screen.dart';
import 'forgot_password.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool isButtonEnabled = false;
  bool isLoading = false;
  bool isPasswordVisible = false;

  String? emailError;
  String? passwordError;

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  bool _isValidPassword(String password) {
    return RegExp(r'^[A-Za-z\d]{6,}$').hasMatch(password);
  }

  Future<void> _registerDeviceWithOneSignal() async {
    // 🔔 Ask permission AFTER login
    final granted = await OneSignal.Notifications.requestPermission(true);
    debugPrint("🔔 Notification permission granted: $granted");

    if (!granted) return;

    // 🆔 Get Player ID
    final pushSub = OneSignal.User.pushSubscription;
    final playerId = pushSub.id;

    debugPrint("🆔 OneSignal Player ID: $playerId");

    if (playerId == null || playerId.isEmpty) return;

    try {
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

  @override
  void initState() {
    super.initState();
    emailController.addListener(_validateForm);
    passwordController.addListener(_validateForm);
  }

  void _validateForm() {
    setState(() {
      // EMAIL
      if (emailController.text.isEmpty) {
        emailError = "Email is required";
      } else if (!_isValidEmail(emailController.text)) {
        emailError = "Enter a valid email address";
      } else {
        emailError = null;
      }

      // PASSWORD
      if (passwordController.text.isEmpty) {
        passwordError = "Password is required";
      } else if (!_isValidPassword(passwordController.text)) {
        passwordError =
        "Min 6 characters, use only letters and numbers.";
      } else {
        passwordError = null;
      }

      isButtonEnabled =
          emailError == null &&
              passwordError == null;
    });
  }

  void _login() async {
    setState(() => isLoading = true);

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("member_data");

    final response = await AuthUser().callApi(
      method: "POST",
      api: "/login",
      requireAuth: false,
      data: {
        "email": emailController.text.trim(),
        "password": passwordController.text.trim(),
      },
    );
    if (response != null) {
      debugPrint("🔐 FULL LOGIN RESPONSE ↓↓↓");
      debugPrint(const JsonEncoder.withIndent('  ').convert(response));
    }

    if (response != null && response["status"] == 1) {
      final data = response["response"]["data"];
      final memberType = data["member_type"];

      userSession.setUser(
        isFreelancer: memberType == 'F',
        memberId: data["member_id"].toString(),
        name: data["member_name"],
        countryCode: data["country_code"],
        authToken: data["member_token"],
        userType: data["member_type"],
      );

      debugPrint(
        "✅ LOGIN SESSION SET => ID=${data["member_id"]}, TYPE=$memberType",
      );

      // ✅ STEP 3: Persist to SharedPreferences
      final memberId = data["member_id"].toString();
      await prefs.setString("member_type", memberType);
      await prefs.setString("member_id", memberId);
      await prefs.setString("member_data", jsonEncode(response));
      await prefs.setBool('onboarding_done', true);

      // ✅ Register device AFTER login & session setup
      await _registerDeviceWithOneSignal();
      // ✅ STEP 4: Navigate
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const BaseNavScreen(initialIndex: 0),
        ),
      );
    } else {
      _showError("Invalid email or password");
    }

    setState(() => isLoading = false);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(15, 10, 15, 0),
          child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 30),
                const Text(
                  "Log In",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: const Text(
                    "Enter your email and password to securely access and manage your account.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 40), // Increased from 30 to 40 for better spacing

                MyTextField(
                  controller: emailController,
                  label: "Email Address",
                  prefixIcon: Icons.email,
                  keyboardType: TextInputType.emailAddress,
                  isError: emailError != null,
                  errorText: emailError,
                  onChanged: (_) => _validateForm(),
                ),


                const SizedBox(height: 15),

                MyTextField(
                  controller: passwordController,
                  label: "Your Password",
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
                  isError: passwordError != null,
                  errorText: passwordError,
                  onChanged: (_) => _validateForm(),
                ),

                // Forget Password
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ForgotPassword(),
                        ),
                      );
                    },
                    child: const Text(
                      "Forgot Password",
                      style: TextStyle(
                        color: AppColors.textColor,
                        fontWeight: FontWeight.w500,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Login Button
                DynamicButton(
                  text: isLoading ? "Please wait..." : "Login",
                  isEnabled: !isLoading && isButtonEnabled,
                  onPressed: () {
                    _login();
                  },
                ),

                const SizedBox(height: 15),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Do not have an account? ",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const Signup()),
                        );
                      },
                      child: const Text(
                        "Sign up now",
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30), // Increased from 20 to 30
                Divider(
                  thickness: 1,
                  color: Colors.black12,
                ),
                const SizedBox(height: 15),
                const Text(
                  "Or continue with",
                  style: TextStyle(
                    color: AppColors.subtitleColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 15),

                // Social Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _socialButton('assets/images/facebook.png'),
                    const SizedBox(width: 15),
                    _socialButton('assets/images/google.png'),
                  ],
                ),
                
                // Add some bottom padding for better scrolling
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _socialButton(String asset) {
    return Container(
      height: 40,
      width: 40,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Image.asset(asset),
    );
  }
}