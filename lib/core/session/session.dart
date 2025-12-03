class UserSession {
  static final UserSession _instance = UserSession._internal();

  factory UserSession() => _instance;

  UserSession._internal();

  bool isFreelancer = true;  // default user type
}

final userSession = UserSession();
