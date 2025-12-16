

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

    if (response != null && response["status"] == 1) {
      return JobFilterResponse.fromJson(
        response["response"]["data"],
      );
    }
    return null;
  }
}
