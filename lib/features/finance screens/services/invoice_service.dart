import '../../../../Utils/auth_user.dart';
import '../data/models/invoice_model.dart';

class InvoiceService {
  final AuthUser _authUser = AuthUser();

  Future<List<InvoiceModel>> fetchInvoices({
    int page = 1,
    String show = "all", // all / pending / completed / rejected
  }) async {
    final response = await _authUser.callApi(
      method: "GET",
      api: "/user/invoice",
      data: {
        "page": page.toString(),
        "show": show,
        "get_all_invoice": "1",
      },
    );

    if (response != null &&
        response["status"] == 1 &&
        response["response"]?["data"]?["list"] != null) {
      final List list = response["response"]["data"]["list"];
      return list.map((e) => InvoiceModel.fromJson(e)).toList();
    }

    return [];
  }
}
