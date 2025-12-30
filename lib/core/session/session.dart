import 'package:flutter/foundation.dart';

class UserSession {
  static final UserSession _instance = UserSession._internal();

  factory UserSession() => _instance;

  UserSession._internal();

  /// true = Freelancer, false = Employer
  ValueNotifier<bool> isFreelancer = ValueNotifier(true);

  /// Optional helper
  bool get isEmployer => !isFreelancer.value;

  /// Call on logout
  void reset() {
    isFreelancer.value = true;
  }
}

final userSession = UserSession();
