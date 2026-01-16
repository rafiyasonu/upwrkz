import '../../../Utils/auth_user.dart';

class SignupService {
  final AuthUser _authUser = AuthUser();

  Future<Map<String, dynamic>?> signup({
    required String name,
    required String email,
    required String password,
    String? username,
    required String countryCode,
    required bool isFreelancer,
  }) async {
    // 🔍 Debug prints
    print("Signup Payload:");
    print("Name: $name");
    print("Email: $email");
    print("Password: $password");
    print("Country: $countryCode");
    print("User Type: ${isFreelancer ? "F" : "E"}");

    final response = await _authUser.callApi(
      method: "POST",
      api: "/signup",
      requireAuth: false, // ✅ signup does NOT need token
      data: {
        "name": name,
        "email": email,
        "password": password,
        if (username != null) "username": username,
        "country": countryCode,
        "user_type": isFreelancer ? "F" : "E",
      },
    );

    return response; // ✅ RETURN FULL RESPONSE
  }
}
