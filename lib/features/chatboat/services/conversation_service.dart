import 'package:upwrkz/Utils/auth_user.dart';
import '../data/models/conversation_page_model.dart';

class ConversationService {
  // ================= FETCH CONVERSATIONS =================
  static Future<ConversationPage> fetchConversations(
      String myUserId, {
        required int page,
      }) async {
    final res = await AuthUser().callApi(
      method: "GET",
      api: "/user/conversation_group",
      extraQuery: {
        "page": page.toString(),
      },
    );

    if (res == null || res["status"] != 1) {
      throw Exception(res?["message"] ?? "Failed to load conversations");
    }

    final responseData = res["response"];

    return ConversationPage.fromJson(responseData, myUserId);
  }

}
