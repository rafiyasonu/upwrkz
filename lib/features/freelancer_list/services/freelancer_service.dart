import '../../../Utils/auth_user.dart';
import '../data/models/freelancer_model.dart';

class FreelancerService {
  static Future<List<Freelancer>> fetchFreelancers({
    int page = 1,
    List<String>? skills, // ✅ multiple skills
    String? country,
    String sortBy = 'default',
    int minRate = 0,
    int maxRate = 50,
  }) async {

    // 🔹 Base query params
    final Map<String, String> query = {
      "page": page.toString(),
      "sort_by": sortBy,
      "min": minRate.toString(),
      "max": maxRate.toString(),
    };

    // 🔹 Country
    if (country != null && country.isNotEmpty) {
      query["country"] = country;
    }

    // 🔥 Multiple skills → repeated query params
    if (skills != null && skills.isNotEmpty) {
      for (int i = 0; i < skills.length; i++) {
        query["byskillsname[$i]"] = skills[i];
      }
    }

    final response = await AuthUser().callApi(
      method: "GET",
      api: "/findtalents",
      data: query,
      requireAuth: false,
    );

    final list = response?['response']?['data']?['list'];
    if (list == null || list is! List) return [];

    return list.map((e) => Freelancer.fromJson(e)).toList();
  }
}
