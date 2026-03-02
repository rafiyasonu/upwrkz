import 'package:flutter/foundation.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';

class PresenceService extends ChangeNotifier {
  static final PresenceService _instance = PresenceService._internal();
  factory PresenceService() => _instance;
  PresenceService._internal();

  final Set<String> _onlineMembers = {};

  Set<String> get onlineMembers => _onlineMembers;

  bool isUserOnline(String memberId) {
    return _onlineMembers.contains(memberId);
  }

  void setInitialMembers(Set<PusherMember> members) {
    _onlineMembers.clear();

    for (var m in members) {
      _onlineMembers.add(m.userId);
    }

    debugPrint("🟢 Initial Members Stored: $_onlineMembers");
    debugPrint("🟢 Total Online: ${_onlineMembers.length}");

    notifyListeners();
  }

  void addMember(PusherMember member) {
    _onlineMembers.add(member.userId);

    debugPrint("➕ Member Added: ${member.userId}");
    debugPrint("🟢 Current Online Members: $_onlineMembers");

    notifyListeners();
  }

  void removeMember(PusherMember member) {
    _onlineMembers.remove(member.userId);

    debugPrint("➖ Member Removed: ${member.userId}");
    debugPrint("🟢 Current Online Members: $_onlineMembers");

    notifyListeners();
  }
}