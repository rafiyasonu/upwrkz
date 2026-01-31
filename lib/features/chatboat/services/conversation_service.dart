import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../data/models/conversation_model.dart';
import '../data/models/conversation_page_model.dart';

class ConversationService {
  static const String conversationUrl =
      "https://upwrkz.com/app/user/conversation_group";

  // ================= FETCH CONVERSATIONS =================
  static Future<ConversationPage> fetchConversations(
      String myUserId, {
        required int page,
      }) async {
    final uri = Uri.parse(conversationUrl).replace(
      queryParameters: {
        "originatesoft_lang": "en",
        "member_id": myUserId,
        "page": page.toString(),
      },
    );

    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception("Failed to load conversations");
    }

    final jsonData = jsonDecode(response.body);
    final responseData = jsonData["response"];

    return ConversationPage.fromJson(responseData, myUserId);
  }

}
