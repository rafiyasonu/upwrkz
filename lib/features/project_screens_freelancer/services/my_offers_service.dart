import '../../../Utils/auth_user.dart';
import '../data/models/offer_model.dart';

class PaginatedOffers {
  final List<OfferModel> list;
  final int currentPage;
  final int totalPage;

  PaginatedOffers({
    required this.list,
    required this.currentPage,
    required this.totalPage,
  });
}

class MyOffersService {
  final AuthUser _authUser = AuthUser();

  Future<PaginatedOffers> fetchMyOffers({int page = 1}) async {
    final response = await _authUser.callApi(
      method: "GET",
      api: "/project/offer_freelancer",
      data: {
        "page": page.toString(),
      },
    );

    if (response["status"] == 1) {
      final data = response["response"]["data"];

      return PaginatedOffers(
        list: (data["list"] as List)
            .map((e) => OfferModel.fromJson(e))
            .toList(),
        currentPage: int.parse(data["current_page"]),
        totalPage: data["total_page"],
      );
    }

    return PaginatedOffers(
      list: [],
      currentPage: page,
      totalPage: page,
    );
  }
}
