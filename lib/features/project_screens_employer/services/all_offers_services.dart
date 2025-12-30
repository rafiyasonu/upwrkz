import '../../../../Utils/auth_user.dart';
import '../data/models/all_offers_model.dart';

class MyOfferService {
  static final AuthUser _auth = AuthUser();

  static Future<List<MyOffer>> fetchOffers({int page = 1}) async {
    final response = await _auth.callApi(
      method: "GET",
      api: "/project/offer_client",
      data: {
        "page": page.toString(),
      },
      requireAuth: true,
    );

    if (response != null && response["status"] == 1) {
      final list = response["response"]["data"]["list"] as List;
      return list.map((e) => MyOffer.fromJson(e)).toList();
    }

    return [];
  }
}
