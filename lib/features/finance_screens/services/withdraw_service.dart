import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../Utils/auth_user.dart';
import '../data/models/withdraw_account_model.dart';

class WithdrawService {
  static const String baseUrl = "https://upwrkz.com/app";
  final AuthUser _authUser = AuthUser();

  Future<bool> savePaypal({
    required String paypalEmail,
  }) async {
    final response = await _authUser.callApi(
      method: "POST",
      api: "/user/save_withdraw_account",
      data: {
        "paypal_address": paypalEmail,
        "payment_method": "paypal",
      },
    );

    print("🟢 SAVE PAYPAL RESPONSE: $response");

    if (response != null && response["status"] == 1) {
      if (response["response"]?["data"]?["status"] == 1) {
        return true;
      }
      if (response["response"]?["status"] == 1) {
        return true;
      }
    }
    return false;
  }

  Future<bool> saveBank({
    required String bankName,
    required String accountNumber,
    required String swiftCode,
    required String iban,
  }) async {
    final response = await _authUser.callApi(
      method: "POST",
      api: "/user/save_withdraw_account",
      data: {
        "bank_name": bankName,
        "bank_ac_number": accountNumber,
        "bank_swift_code": swiftCode,
        "bank_iban": iban,
        "payment_method": "bank",
      },
    );

    print("🟢 SAVE BANK RESPONSE: $response");

    if (response != null && response["status"] == 1) {
      if (response["response"]?["data"]?["status"] == 1) {
        return true;
      }
      if (response["response"]?["status"] == 1) {
        return true;
      }
    }
    return false;
  }

  Future<List<WithdrawAccount>> getWithdrawAccounts() async {
    final response = await _authUser.callApi(
      method: "GET",
      api: "/user/withdraw_account",
    );

    print("🟢 GET WITHDRAW ACCOUNTS RESPONSE: $response");

    if (response != null &&
        response["status"] == 1 &&
        response["response"]?["status"] == 1) {

      final list = response["response"]?["data"]?["list"] as List?;

      if (list != null) {
        return list.map((e) => WithdrawAccount.fromJson(e)).toList();
      }
    }

    return [];
  }

  Future<bool> removeWithdrawAccount({
    required String accountId,
  }) async {
    final response = await _authUser.callApi(
      method: "POST",
      api: "/user/remove_withdraw_account",
      data: {
        "account_id": accountId,
      },
    );

    print("🟢 REMOVE ACCOUNT RESPONSE: $response");

    if (response != null &&
        response["status"] == 1 &&
        response["response"]?["data"]?["status"] == 1) {
      return true;
    }
    return false;
  }

  Future<bool> processWithdraw({
    required String amount,
    required String paymentType,
    required String accountId,
  }) async {
    final response = await _authUser.callApi(
      method: "POST",
      api: "/user/process_withdraw_fund",
      data: {
        "amount": amount,
        "payment_type": paymentType,
        "account_id": accountId,
      },
    );

    print("🟢 PROCESS WITHDRAW RESPONSE: $response");

    if (response != null &&
        response["status"] == 1 &&
        response["response"]?["status"] == "OK") {
      return true;
    }
    return false;
  }
}