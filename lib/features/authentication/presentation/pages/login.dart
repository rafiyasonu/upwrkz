import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/features/authentication/presentation/pages/signup.dart';import '../../../../Utils/auth_user.dart';


import '../../../../core/session/session.dart';
import '../../../../core/widgets/buttons/dynamic_button.dart';
import '../../../../core/widgets/textfields/my_text_field.dart';
import '../../../dashboard/presentation/pages/employer_dashboard.dart';
import '../../../dashboard/presentation/pages/freelancer_dashboard.dart';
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

  static const String staticPassword = "123456";
  bool isLoading = false;


  @override
  void initState() {
    super.initState();
    emailController.addListener(_validateForm);
    passwordController.addListener(_validateForm);
  }

  void _validateForm() {
    setState(() {
      isButtonEnabled =
          emailController.text.isNotEmpty &&
          passwordController.text == staticPassword;
    });
  }

  void _login() async {
    if (!isButtonEnabled) return;

    setState(() {
      isLoading = true;
    });

    try {
      final response = await AuthUser().callApi(
        method: "POST",
        api: "/login",
        data: {
          "email": emailController.text.trim(),
          "password": passwordController.text.trim(),
        },
      );

      print("LOGIN RESPONSE: $response");

      if (response["status"] == 1) {
        final data = response["response"]["data"];

        /// Extract memberId
        final memberId = data["user_id"]?.toString();

        if (memberId == null) {
          _showError("Invalid login response. member_id missing.");
          return;
        }

        print("✅ Extracted member_id = $memberId");

        final prefs = await SharedPreferences.getInstance();

        // 🔥 Save only member_id (needed by some APIs)
        await prefs.setString("member_id", memberId);

        // ❗ SAVE FULL RESPONSE INCLUDING "response" AND "member_token"
        await prefs.setString("member_data", jsonEncode(response));

        print("💾 SAVED MEMBER DATA = ${jsonEncode(response)}");

        // Set session type (your existing logic)
        userSession.isFreelancer = true;

        // Navigate to dashboard
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const EmployerDashboard()),
        );
      } else {
        _showError(response["message"] ?? "Login failed, try again");
      }
    } catch (e) {
      _showError("Something went wrong. Please try again.");
      print("Login Error: $e");
    }

    setState(() {
      isLoading = false;
    });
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
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(0, 0, 0, 60),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () {
                          Navigator.pop(context); // ← Go back
                        },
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
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsetsDirectional.fromSTEB(
                              6,
                              0,
                              0,
                              0,
                            ),
                            child: Icon(
                              Icons.arrow_back_ios,
                              size: 18, // optional: reduce size so it fits nicely
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Text(
                  "Log In",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  "Enter your email and password to securely access and manage your account.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textColor, fontSize: 14, fontWeight: FontWeight.w500,),
                ),
                const SizedBox(height: 30),

                // Email Field
                MyTextField(
                  controller: emailController,
                  label: "Email Address",
                  prefixIcon: Icons.email,
                  keyboardType: TextInputType.emailAddress,
                ),


                const SizedBox(height: 15),

                // Password Field
                MyTextField(
                  controller: passwordController,
                  label: "Your Password",
                  prefixIcon: Icons.lock,
                  suffixIcon: Icons.visibility_off_outlined,
                  obscureText: true,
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
                        fontSize: 13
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
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500,),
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
                const SizedBox(height: 20),
                Divider(
                  thickness: 1,
                  color: Colors.black12, // you can use AppColors.subtitleColor.withOpacity(0.3)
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
