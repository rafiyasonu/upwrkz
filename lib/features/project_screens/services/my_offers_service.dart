
import '../../../Utils/auth_user.dart';
import '../data/models/offer_model.dart';

class MyOffersService {
  final AuthUser _authUser = AuthUser();

  Future<List<OfferModel>> fetchMyOffers({int page = 1}) async {
    final response = await _authUser.callApi(
      method: "GET",
      api: "/project/offer_freelancer",
      data: {
        "page": page.toString(),
      },
    );

    if (response["status"] == 1) {
      final list = response["response"]["data"]["list"] as List;
      return list.map((e) => OfferModel.fromJson(e)).toList();
    }

    return [];
  }
}
