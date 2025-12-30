import 'dart:convert';
import 'package:http/http.dart' as http;

import '../data/models/freelancer_model.dart';

class FreelancerService {
  static const String baseUrl =
      "https://upwrkz.com/app/findtalents";

  static Future<List<Freelancer>> fetchFreelancers({
    int page = 1,
    String skill = 'php',
  }) async {
    final uri = Uri.parse(
      "$baseUrl?originatesoft_lang=en&byskillsname[]=$skill&country=&term&page=$page&min=0&max=50&sort_by=default",
    );

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      final list = json['response']['data']['list'] as List;

      return list.map((e) => Freelancer.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load freelancers");
    }
  }
}