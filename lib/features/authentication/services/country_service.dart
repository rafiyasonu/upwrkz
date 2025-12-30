import '../../../Utils/auth_user.dart';

class CountryService {
  static Future<List<Map<String, dynamic>>> fetchCountries() async {
    print("🌍 Fetching countries from API...");

    final result = await AuthUser().callApi(
      method: "GET",
      api: "/country",
    );

    print("🔵 RAW API RESPONSE: $result");

    if (result == null || result["status"] != 1) {
      print("❌ ERROR: Invalid API response");
      return [];
    }

    final list = result["response"]?["data"]?["list"];

    if (list == null || list is! List) {
      print("❌ ERROR: Country list missing");
      return [];
    }

    final countries = list.map<Map<String, dynamic>>((item) {
      return {
        "name": item["country_name"],               // ✅ used by UI
        "code": item["country_code_short"],         // ✅ used for flags
        "fullCode": item["country_code"],           // optional
      };
    }).toList();

    print("🟢 Parsed Country List (${countries.length} items):");
    for (var c in countries) {
      print("➡ ${c["name"]} | Code: ${c["code"]}");
    }

    return countries;
  }
}
