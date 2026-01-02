
import '../../../Utils/auth_user.dart';

class JobDetailsService {
  final AuthUser _authUser = AuthUser();

  Future<Map<String, dynamic>?> fetchJobDetails({
    required String projectId,
  }) async {
    try {
      final response = await _authUser.callApi(
        method: "GET",
        api: "/projectdetails/details",
        data: {
          "project_id": projectId,
        },
        requireAuth: true,
      );

      if (response != null && response["status"] == 1) {
        return response["response"]?["data"];
      }

      return null;
    } catch (e) {
      print("❌ JobDetailsService Error: $e");
      return null;
    }
  }
}