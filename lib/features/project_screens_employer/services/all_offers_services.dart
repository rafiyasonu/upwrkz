import '../../../../Utils/auth_user.dart';
import '../data/models/all_offers_model.dart';

class AllOffersServices {
  // Your AuthUser instance
  final AuthUser _auth = AuthUser();

  Future<AllOffersResponse> fetchOffers({int page = 1}) async {
    final response = await _auth.callApi(
      method: "GET",
      api: "/project/offer_client",
      data: {
        "page": page.toString(),
      },
      requireAuth: true,
    );

    if (response != null && response["status"] == 1) {
      final data = response["response"]["data"];
      final list = data["list"] as List;
      final offers = list.map((e) => MyOffer.fromJson(e)).toList();
      
      return AllOffersResponse(
        list: offers,
        totalPage: int.tryParse(data["total_page"]?.toString() ?? "1") ?? 1,
        currentPage: int.tryParse(data["current_page"]?.toString() ?? "1") ?? 1,
      );
    }

    return AllOffersResponse(list: [], totalPage: 1, currentPage: 1);
  }
}

class AllOffersResponse {
  final List<MyOffer> list;
  final int totalPage;
  final int currentPage;

  AllOffersResponse({
    required this.list,
    required this.totalPage,
    required this.currentPage,
  });
}