import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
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
      debugPrint('❌ Error getting member data: $e');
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
      "originatesoft_lang": "en",
      ...extraQuery.map((k, v) => MapEntry(k, v.toString())),
    };

    if (requireAuth) {
      // Always initialize session first
      await userSession.init();

      // Get session data
      final sessionMemberId = userSession.memberId;
      final sessionToken = userSession.authToken;

      debugPrint('🔍 AuthUser - Session Member ID: $sessionMemberId');
      debugPrint(
        '🔍 AuthUser - Has Token: ${sessionToken != null && sessionToken.isNotEmpty}',
      );

      // Use session data if available
      if (sessionMemberId != null && sessionMemberId.isNotEmpty) {
        queryParams["member_id"] = sessionMemberId;
        queryParams["profile_id"] = sessionMemberId; // 🔥 SAME AS MEMBER ID
      }

      if (sessionToken != null && sessionToken.isNotEmpty) {
        headers["Authorization"] = "Bearer $sessionToken";
      }

      // Fallback: Try to load from stored member data if session is empty
      if ((sessionMemberId == null || sessionMemberId.isEmpty) ||
          (sessionToken == null || sessionToken.isEmpty)) {
        debugPrint('⚠️ Session empty, trying fallback from stored data');
        final storedData = await getMemberData();
        final stored = storedData?["response"]?["data"];

        if (stored != null) {
          final memberId = stored["member_id"];
          final memberToken = stored["member_token"];

          if (memberId != null && memberId.toString().isNotEmpty) {
            queryParams["member_id"] = memberId.toString();
            queryParams["profile_id"] = memberId.toString(); // 🔥 SAME

            // Also update session for future calls
            await userSession.setUser(
              isFreelancer: userSession.isFreelancer.value,
              memberId: memberId.toString(),
              authToken: memberToken,
              name: stored["member_name"],
              username: stored["username"],
              email: stored["email"],
              countryCode: stored["country"],
              countryName: stored["country_name"],
              userType: stored["user_type"],
            );

            debugPrint(
              '✅ Session restored from stored data - Member ID: $memberId',
            );
          }

          if (memberToken != null && memberToken.toString().isNotEmpty) {
            headers["Authorization"] = "Bearer $memberToken";
          }
        }
      }

      // Final check for member_id
      if (!queryParams.containsKey("member_id") ||
          queryParams["member_id"]!.isEmpty) {
        debugPrint('❌ member_id missing — session not initialized');

        // Don't throw exception, return error response
        return {
          "status": 0,
          "message": "Session not initialized. Please login again.",
          "needs_login": true,
        };
      }
    }

    // Build URL
    Uri url;
    if (method == "GET") {
      url = Uri.parse(baseURL + api).replace(
        queryParameters: {
          ...queryParams,
          ...data.map((k, v) => MapEntry(k, v.toString())),
        },
      );
    } else {
      url = Uri.parse(baseURL + api).replace(queryParameters: queryParams);
    }

    debugPrint('🌐 API Request: $method ${url.toString()}');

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
            body: data.map((k, v) => MapEntry(k, v?.toString() ?? "")),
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

      debugPrint('📥 API Response Status: ${response.statusCode}');
      print("🟡 Status Code: ${response.statusCode}");
      print("🟢 Response Body: ${response.body}");
      // Handle 401 Unauthorized - session expired
      if (response.statusCode == 401) {
        debugPrint('❌ Session expired - clearing session');
        await userSession.reset();

        // Clear stored member data as well
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('member_data');

        return {
          "status": 0,
          "message": "Session expired. Please login again.",
          "needs_login": true,
        };
      }

      final responseBody = jsonDecode(response.body);
      return responseBody;
    } catch (e, stack) {
      print("❌ ERROR: $e");
      print("📍 STACK: $stack");
      return {
        "status": 0,
        "message": "Unexpected error occurred: ${e.toString()}",
      };
    }
  }

  /// --------------------------
  /// MULTIPART FORM-DATA HANDLER
  /// --------------------------
  Future<http.Response> _sendMultipartRequest(
    Uri url,
    Map<String, String> headers,
    Map<String, dynamic> data,
  ) async {
    var request = http.MultipartRequest("POST", url);

    request.headers.addAll(headers);

    for (var entry in data.entries) {
      final key = entry.key;
      final value = entry.value;

      if (value is File) {
        if (await value.exists()) {
          request.files.add(await http.MultipartFile.fromPath(key, value.path));
        } else {
          debugPrint('⚠️ File does not exist: ${value.path}');
        }
      } else if (value is List) {
        // Handle list fields (like skills array)
        for (int i = 0; i < value.length; i++) {
          request.fields['$key[$i]'] = value[i].toString();
        }
      } else {
        request.fields[key] = value.toString();
      }
    }

    try {
      final streamedResponse = await request.send();
      return await http.Response.fromStream(streamedResponse);
    } catch (e) {
      debugPrint('❌ Multipart request error: $e');
      rethrow;
    }
  }

  /// Helper method to check if user is authenticated
  Future<bool> isAuthenticated() async {
    await userSession.init();

    if (userSession.memberId != null && userSession.memberId!.isNotEmpty) {
      return true;
    }

    // Check stored data
    final storedData = await getMemberData();
    final stored = storedData?["response"]?["data"];

    return stored != null && stored["member_id"] != null;
  }

  /// Helper method to refresh session from stored data
  Future<bool> refreshSession() async {
    try {
      final storedData = await getMemberData();
      final stored = storedData?["response"]?["data"];

      if (stored != null) {
        final memberId = stored["member_id"];
        final memberToken = stored["member_token"];

        if (memberId != null) {
          await userSession.setUser(
            isFreelancer: stored["is_freelancer"] == 1,
            memberId: memberId.toString(),
            authToken: memberToken,
            name: stored["member_name"],
            username: stored["username"],
            email: stored["email"],
            countryCode: stored["country"],
            countryName: stored["country_name"],
            userType: stored["user_type"],
          );

          debugPrint('✅ Session refreshed - Member ID: $memberId');
          return true;
        }
      }

      return false;
    } catch (e) {
      debugPrint('❌ Error refreshing session: $e');
      return false;
    }
  }
}
