import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';

import 'package:upwrkz/core/constants/colors.dart';
import '../../../../Utils/auth_user.dart';
import '../../../../core/localization/t.dart';
import '../../../../core/routes/smooth_route.dart';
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
  Map<String, dynamic>? _loginResponseData;
  Map<String, dynamic>? _userData; // Store extracted user data

  // ================= VALIDATION =================

  bool _isValidEmail(String email) {
    return RegExp(
      r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
    ).hasMatch(email);
  }

  bool _isValidPassword(String password) {
    return RegExp(r'^[A-Za-z\d]{6,}$').hasMatch(password);
  }

  void _validateForm() {
    setState(() {
      // Email validation - only show error if field is not empty but invalid
      if (emailController.text.isNotEmpty &&
          !_isValidEmail(emailController.text)) {
        emailError = t('enter_valid_email', fallback: "Enter a valid email");
      } else {
        emailError = null;
      }

      // Password validation - only show error if field is not empty but invalid
      if (passwordController.text.isNotEmpty &&
          !_isValidPassword(passwordController.text)) {
        passwordError = t(
          'password_min_length',
          fallback: "Minimum 6 letters or numbers",
        );
      } else {
        passwordError = null;
      }

      // Button is enabled only if both fields are non-empty AND valid
      isButtonEnabled =
          emailController.text.isNotEmpty &&
          passwordController.text.isNotEmpty &&
          _isValidEmail(emailController.text) &&
          _isValidPassword(passwordController.text);
    });
  }

  @override
  void initState() {
    super.initState();
    emailController.addListener(_validateForm);
    passwordController.addListener(_validateForm);
  }

  @override
  void dispose() {
    _disconnectPusher();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _disconnectPusher() async {
    try {
      await _pusher.disconnect();
    } catch (e) {
      debugPrint("❌ Pusher disconnect error: $e");
    }
  }

  // ================= ONE SIGNAL =================

  Future<void> _registerDeviceWithOneSignal() async {
    try {
      final memberId = userSession.memberId;
      if (memberId == null || memberId.isEmpty) return;

      // 1️⃣ Login to OneSignal with memberId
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
        apiKey: "12e85646f71c57acb78a",
        cluster: "ap2",
        onConnectionStateChange: (current, previous) {
          debugPrint("🔄 Pusher State: $current");
        },
        onError: (message, code, e) {
          debugPrint("❌ Pusher Error: $message");
        },
        onMemberAdded: (channelName, member) {
          debugPrint(
            "👥 [Presence] Member Joined: ${member.userInfo} on $channelName",
          );
        },
        onMemberRemoved: (channelName, member) {
          debugPrint(
            "👥 [Presence] Member Left: ${member.userInfo} on $channelName",
          );
        },
        onSubscriptionSucceeded: (channelName, data) {
          debugPrint("✅ Subscribed to $channelName");
          if (channelName.startsWith("presence-")) {
            debugPrint("👥 [Presence] Initial Members on $channelName: $data");
          }
        },
        onAuthorizer: (channelName, socketId, options) async {
          debugPrint("🔐 Authorizing: $channelName");
          debugPrint("🔐 Socket: $socketId");

          // Get user data from stored response
          final responseData = _loginResponseData?["response"] ?? {};
          final data = responseData["data"] ?? {};

          // Create user_info object from the response data
          final userInfo = {
            "originatesoft_lang": "en",
            "user_id": memberId,
            "name": data["profile_name"] ?? data["member_name"] ?? "",
            "email": emailController.text.trim(),
            "gender": data["gender"] ?? "",
            "logo": data["logo"] ?? "",
          };

          final tokenJson = {"member_id": memberId, "user_info": userInfo};

          debugPrint("🔐 Token JSON: ${jsonEncode(tokenJson)}");

          final tokenData = base64Encode(utf8.encode(jsonEncode(tokenJson)));

          final response = await AuthUser().callApi(
            method: "POST",
            api: "/user/pusher/auth",
            requireAuth: true,
            data: {
              "channel_name": channelName,
              "socket_id": socketId,
              "tokendata": tokenData,
            },
          );

          debugPrint("📥 Pusher Auth Response: $response");
          return response;
        },
      );

      await _pusher.connect();
      debugPrint("🔄 Waiting for connection...");
      await Future.delayed(const Duration(seconds: 1));

      await _pusher.subscribe(
        channelName: "private-channel_room_$memberId",
        onEvent: (event) {
          debugPrint("📩 REALTIME EVENT: ${event.data}");
          try {
            Map<String, dynamic> data;
            if (event.data is String) {
              data = jsonDecode(event.data);
            } else if (event.data is Map) {
              data = Map<String, dynamic>.from(event.data);
            } else {
              data = {'data': event.data.toString()};
            }
            _handlePusherEvent(data);
          } catch (e) {
            debugPrint("❌ Error parsing event data: $e");
          }
        },
      );

      // Subscribe to presence channel to see online users
      await _pusher.subscribe(channelName: "presence-online");

      debugPrint("✅ Pusher Connected & Subscribed to Realtime and Presence");
    } catch (e) {
      debugPrint("❌ Pusher Init Error: $e");
    }
  }

  void _handlePusherEvent(Map<String, dynamic> data) {
    debugPrint("🔄 Processing event: $data");

    // Skip internal Pusher events
    if (data.containsKey('event') &&
        data['event'].toString().startsWith('pusher:')) {
      return;
    }

    if (data.containsKey('type')) {
      switch (data['type']) {
        case 'new_message':
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  t(
                    'new_message',
                    fallback: 'New message: ${data['message'] ?? ''}',
                  ),
                ),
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

  // ================= LOGIN =================

  void _login() async {
    if (!isButtonEnabled) {
      _showError(
        t(
          'please_enter_valid_credentials',
          fallback: "Please enter valid email and password",
        ),
      );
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

      if (response != null) {
        debugPrint("🔐 FULL LOGIN RESPONSE ↓↓↓");
        debugPrint(const JsonEncoder.withIndent('  ').convert(response));
        _loginResponseData = Map<String, dynamic>.from(response);
      }

      if (response != null && response["status"] == 1) {
        final responseData = response["response"] ?? {};
        final data = responseData["data"] ?? {};

        _userData = data; // Store for later use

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

        debugPrint("✅ LOGIN SESSION SET => ID=$memberId, TYPE=$memberType");

        await prefs.setString("member_id", memberId);
        await prefs.setString("member_type", memberType);
        await prefs.setString("profile_name", data["profile_name"] ?? "");
        await prefs.setString("logo", data["logo"] ?? "");
        await prefs.setString("member_data", jsonEncode(response));
        await prefs.setBool('onboarding_done', true);

        await _registerDeviceWithOneSignal();
        await _initPusher();

        if (mounted) {
          Navigator.pushReplacement(
            context,
            smoothRoute(const BaseNavScreen(initialIndex: 0)),
          );
        }
      } else {
        _showError(
          response?["message"] ??
              t('invalid_credentials', fallback: "Invalid email or password"),
        );
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
      _showError(
        t('error_occurred', fallback: "An error occurred. Please try again."),
      );
      debugPrint("❌ Login error: $e");
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message, style: const TextStyle(color: Colors.white)),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _navigateToForgotPassword() {
    Navigator.push(context, smoothRoute(const ForgotPassword()));
  }

  void _navigateToSignUp() {
    Navigator.push(context, smoothRoute(const Signup()));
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
                const SizedBox(height: 60),
                Text(
                  t('log_in', fallback: "Log In"),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Text(
                    t(
                      'login_description',
                      fallback:
                          "Enter your email and password to securely access and manage your account.",
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.textColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 40),

                MyTextField(
                  controller: emailController,
                  label: t('email_address', fallback: "Email Address"),
                  prefixIcon: Icons.email,
                  keyboardType: TextInputType.emailAddress,
                  isError: emailError != null,
                  errorText: emailError,
                  onChanged: (_) => _validateForm(),
                ),

                const SizedBox(height: 15),

                MyTextField(
                  controller: passwordController,
                  label: t('your_password', fallback: "Your Password"),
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
                    style: TextButton.styleFrom(
                      splashFactory: NoSplash.splashFactory,
                      foregroundColor: AppColors.textColor,
                    ).copyWith(
                      overlayColor: WidgetStateProperty.all(Colors.transparent),
                    ),
                    child: Text(
                      t('forgot_password', fallback: "Forgot Password"),
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                DynamicButton(
                  text: t('login', fallback: "Login"),
                  isLoading: isLoading,
                  isEnabled: !isLoading && isButtonEnabled,
                  onPressed: _login,
                ),

                const SizedBox(height: 15),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      t('no_account', fallback: "Do not have an account? "),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    GestureDetector(
                      onTap: _navigateToSignUp,
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 4,
                        ),
                        child: Text(
                          t('sign_up_now', fallback: "Sign up now"),
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                Divider(thickness: 1, color: Colors.black12),

                const SizedBox(height: 15),

                Text(
                  t('or_continue_with', fallback: "Or continue with"),
                  style: const TextStyle(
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
