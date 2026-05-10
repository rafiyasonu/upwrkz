import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserSession {
  static final UserSession _instance = UserSession._internal();
  factory UserSession() => UserSession._internal();
  UserSession._internal();

  /// User type
  ValueNotifier<bool> isFreelancer = ValueNotifier(true);

  /// User info
  String? _memberId;
  String? _name;
  String? _username;
  String? _email;
  String? _authToken;
  String? _countryCode;
  String? _countryName;
  String? _userType;

  // Getters
  String? get memberId => _memberId;
  String? get name => _name;
  String? get username => _username;
  String? get email => _email;
  String? get authToken => _authToken;
  String? get countryCode => _countryCode;
  String? get countryName => _countryName;
  String? get userType => _userType;
  bool get isEmployer => !isFreelancer.value;

  /// Initialize session from SharedPreferences
  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      _memberId = prefs.getString('member_id');
      _name = prefs.getString('name');
      _username = prefs.getString('username');
      _email = prefs.getString('email');
      _authToken = prefs.getString('auth_token');
      _countryCode = prefs.getString('country_code');
      _countryName = prefs.getString('country_name');
      _userType = prefs.getString('user_type');

      final isFreelancerValue = prefs.getBool('is_freelancer') ?? true;
      isFreelancer.value = isFreelancerValue;

      debugPrint(
        '📱 Session initialized - Member ID: $_memberId, Logged In: ${_memberId != null}',
      );
    } catch (e) {
      debugPrint('❌ Error initializing session: $e');
    }
  }

  /// Save user after signup / login
  Future<void> setUser({
    required bool isFreelancer,
    required String memberId,
    String? name,
    String? username,
    String? email,
    String? countryCode,
    String? countryName,
    String? authToken,
    String? userType,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Save to SharedPreferences
      await prefs.setBool('is_freelancer', isFreelancer);
      await prefs.setString('member_id', memberId);
      if (name != null) await prefs.setString('name', name);
      if (username != null) await prefs.setString('username', username);
      if (email != null) await prefs.setString('email', email);
      if (countryCode != null) {
        await prefs.setString('country_code', countryCode);
      }
      if (countryName != null) {
        await prefs.setString('country_name', countryName);
      }
      if (authToken != null) await prefs.setString('auth_token', authToken);
      if (userType != null) await prefs.setString('user_type', userType);

      // Update in-memory values
      this.isFreelancer.value = isFreelancer;
      _memberId = memberId;
      _name = name;
      _username = username;
      _email = email;
      _countryCode = countryCode;
      _countryName = countryName;
      _authToken = authToken;
      _userType = userType;

      debugPrint('📱 Session saved - Member ID: $memberId');
    } catch (e) {
      debugPrint('❌ Error saving session: $e');
    }
  }

  /// Clear on logout
  Future<void> reset() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      // Reset in-memory values
      isFreelancer.value = true;
      _memberId = null;
      _name = null;
      _username = null;
      _email = null;
      _countryCode = null;
      _countryName = null;
      _authToken = null;
      _userType = null;

      debugPrint('📱 Session cleared');
    } catch (e) {
      debugPrint('❌ Error clearing session: $e');
    }
  }

  /// Check if user is logged in
  Future<bool> isLoggedIn() async {
    if (_memberId != null && _memberId!.isNotEmpty) {
      return true;
    }

    // Try to load from SharedPreferences
    await init();
    return _memberId != null && _memberId!.isNotEmpty;
  }

  /// Update specific fields
  Future<void> updateUserInfo({
    String? name,
    String? username,
    String? email,
    String? countryCode,
    String? countryName,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      if (name != null) {
        _name = name;
        await prefs.setString('name', name);
      }
      if (username != null) {
        _username = username;
        await prefs.setString('username', username);
      }
      if (email != null) {
        _email = email;
        await prefs.setString('email', email);
      }
      if (countryCode != null) {
        _countryCode = countryCode;
        await prefs.setString('country_code', countryCode);
      }
      if (countryName != null) {
        _countryName = countryName;
        await prefs.setString('country_name', countryName);
      }

      debugPrint('📱 User info updated');
    } catch (e) {
      debugPrint('❌ Error updating user info: $e');
    }
  }
}

final userSession = UserSession();
