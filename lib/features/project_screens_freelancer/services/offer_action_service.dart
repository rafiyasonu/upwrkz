import '../../../../Utils/auth_user.dart';

class OfferActionService {
  final AuthUser _authUser = AuthUser();

  Future<bool> acceptOffer({
    required String offerId,
  }) async {
    final response = await _authUser.callApi(
      method: "POST",
      api: "/project/accept_reject_offer",
      data: {
        "offer_id": offerId,
        "action_type": "accept",
        "pushtarget": "1", // ✅ Enable Push Notification
      },
    );

    return response != null &&
        response["status"] == 1 &&
        response["response"]?["status"] == "OK";
  }

  Future<bool> rejectOffer({
    required String offerId,
  }) async {
    final response = await _authUser.callApi(
      method: "POST",
      api: "/project/accept_reject_offer",
      data: {
        "offer_id": offerId,
        "action_type": "reject",
        "pushtarget": "1", // ✅ Enable Push Notification
      },
    );

    return response != null &&
        response["status"] == 1 &&
        response["response"]?["status"] == "OK";
  }
}
