class ChatApiResponse {
  final int status;
  final ChatData data;

  ChatApiResponse({
    required this.status,
    required this.data,
  });

  factory ChatApiResponse.fromJson(Map<String, dynamic> json) {
    return ChatApiResponse(
      status: json['status'],
      data: ChatData.fromJson(json['response']['data']),
    );
  }
}

/// =====================
/// ROOT DATA
/// =====================
class ChatData {
  final ContractDetails contractDetails;
  final int isOwner;
  final int pendingContract;
  final LoginMember loginMember;
  final ActiveChat activeChat;

  ChatData({
    required this.contractDetails,
    required this.isOwner,
    required this.pendingContract,
    required this.loginMember,
    required this.activeChat,
  });

  factory ChatData.fromJson(Map<String, dynamic> json) {
    return ChatData(
      contractDetails: ContractDetails.fromJson(json['contractDetails']),
      isOwner: json['is_owner'],
      pendingContract: json['pending_contract'],
      loginMember: LoginMember.fromJson(json['login_member']),
      activeChat: ActiveChat.fromJson(json['active_chat']),
    );
  }
}

/// =====================
/// CONTRACT DETAILS
/// =====================
class ContractDetails {
  final String projectId;
  final String projectTitle;
  final String contractId;
  final String contractTitle;
  final String contractAmount;
  final String isHourly;
  final String contractStatus;

  ContractDetails({
    required this.projectId,
    required this.projectTitle,
    required this.contractId,
    required this.contractTitle,
    required this.contractAmount,
    required this.isHourly,
    required this.contractStatus,
  });

  factory ContractDetails.fromJson(Map<String, dynamic> json) {
    return ContractDetails(
      projectId: json['project_id'],
      projectTitle: json['project_title'],
      contractId: json['contract_id'],
      contractTitle: json['contract_title'],
      contractAmount: json['contract_amount'],
      isHourly: json['is_hourly'],
      contractStatus: json['contract_status'],
    );
  }
}

/// =====================
/// LOGIN MEMBER
/// =====================
class LoginMember {
  final String name;
  final String avatar;
  final String memberId;
  final bool onlineStatus;

  LoginMember({
    required this.name,
    required this.avatar,
    required this.memberId,
    required this.onlineStatus,
  });

  factory LoginMember.fromJson(Map<String, dynamic> json) {
    return LoginMember(
      name: json['name'],
      avatar: json['avatar'],
      memberId: json['member_id'],
      onlineStatus: json['online_status'],
    );
  }
}

/// =====================
/// ACTIVE CHAT (MESSAGE + ATTACHMENT)
/// =====================
class ActiveChat {
  final String conversationsId;
  final String name;
  final String avatar;
  final String memberId;
  final bool onlineStatus;
  final String message;
  final String? attachment;
  final String sendingDate;
  final String senderId;
  final String messageId;
  final String timeAgo;

  ActiveChat({
    required this.conversationsId,
    required this.name,
    required this.avatar,
    required this.memberId,
    required this.onlineStatus,
    required this.message,
    this.attachment,
    required this.sendingDate,
    required this.senderId,
    required this.messageId,
    required this.timeAgo,
  });

  factory ActiveChat.fromJson(Map<String, dynamic> json) {
    return ActiveChat(
      conversationsId: json['conversations_id'].toString(),
      name: json['name'],
      avatar: json['avatar'],
      memberId: json['member_id'],
      onlineStatus: json['online_status'],
      message: json['message'] ?? '',
      attachment: json['attachment'],
      sendingDate: json['sending_date'],
      senderId: json['sender_id'],
      messageId: json['message_id'],
      timeAgo: json['time_ago'],
    );
  }
}
