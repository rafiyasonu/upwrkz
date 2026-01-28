import '../../../Utils/auth_user.dart';
import '../../project_screens_freelancer/data/models/contract_model.dart';
import '../data/models/all_contract_model.dart';

class AllContractService {
  static Future<List<AllContractModel>> fetchContracts(
      String show, {
        int page = 1,
      }) async {
    final auth = AuthUser();

    final res = await auth.callApi(
      method: "GET",
      api: "/project/contract_client",
      data: {
        "page": page.toString(), // ✅ dynamic page
        "show": show,            // all | pending | completed
      },
    );

    if (res == null || res["status"] != 1) return [];

    final list = res["response"]["data"]["list"] as List;
    return list.map((e) => AllContractModel.fromJson(e)).toList();
  }
}

