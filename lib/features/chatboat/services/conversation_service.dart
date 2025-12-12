import 'dart:convert';
import 'package:http/http.dart' as http;

import '../data/models/conversation_model.dart';

class ConversationService {
  static const String baseUrl =
      "https://flance.scriptlisting.com/app/user/conversation_group";

  static Future<List<Conversation>> fetchConversations(String myUserId) async {
    final url =
        "$baseUrl?originatesoft_lang=en&user_id=$myUserId";

    final response = await http.get(Uri.parse(url));

    if (response.statusCode != 200) {
      throw Exception("Failed to load conversations");
    }

    final jsonData = jsonDecode(response.body);

    final List list = jsonData["response"]["all_conversation"];

    return list.map((item) => Conversation.fromJson(item, myUserId)).toList();
  }
}
