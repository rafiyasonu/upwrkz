import '../../../Utils/auth_user.dart';
import '../data/models/freelancer_model.dart';

class FreelancerService {
  static Future<List<Freelancer>> fetchFreelancers({
    int page = 1,
    List<String>? skills,
    String? country,
    String? sortBy,
    int minRate = 0,
    int maxRate = 50,
    String? term,
  }) async {

    // 🔹 REQUIRED BASE PARAMS (matches Postman)
    final Map<String, String> query = {
      "originatesoft_lang": "en", // ✅ REQUIRED
      "page": page.toString(),
    };

    // 🔹 Optional range filter (only if user touched it)
    if (minRate != 0 || maxRate != 50) {
      query["min"] = minRate.toString();
      query["max"] = maxRate.toString();
    }
    // 🔹 search by name
    if (term != null && term.trim().isNotEmpty) {
      query["term"] = term.trim();
    }
    // 🔹 Optional sort
    if (sortBy != null && sortBy.isNotEmpty) {
      query["sort_by"] = sortBy;
    }

    // 🔹 Optional country
    if (country != null && country.isNotEmpty) {
      query["country"] = country;
    }

    // 🔹 Optional skills (repeat params)
    if (skills != null && skills.isNotEmpty) {
      for (int i = 0; i < skills.length; i++) {
        query["byskillsname[$i]"] = skills[i];
      }
    }

    final response = await AuthUser().callApi(
      method: "GET",
      api: "/findtalents",
      data: query,
      requireAuth: true,
    );

    final list = response?['response']?['data']?['list'];
    if (list == null || list is! List) return [];

    return list.map((e) => Freelancer.fromJson(e)).toList();
  }

  static Future<bool> toggleFavorite({
    required String memberId,
    required bool isCurrentlyFav,
  }) async {
    try {
      final response = await AuthUser().callApi(
        method: "POST",
        api: "/user/favorite",
        data: {
          "favorite_member_id": memberId,
          "action": isCurrentlyFav ? "remove" : "add",
        },
        requireAuth: true,
      );

      return response?['status'] == 1;
    } catch (e) {
      return false;
    }
  }

}
