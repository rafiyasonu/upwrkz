import '../../../Utils/auth_user.dart';
import '../data/models/proposal_model.dart';

class MyProposalsService {
  final AuthUser _authUser = AuthUser();

  Future<List<ProposalModel>> fetchMyProposals({int page = 1}) async {
    final response = await _authUser.callApi(
      method: "GET",
      api: "/project/bid_freelancer",
      data: {
        "page": page.toString(), // Send page parameter
      },
    );

    if (response["status"] == 1) {
      final list = response["response"]["data"]["list"] as List;
      return list.map((e) => ProposalModel.fromJson(e)).toList();
    }

    return [];
  }
}