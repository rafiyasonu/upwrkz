import '../../../Utils/auth_user.dart';

class CountryService {
  static Future<List<Map<String, dynamic>>> fetchCountries() async {
    final result = await AuthUser().callApi(
      method: "GET",
      api: "/country",
      requireAuth: false, // ✅ PUBLIC API
    );

    if (result == null || result["status"] != 1) {
      return [];
    }

    final list = result["response"]?["data"]?["list"];
    if (list is! List) return [];

    return list
        .map<Map<String, dynamic>>(
          (item) => {
            "country_name": item["country_name"],
            "country_code": item["country_code"], // IND
            "country_code_short": item["country_code_short"], // IN
          },
        )
        .toList();
  }
}
