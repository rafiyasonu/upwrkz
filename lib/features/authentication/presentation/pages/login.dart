import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';

import 'package:upwrkz/core/constants/colors.dart';
import '../../../../Utils/auth_user.dart';
import '../../../../core/services/presence_service.dart';
import '../../../../core/services/pusher_service.dart';
import '../../../../core/session/session.dart';
import '../../../../core/widgets/buttons/dynamic_button.dart';
import '../../../../core/widgets/textfields/my_text_field.dart';
import '../../../bottom_navigation/base_nav_screen.dart';
import 'forgot_password.dart';
import 'signup.dart';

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

  Map<String, dynamic>? _loginResponseData;
  Map<String, dynamic>? _userData; // Store extracted user data

  // ================= VALIDATION =================

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  bool _isValidPassword(String password) {
    return RegExp(r'^[A-Za-z\d]{6,}$').hasMatch(password);
  }

  void _validateForm() {
    setState(() {
      if (emailController.text.isEmpty) {
        emailError = "Email is required";
      } else if (!_isValidEmail(emailController.text)) {
        emailError = "Enter a valid email";
      } else {
        emailError = null;
      }

      if (passwordController.text.isEmpty) {
        passwordError = "Password is required";
      } else if (!_isValidPassword(passwordController.text)) {
        passwordError = "Minimum 6 letters or numbers";
      } else {
        passwordError = null;
      }

      isButtonEnabled = emailError == null && passwordError == null;
    });
  }

  Future<void> _subscribeUserChannel(String memberId) async {
    final channelName = "private-channel_room_$memberId";

    try {
      // 🔥 Unsubscribe first
      await PusherService().unsubscribe(channelName);

      await PusherService().subscribe(
        channelName: channelName,
        onEvent: (data) {
          debugPrint("📩 REALTIME EVENT: $data");
          _handlePusherEvent(data);
        },
      );

      debugPrint("✅ Subscribed to $channelName");
    } catch (e) {
      debugPrint("❌ Subscribe error: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    emailController.addListener(_validateForm);
    passwordController.addListener(_validateForm);
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // ================= ONE SIGNAL =================

  Future<void> _registerDeviceWithOneSignal() async {
    try {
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

  void _handlePusherEvent(Map<String, dynamic> data) {
    debugPrint("🔄 Processing event: $data");

    // Skip internal Pusher events
    if (data.containsKey('event') && data['event'].toString().startsWith('pusher:')) {
      return;
    }

    if (data.containsKey('type')) {
      switch (data['type']) {
        case 'new_message':
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('New message: ${data['message'] ?? ''}'),
                backgroundColor: Colors.blue,
                duration: const Duration(seconds: 3),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
          break;
        case 'notification':
          debugPrint("📢 Notification received: ${data['message']}");
          break;
        default:
          debugPrint("📨 Other event type: ${data['type']}");
          break;
      }
    }
  }

  Future<void> _subscribePresenceChannel() async {
    const channelName = "presence-online-users";

    try {
      await PusherService().unsubscribe(channelName);

      await PusherService().subscribePresence(
        channelName: channelName,

        onSubscriptionSucceeded: (members) {
          debugPrint("🟢 SUBSCRIPTION SUCCESS");
          debugPrint("🟢 TOTAL MEMBERS: ${members.length}");

          final ids = members.map((m) => m.userId).toSet();

          debugPrint("🟢 ONLINE MEMBER IDS: $ids");

          PresenceService().setInitialMembers(members);
        },

        onMemberAdded: (member) {
          debugPrint("➕ MEMBER JOINED: ${member.userId}");
          PresenceService().addMember(member);
        },

        onMemberRemoved: (member) {
          debugPrint("➖ MEMBER LEFT: ${member.userId}");
          PresenceService().removeMember(member);
        },
      );

      debugPrint("✅ Presence channel subscribed");
    } catch (e) {
      debugPrint("❌ Presence error: $e");
    }
  }
  // ================= LOGIN =================

  void _login() async {
    if (!isButtonEnabled) {
      _showError("Please fix the errors before continuing");
      return;
    }

    setState(() => isLoading = true);

    try {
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

      if (response != null && response["status"] == 1) {
        final responseData = response["response"] ?? {};
        final data = responseData["data"] ?? {};

        _userData = data;

        final memberType = data["member_type"] ?? "";
        final memberId = data["member_id"].toString();

        userSession.setUser(
          isFreelancer: memberType == 'F',
          memberId: memberId,
          name: data["profile_name"] ?? data["member_name"] ?? "",
          countryCode: data["country_code"] ?? "",
          authToken: data["member_token"] ?? "",
          userType: memberType,
        );

        await prefs.setString("member_id", memberId);
        await prefs.setString("member_type", memberType);
        await prefs.setString("profile_name", data["profile_name"] ?? "");
        await prefs.setString("logo", data["logo"] ?? "");
        await prefs.setString("member_data", jsonEncode(response));
        await prefs.setBool('onboarding_done', true);

        await _registerDeviceWithOneSignal();

        await PusherService().waitForConnection();

        // Subscribe to user channel
        await _subscribeUserChannel(memberId);

        // Subscribe to presence channel and wait for it to complete
        await _subscribePresenceChannel();

        // Give a moment for the subscription to fully initialize
        await Future.delayed(const Duration(milliseconds: 500));

        debugPrint("🟢 ONLINE USERS AFTER DELAY: ${PresenceService().onlineMembers}");
        debugPrint("FINAL ONLINE MEMBERS SET: ${PresenceService().onlineMembers}");

        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => const BaseNavScreen(initialIndex: 0),
            ),
          );
        }
      } else {
        _showError(response?["message"] ?? "Invalid email or password");
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
      _showError("An error occurred. Please try again.");
      debugPrint("❌ Login error: $e");
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _navigateToForgotPassword() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ForgotPassword()),
    );
  }

  void _navigateToSignUp() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const Signup()),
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
      child: Image.asset(asset, fit: BoxFit.contain),
    );
  }

  // ================= UI =================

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
                const SizedBox(height: 40),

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

                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _navigateToForgotPassword,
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

                DynamicButton(
                  text: isLoading ? "Please wait..." : "Login",
                  isEnabled: !isLoading && isButtonEnabled,
                  onPressed: _login,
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
                      onTap: _navigateToSignUp,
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

                const SizedBox(height: 30),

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

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _socialButton('assets/images/facebook.png'),
                    const SizedBox(width: 15),
                    _socialButton('assets/images/google.png'),
                  ],
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}