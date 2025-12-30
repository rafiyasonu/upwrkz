import '../../../../Utils/auth_user.dart';
import '../data/models/offer_details_model.dart';

class OfferDetailsService {
  final _auth = AuthUser();

  Future<OfferDetailsModel?> fetchOfferDetails({
    required String contractId,
  }) async {
    final res = await _auth.callApi(
      method: "GET",
      api: "/project/offer_details",
      data: {
        "contract_id": contractId,
      },
    );

    if (res != null &&
        res['status'] == 1 &&
        res['response']?['status'] == 1) {
      return OfferDetailsModel.fromJson(res['response']['data']);
    }

    return null;
  }
}