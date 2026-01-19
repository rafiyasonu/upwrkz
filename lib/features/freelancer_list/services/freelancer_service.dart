import '../../../Utils/auth_user.dart';
import '../data/models/freelancer_model.dart';

class FreelancerService {
  static Future<List<Freelancer>> fetchFreelancers({
    int page = 1,
    String? skill,
    String? country, // IND
    String sortBy = 'default',
    int minRate = 0,
    int maxRate = 50,
  }) async {

    final Map<String, dynamic> rawParams = {
      "page": page,
      "sort_by": sortBy,
      "min": minRate,
      "max": maxRate,

      if (skill != null && skill.isNotEmpty)
        "byskillsname[]": skill,

      if (country != null && country.isNotEmpty)
        "country": country, // ✅ FIXED
    };

    final Map<String, String> cleanQuery = {
      for (final entry in rawParams.entries)
        entry.key: entry.value.toString(),
    };

    final response = await AuthUser().callApi(
      method: "GET",
      api: "/findtalents",
      data: cleanQuery,
      requireAuth: false,
    );

    final list = response?['response']?['data']?['list'];
    if (list == null || list is! List) return [];

    return list.map((e) => Freelancer.fromJson(e)).toList();
  }
}