import 'dart:convert';
import 'package:http/http.dart' as http;
import '../data/models/conversation_model.dart';

class ConversationService {
  static const String baseUrl =
      "https://upwrkz.com/app/user/conversation_group";

  static Future<List<Conversation>> fetchConversations(String myUserId) async {
    final uri = Uri.parse(baseUrl).replace(
      queryParameters: {
        "originatesoft_lang": "en",
        "member_id": myUserId,
        "chatroom_id": "",
        "name": "",
      },
    );

    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception("Failed to load conversations");
    }

    final jsonData = jsonDecode(response.body);

    final List list =
        jsonData["response"]["all_conversation"] ?? [];

    return list
        .map((item) => Conversation.fromJson(item, myUserId))
        .toList();
  }
}
