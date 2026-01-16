import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'session.dart';

class SessionManager {
  static Future<void> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString("member_data");

    if (raw == null) return;

    final decoded = jsonDecode(raw);
    final data = decoded["response"]?["data"];

    if (data == null) return;

    userSession.setUser(
      isFreelancer: prefs.getBool("isFreelancer") ?? true,
      memberId: data["member_id"]!.toString(),
      name: data["profile_name"],
      email: data["email"],
      countryCode: data["country_code_short"],
      countryName: data["country_name"],
      authToken: prefs.getString("member_token"),
    );

  }


  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    userSession.reset();
  }
}
