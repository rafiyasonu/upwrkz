import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/api_config.dart';
import '../core/session/session.dart';

class AuthUser {
  final String baseURL = ApiConfig.baseUrl;

  Future<Map<String, dynamic>?> getMemberData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final memberData = prefs.getString("member_data");

      return memberData != null ? jsonDecode(memberData) : null;
    } catch (e) {
      print("❌ Error reading member data: $e");
      return null;
    }
  }

  Future<dynamic> callApi({
    required String method,
    required String api,
    Map<String, dynamic> data = const {},
    Map<String, dynamic> extraQuery = const {},
    bool requireAuth = true,
  }) async {
    Map<String, String> headers = {};
    Map<String, String> queryParams = {
      "orginatesoft_lang": "en",
      ...extraQuery.map((k, v) => MapEntry(k, v.toString())),
    };

    if (requireAuth) {
      print("🧾 ===== USER SESSION DEBUG =====");
      print("🆔 memberId     : ${userSession.memberId}");
      print("🔐 authToken   : ${userSession.authToken}");
      print("📧 email       : ${userSession.email}");
      print("👤 username    : ${userSession.username}");
      print("🧾 Raw Session : $userSession");
      print("🧾 =============================");
      final sessionMemberId = userSession.memberId;
      final sessionToken = userSession.authToken;

      if (sessionMemberId != null && sessionMemberId.isNotEmpty) {
        queryParams["member_id"] = sessionMemberId;
        queryParams["profile_id"] = sessionMemberId; // 🔥 SAME AS MEMBER ID
      }

      if (sessionToken != null && sessionToken.isNotEmpty) {
        headers["Authorization"] = "Bearer $sessionToken";
      }

      // Fallback (app restart)
      if (!queryParams.containsKey("member_id")) {
        final storedData = await getMemberData();
        final stored = storedData?["response"]?["data"];

        if (stored != null) {
          final memberId = stored["member_id"];
          final memberToken = stored["member_token"];

          if (memberId != null) {
            queryParams["member_id"] = memberId.toString();
            queryParams["profile_id"] = memberId.toString(); // 🔥 SAME
          }

          if (memberToken != null) {
            headers["Authorization"] = "Bearer $memberToken";
          }
        }
      }

      if (!queryParams.containsKey("member_id")) {
        throw Exception("❌ member_id missing — session not initialized");
      }
    }

    Uri url;

    if (method == "GET") {
      url = Uri.parse(baseURL + api)
          .replace(queryParameters: {...queryParams, ...data});
    } else {
      url = Uri.parse(baseURL + api).replace(queryParameters: queryParams);
    }

    print("🌍 FINAL URL = $url");
    print("📦 BODY = $data");
    print("📌 HEADERS = $headers");

    try {
      http.Response response;

      switch (method) {
        case "GET":
          response = await http.get(url, headers: headers);
          break;

        case "POST":
          response = await http.post(
            url,
            headers: {
              ...headers,
              "Content-Type": "application/x-www-form-urlencoded",
              "Accept": "application/json",
            },
            body: data,
          );
          break;

        case "CUSTOM_POST":
          response = await _sendMultipartRequest(url, headers, data);
          break;

        case "DELETE":
          response = await http.delete(url, headers: headers);
          break;

        default:
          throw Exception("❌ Unsupported HTTP method");
      }

      print("📥 Raw Response = ${response.body}");
      return jsonDecode(response.body);

    } catch (e) {
      print("❌ API ERROR: $e");
      return {"status": 0, "message": "Unexpected error occurred"};
    }
  }

  /// --------------------------
  /// MULTIPART FORM-DATA HANDLER
  /// --------------------------
  Future<http.Response> _sendMultipartRequest(
      Uri url, Map<String, String> headers, Map<String, dynamic> data) async {

    var request = http.MultipartRequest("POST", url);

    request.headers.addAll(headers);

    // Loop through all fields
    data.forEach((key, value) async {
      if (value is File) {
        // File upload
        request.files.add(await http.MultipartFile.fromPath(key, value.path));
      } else {
        // Normal field
        request.fields[key] = value.toString();
      }
    });

    print("📤 Sending Multipart FormData...");

    final streamedResponse = await request.send();
    return await http.Response.fromStream(streamedResponse);
  }
}
