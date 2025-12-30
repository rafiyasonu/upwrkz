import '../../../Utils/auth_user.dart';
import '../data/models/freelancer_filter_model.dart';

class FreelancerFilterServices {
  static final AuthUser _auth = AuthUser();

  static Future<FreelancerFilterResponse?> fetchFilters() async {
    final response = await _auth.callApi(
      method: "GET",
      api: "/findtalents/filter",
      requireAuth: true,
    );

    if (response != null && response["status"] == 1) {
      return FreelancerFilterResponse.fromJson(
        response["response"]["data"],
      );
    }
    return null;
  }
}