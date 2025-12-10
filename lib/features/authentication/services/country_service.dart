import '../../../Utils/auth_user.dart';

class CountryService {
  static Future<List<Map<String, dynamic>>> fetchCountries() async {
    print("🌍 Fetching countries from API...");

    final result = await AuthUser().callApi(
      method: "GET",
      api: "/country",
    );

    print("🔵 RAW API RESPONSE: $result");

    if (result == null) {
      print("❌ ERROR: API returned null");
      return [];
    }

    if (result["status"] != 1) {
      print("❌ API Status != 1");
      return [];
    }

    // Validate response structure
    if (result["response"] == null ||
        result["response"]["data"] == null ||
        result["response"]["data"]["list"] == null) {
      print("❌ ERROR: Unexpected API format. Missing keys.");
      return [];
    }

    final list = result["response"]["data"]["list"];

    print("🟢 Parsed Country List (${list.length} items):");
    for (var c in list) {
      print("➡ ${c["name"]} | Code: ${c["code"]}");
    }

    return List<Map<String, dynamic>>.from(list);
  }
}
