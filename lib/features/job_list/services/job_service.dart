import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models/job_model.dart';

class JobService {
  static const String _baseUrl = "https://upwrkz.com/app";

  static Future<List<JobModel>> fetchJobs({
    int page = 1,
    Map<String, dynamic>? filters,
  }) async {

    // ---------- GET MEMBER ID ----------
    final prefs = await SharedPreferences.getInstance();
    final memberId = prefs.getString("member_id");

    if (memberId == null || memberId.isEmpty) {
      debugPrint("❌ No member_id found");
      return [];
    }

    // ---------- BASE PARAMS ----------
    final Map<String, String> queryParams = {
      "page": page.toString(),
      "originatesoft_lang": "en",
      "order_by": "latest",
    };

    // ---------- APPLY FILTERS ----------
    if (filters != null && filters.isNotEmpty) {
      filters.forEach((key, value) {
        if (value != null && value != "" && value != 0) {
          queryParams[key] = value.toString();
        }
      });
    }

    // ---------- FINAL URL ----------
    final uri = Uri.parse("$_baseUrl/project/list/$memberId")
        .replace(queryParameters: queryParams);

    debugPrint("✅ FINAL JOB URL:");
    debugPrint(uri.toString());

    // ---------- API CALL ----------
    final response = await http.get(uri);

    debugPrint("📦 RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      final body = json.decode(response.body);
      final data = body["response"]?["data"];
      if (data == null) return [];

      debugPrint("🔥 TOTAL JOBS: ${data["total"]}");

      final List list = data["list"] ?? [];

      return list
          .map<JobModel>((e) {
        debugPrint("❤️ is_fav: ${e["is_fav"]}");
        return JobModel.fromJson(e);
      })
          .toList();
    } else {
      throw Exception(
        "Failed to load jobs (status: ${response.statusCode})",
      );
    }
  }

  static Future<bool> toggleFavorite({
    required String projectId,
    required bool isFav,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final memberId = prefs.getString("member_id");

    if (memberId == null) return false;

    final uri = Uri.parse("$_baseUrl/projectdetails/favorite")
        .replace(queryParameters: {
      "originatesoft_lang": "en",
      "member_id": memberId,
    });

    final request = http.MultipartRequest("POST", uri)
      ..fields['project_id'] = projectId
      ..fields['action'] = isFav ? "remove" : "add"; // 🔥 toggle

    try {
      final response = await request.send();
      final resBody = await response.stream.bytesToString();

      final data = json.decode(resBody);

      if (response.statusCode == 200 && data["status"] == 1) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      debugPrint("❌ Favorite API Error: $e");
      return false;
    }
  }


}

