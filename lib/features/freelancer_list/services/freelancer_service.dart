import '../../../Utils/auth_user.dart';
import '../data/models/freelancer_model.dart';

class FreelancerService {
  static Future<List<Freelancer>> fetchFreelancers({
    int page = 1,
    String? skill,
    String sortBy = 'default',
    int minRate = 0,
    int maxRate = 50,
  }) async {
    /// 🔹 RAW QUERY PARAMS
    final Map<String, dynamic> rawParams = {
      "page": page,
      "sort_by": sortBy,
      "min": minRate,
      "max": maxRate,

      if (skill != null && skill.isNotEmpty)
        "byskillsname[]": skill,
    };

    /// 🔥 REMOVE EMPTY / NULL VALUES
    final Map<String, String> cleanQuery = {
      for (final entry in rawParams.entries)
        if (entry.value != null && entry.value.toString().isNotEmpty)
          entry.key: entry.value.toString(),
    };

    /// 🧪 CONSOLE LOGS (BEFORE API CALL)
    print("API PATH => /findtalents");
    print("QUERY PARAMS => $cleanQuery");

    final debugUri = Uri.parse("https://upwrkz.com/app/findtalents")
        .replace(queryParameters: cleanQuery);
    print("FINAL URL => $debugUri");

    /// 🔹 API CALL
    final response = await AuthUser().callApi(
      method: "GET",
      api: "/findtalents",
      data: cleanQuery,
      requireAuth: false,
    );

    /// 🔹 SAFE PARSING
    final list = response?['response']?['data']?['list'];

    if (list == null || list is! List) return [];

    return list.map((e) => Freelancer.fromJson(e)).toList();
  }
}
