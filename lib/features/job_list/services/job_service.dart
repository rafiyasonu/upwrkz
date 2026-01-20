import 'dart:convert';
import 'package:http/http.dart' as http;
import '../data/models/job_model.dart';

class JobService {
  static const String _baseUrl = "https://upwrkz.com/app";

  static Future<List<JobModel>> fetchJobs({
    int page = 1,
    String orderBy = "latest",
  }) async {
    final uri = Uri.parse("$_baseUrl/project/list").replace(
      queryParameters: {
        "page": page.toString(),
        "originatesoft_lang": "en",
        "order_by": orderBy,
      },
    );

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final body = json.decode(response.body);

      final data = body["response"]?["data"];
      if (data == null) return [];

      final List list = data["list"] ?? [];

      return list
          .map<JobModel>((e) => JobModel.fromJson(e))
          .toList();
    } else {
      throw Exception(
        "Failed to load jobs (status: ${response.statusCode})",
      );
    }
  }
}
