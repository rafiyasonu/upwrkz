import '../../../../Utils/auth_user.dart';
import '../data/models/all_posting_model.dart';

class AllPostingServices {
  static final AuthUser _auth = AuthUser();

  static Future<List<AllPostingModel>> fetchMyProjects({int page = 1}) async {
    final response = await _auth.callApi(
      method: "GET",
      api: "/project/myproject",
      data: {
        "page": page.toString(),
      },
      requireAuth: true,
    );

    if (response != null && response["status"] == 1) {
      final list = response["response"]["data"]["list"] as List;
      return list.map((e) => AllPostingModel.fromJson(e)).toList();
    }

    return [];
  }
}
