import 'dart:convert';
import 'package:http/http.dart' as http;

import '../data/models/withdraw_account_model.dart';

class WithdrawService {
  static const String baseUrl = "https://upwrkz.com/app";

  Future<bool> savePaypal({
    required int memberId,
    required String paypalEmail,
  }) async {
    final uri = Uri.parse(
      "$baseUrl/user/save_withdraw_account"
      "?member_id=$memberId&originatesoft_lang=en",
    );

    print("🔵 SAVE PAYPAL API URL: $uri");
    print("🔵 PAYPAL EMAIL: $paypalEmail");

    final response = await http.post(
      uri,
      body: {"paypal_address": paypalEmail, "payment_method": "paypal"},
    );

    print("🟢 STATUS CODE: ${response.statusCode}");
    print("🟢 RESPONSE BODY: ${response.body}");

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return json["status"] == 1 && json["response"]["data"]["status"] == 1;
    } else {
      return false;
    }
  }

  Future<bool> saveBank({
    required int memberId,
    required String bankName,
    required String accountNumber,
    required String swiftCode,
    required String iban,
  }) async {
    final uri = Uri.parse(
      "$baseUrl/user/save_withdraw_account"
      "?member_id=$memberId&originatesoft_lang=en",
    );

    print("🔵 SAVE BANK URL: $uri");

    final response = await http.post(
      uri,
      body: {
        "bank_name": bankName,
        "bank_ac_number": accountNumber,
        "bank_swift_code": swiftCode,
        "bank_iban": iban,
        "payment_method": "bank",
      },
    );

    print("🟢 STATUS: ${response.statusCode}");
    print("🟢 RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return json["status"] == 1 && json["response"]["data"]["status"] == 1;
    }
    return false;
  }

  Future<List<WithdrawAccount>> getWithdrawAccounts({
    required int memberId,
  }) async {
    final uri = Uri.parse(
      "$baseUrl/user/withdraw_account"
          "?member_id=$memberId&originatesoft_lang=en",
    );

    print("🔵 GET WITHDRAW ACCOUNTS: $uri");

    final response = await http.get(uri);

    print("🟢 STATUS CODE: ${response.statusCode}");
    print("🟢 RESPONSE BODY: ${response.body}");

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);

      if (json['status'] == 1 &&
          json['response']['status'] == 1) {
        final list = json['response']['data']['list'] as List;

        return list
            .map((e) => WithdrawAccount.fromJson(e))
            .toList();
      }
    }

    return [];
  }

  Future<bool> removeWithdrawAccount({
    required int memberId,
    required String accountId,
  }) async {
    final uri = Uri.parse(
      "$baseUrl/user/remove_withdraw_account"
          "?member_id=$memberId&originatesoft_lang=en",
    );

    print("🔴 REMOVE ACCOUNT URL: $uri");
    print("🔴 ACCOUNT ID: $accountId");

    final response = await http.post(
      uri,
      body: {
        "account_id": accountId,
      },
    );

    print("🟢 STATUS CODE: ${response.statusCode}");
    print("🟢 RESPONSE BODY: ${response.body}");

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return json["status"] == 1 &&
          json["response"]["data"]["status"] == 1;
    }
    return false;
  }

  Future<bool> processWithdraw({
    required int memberId,
    required String amount,
    required String paymentType,
    required String accountId,
  }) async {
    final uri = Uri.parse(
      "$baseUrl/user/process_withdraw_fund"
          "?member_id=$memberId&originatesoft_lang=en",
    );

    print("🔵 WITHDRAW API URL: $uri");
    print("🔵 AMOUNT: $amount");
    print("🔵 PAYMENT TYPE: $paymentType");
    print("🔵 ACCOUNT ID: $accountId");

    final response = await http.post(
      uri,
      body: {
        "amount": amount,
        "payment_type": paymentType,
        "account_id": accountId,
      },
    );

    print("🟢 STATUS CODE: ${response.statusCode}");
    print("🟢 RESPONSE BODY: ${response.body}");

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return json["status"] == 1 &&
          json["response"]["status"] == "OK";
    } else {
      return false;
    }
  }


}
