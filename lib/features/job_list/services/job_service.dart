import 'package:flutter/material.dart';
import '../../../Utils/auth_user.dart';
import '../data/models/job_model.dart';

class JobService {
  static final AuthUser _authUser = AuthUser();

  static Future<List<JobModel>> fetchJobs({
    int page = 1,
    Map<String, dynamic>? filters,
  }) async {
    try {
      final Map<String, dynamic> dataParams = {
        "page": page.toString(),
        "order_by": "latest",
      };

      if (filters != null && filters.isNotEmpty) {
        filters.forEach((key, value) {
          if (value != null && value != "" && value != 0) {
            dataParams[key] = value.toString();
          }
        });
      }

      final response = await _authUser.callApi(
        method: "GET",
        api: "/project/list/",
        data: dataParams,
        requireAuth: true,
      );

      if (response == null) return [];

      if (response is Map<String, dynamic>) {
        final status = response["status"]?.toString();
        if (status != "1") {
          debugPrint("⚠️ Job API returned status: $status");
          return [];
        }

        final data = response["response"]?["data"];
        if (data == null) return [];

        debugPrint("🔥 TOTAL JOBS: ${data["total"]}");

        final List list = data["list"] ?? [];

        return list.map<JobModel>((e) {
          debugPrint("❤️ is_fav: ${e["is_fav"]}");
          return JobModel.fromJson(e);
        }).toList();
      }
      return [];
    } catch (e) {
      debugPrint("❌ JobService.fetchJobs Error: $e");
      return [];
    }
  }

  static Future<bool> toggleFavorite({
    required String projectId,
    required bool isFav,
  }) async {
    try {
      final response = await _authUser.callApi(
        method: "POST",
        api: "/projectdetails/favorite",
        data: {
          "project_id": projectId,
          "action": isFav ? "remove" : "add",
        },
        requireAuth: true,
      );

      if (response != null && response["status"]?.toString() == "1") {
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("❌ Favorite API Error: $e");
      return false;
    }
  }
}


