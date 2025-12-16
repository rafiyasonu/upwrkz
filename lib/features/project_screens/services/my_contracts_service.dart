
import '../../../Utils/auth_user.dart';
import '../data/models/contract_model.dart';

class MyContractsService {
  final AuthUser _authUser = AuthUser();

  Future<List<ContractModel>> fetchContracts({
    required String show, // all | pending | completed
    int page = 1,
  }) async {
    final response = await _authUser.callApi(
      method: "GET",
      api: "/project/contract_freelancer",
      data: {
        "page": page.toString(),
        "show": show,
      },
    );

    if (response["status"] == 1) {
      final list = response["response"]["data"]["list"] as List;
      return list.map((e) => ContractModel.fromJson(e)).toList();
    }

    return [];
  }
}