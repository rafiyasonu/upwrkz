import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class ChatAttachmentService {
  static const String baseUrl =
      "https://upwrkz.com/app/upload_attachment?originatesoft_lang=en";

  Future<Map<String, dynamic>?> uploadAttachment(File file) async {
    final request = http.MultipartRequest(
      "POST",
      Uri.parse(baseUrl),
    );

    request.fields["from"] = "message";

    request.files.add(
      await http.MultipartFile.fromPath(
        "fileinput",
        file.path,
      ),
    );

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      if (json["status"] == 1) {
        return json["response"]["data"];
      }
    }
    return null;
  }
}
