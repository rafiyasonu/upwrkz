import 'package:flutter/foundation.dart';

class UserSession {
  static final UserSession _instance = UserSession._internal();
  factory UserSession() => _instance;
  UserSession._internal();

  /// User type
  ValueNotifier<bool> isFreelancer = ValueNotifier(true);

  /// User info
  String? memberId;
  String? name;
  String? username;
  String? email;
  // String? countryCode;
  String? authToken;
  String? countryCode; // IN
  String? countryName; // India ✅ ADD
  bool get isEmployer => !isFreelancer.value;
  String? userType;

  /// Save user after signup / login
  void setUser({
    required bool isFreelancer,
    required String memberId,
    String? name,
    String? username,
    String? email,
    String? countryCode,
    String? countryName, // ✅ ADD
    String? authToken,
    String? userType,
  }) {
    this.isFreelancer.value = isFreelancer;
    this.memberId = memberId;
    this.name = name;
    this.username = username;
    this.email = email;
    this.countryCode = countryCode;
    this.countryName = countryName; // ✅ ADD
    this.authToken = authToken;
    this.userType = userType;
  }


  /// Clear on logout
  void reset() {
    isFreelancer.value = true;
    memberId = null;
    name = null;
    username = null;
    email = null;
    countryCode = null;
    countryName = null; // ✅ ADD
    authToken = null;
  }

}

final userSession = UserSession();