import '../../../../Utils/auth_user.dart';
import '../data/models/offer_detail_employer_model.dart';

class OfferDetailEmployerServices {
  final _auth = AuthUser();

  Future<OfferDetailEmployerModel?> fetchOfferDetails({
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
      return OfferDetailEmployerModel.fromJson(res['response']['data']);
    }

    return null;
  }
}