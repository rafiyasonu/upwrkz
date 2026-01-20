import '../../../Utils/auth_user.dart';
import '../data/models/job_filter_model.dart';

class JobFilterService {
  static final AuthUser _auth = AuthUser();

  static Future<JobFilterResponse?> fetchFilters() async {
    final response = await _auth.callApi(
      method: "GET",
      api: "/project/filter",
      requireAuth: true,
    );

    // 🔍 DEBUG (keep while testing)
    print("FILTER RESPONSE => $response");

    // ✅ FULL SAFETY CHECK
    if (response == null) return null;

    if (response["status"] != 1) return null;

    final responseObj = response["response"];
    if (responseObj == null) return null;

    final data = responseObj["data"];
    if (data == null) return null;

    return JobFilterResponse.fromJson(data);
  }
}
