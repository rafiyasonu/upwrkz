import 'conversation_model.dart';

class ConversationPage {
  final int totalConversation;
  final int totalPage;
  final List<Conversation> conversations;

  ConversationPage({
    required this.totalConversation,
    required this.totalPage,
    required this.conversations,
  });

  factory ConversationPage.fromJson(
      Map<String, dynamic> json,
      String myUserId,
      ) {
    final List list = json['all_conversation'] ?? [];

    return ConversationPage(
      totalConversation: json['total_conversation'] ?? 0,
      totalPage: json['total_page'] ?? 1,
      conversations: list
          .map((e) => Conversation.fromJson(e, myUserId))
          .toList(),
    );
  }
}
