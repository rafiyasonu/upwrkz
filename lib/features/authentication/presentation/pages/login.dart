import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';

import 'package:upwrkz/core/constants/colors.dart';
import '../../../../Utils/auth_user.dart';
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

  late PusherChannelsFlutter _pusher;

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

  @override
  void initState() {
    super.initState();
    emailController.addListener(_validateForm);
    passwordController.addListener(_validateForm);
  }

  // ================= ONE SIGNAL =================

  Future<void> _registerDeviceWithOneSignal() async {
    final granted = await OneSignal.Notifications.requestPermission(true);
    if (!granted) return;

    final pushSub = OneSignal.User.pushSubscription;
    final playerId = pushSub.id;

    if (playerId == null || playerId.isEmpty) return;

    await AuthUser().callApi(
      method: "POST",
      api: "/user/add_device",
      requireAuth: true,
      data: {
        "device_type": Platform.isIOS ? "ios" : "android",
        "device_token": playerId,
      },
    );
  }

  // ================= PUSHER REALTIME =================

  Future<void> _initPusher() async {
    try {
      final memberId = userSession.memberId;

      if (memberId == null || memberId.isEmpty) {
        debugPrint("❌ Member ID missing");
        return;
      }

      _pusher = PusherChannelsFlutter.getInstance();

      await _pusher.init(
        apiKey: "YOUR_PUSHER_KEY",
        cluster: "YOUR_PUSHER_CLUSTER",
        onConnectionStateChange: (current, previous) {
          debugPrint("🔄 Pusher State: $current");
        },
        onError: (message, code, e) {
          debugPrint("❌ Pusher Error: $message");
        },

        // 🔐 REAL AUTHORIZER
        onAuthorizer: (channelName, socketId, options) async {
          debugPrint("🔐 Authorizing: $channelName");
          debugPrint("🔐 Socket: $socketId");

          final tokenJson = {
            "member_id": memberId,
          };

          final tokenData =
          base64Encode(utf8.encode(jsonEncode(tokenJson)));

          final response = await AuthUser().callApi(
            method: "POST",
            api: "/pusher/auth",
            requireAuth: true,
            data: {
              "channel_name": channelName,
              "socket_id": socketId,
              "tokendata": tokenData,
            },
          );

          return response;
        },
      );

      await _pusher.connect();

      await _pusher.subscribe(
        channelName: "private-channel_room_$memberId",
        onEvent: (event) {
          debugPrint("📩 REALTIME EVENT: ${event.data}");
        },
      );

      debugPrint("✅ Pusher Connected & Subscribed");
    } catch (e) {
      debugPrint("❌ Pusher Init Error: $e");
    }
  }

  // ================= LOGIN =================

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

    if (response != null && response["status"] == 1) {
      final data = response["response"]["data"];
      final memberType = data["member_type"];
      final memberId = data["member_id"].toString();

      userSession.setUser(
        isFreelancer: memberType == 'F',
        memberId: memberId,
        name: data["profile_name"],
        countryCode: "",
        authToken: data["member_token"],
        userType: memberType,
      );

      await prefs.setString("member_id", memberId);
      await prefs.setString("member_type", memberType);
      await prefs.setString("member_data", jsonEncode(response));
      await prefs.setBool('onboarding_done', true);

      // 🔔 Register device
      await _registerDeviceWithOneSignal();

      // 🚀 INIT REALTIME PUSHER
      await _initPusher();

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
      SnackBar(content: Text(message)),
    );
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              MyTextField(
                controller: emailController,
                label: "Email",
                prefixIcon: Icons.email,
                isError: emailError != null,
                errorText: emailError,
              ),
              const SizedBox(height: 15),
              MyTextField(
                controller: passwordController,
                label: "Password",
                prefixIcon: Icons.lock,
                obscureText: !isPasswordVisible,
                suffixIcon: isPasswordVisible
                    ? Icons.visibility
                    : Icons.visibility_off,
                onSuffixTap: () {
                  setState(() {
                    isPasswordVisible = !isPasswordVisible;
                  });
                },
                isError: passwordError != null,
                errorText: passwordError,
              ),
              const SizedBox(height: 20),
              DynamicButton(
                text: isLoading ? "Please wait..." : "Login",
                isEnabled: !isLoading && isButtonEnabled,
                onPressed: _login,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
