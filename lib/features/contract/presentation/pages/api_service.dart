import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String _baseUrl = 'YOUR_API_BASE_URL'; // Replace with your API base URL
  
  static Future<Map<String, dynamic>> addManualHours({
    required String contractId,
    required String userId,
    required String title,
    required String description,
    required String startDate,
    required String endDate,
    required String duration,
    required int totalMinutes,
    List<File>? attachments,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      
      // Create multipart request
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$_baseUrl/api/add-manual-hours'),
      );
      
      // Add headers
      request.headers['Authorization'] = 'Bearer $token';
      
      // Add form fields
      request.fields['contract_id'] = contractId;
      request.fields['user_id'] = userId;
      request.fields['title'] = title;
      request.fields['description'] = description;
      request.fields['start_date'] = startDate;
      request.fields['end_date'] = endDate;
      request.fields['duration'] = duration;
      request.fields['total_minutes'] = totalMinutes.toString();
      request.fields['type'] = 'manual';
      
      // Add attachments if any
      if (attachments != null && attachments.isNotEmpty) {
        for (var file in attachments) {
          request.files.add(
            await http.MultipartFile.fromPath(
              'attachments[]',
              file.path,
            ),
          );
        }
      }
      
      // Send request
      final response = await request.send();
      final responseString = await response.stream.bytesToString();
      final jsonResponse = jsonDecode(responseString);
      
      return {
        'status': response.statusCode == 200 ? 'success' : 'error',
        'message': jsonResponse['message'] ?? 'Operation completed',
        'data': jsonResponse['data'] ?? {},
      };
      
    } catch (e) {
      print("API Error: $e");
      return {
        'status': 'error',
        'message': 'Network error: $e',
      };
    }
  }
  
  // Alternative method using JSON (without file uploads)
  static Future<Map<String, dynamic>> addManualHoursJson({
    required String contractId,
    required String userId,
    required String title,
    required String description,
    required String startDate,
    required String endDate,
    required String duration,
    required int totalMinutes,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      
      final response = await http.post(
        Uri.parse('$_baseUrl/api/add-manual-hours'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'contract_id': contractId,
          'user_id': userId,
          'title': title,
          'description': description,
          'start_date': startDate,
          'end_date': endDate,
          'duration': duration,
          'total_minutes': totalMinutes,
          'type': 'manual',
        }),
      );
      
      final jsonResponse = jsonDecode(response.body);
      
      return {
        'status': response.statusCode == 200 ? 'success' : 'error',
        'message': jsonResponse['message'] ?? 'Operation completed',
        'data': jsonResponse['data'] ?? {},
      };
      
    } catch (e) {
      print("API Error: $e");
      return {
        'status': 'error',
        'message': 'Network error: $e',
      };
    }
  }
}