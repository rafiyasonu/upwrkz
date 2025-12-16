import 'dart:convert';
import 'package:http/http.dart' as http;
import '../data/models/job_model.dart';

class JobService {
  static Future<List<JobModel>> fetchJobs({int page = 1}) async {
    final url =
        "https://upwrkz.com/app/project/list?page=$page&originatesoft_lang=en&order_by=latest";

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final body = json.decode(response.body);

      final List list =
      body['response']['data']['list']; // ✅ correct path

      return list.map((e) => JobModel.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load jobs");
    }
  }
}
