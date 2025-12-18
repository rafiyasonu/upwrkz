import 'package:flutter/material.dart';

import '../../../../Utils/auth_user.dart';
import '../../../../Utils/date_formatter.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/widgets/bottom_navigation/bottom_navigation bar.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/buttons/full_width_button.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../../core/widgets/title/section_title.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';

class Transaction extends StatefulWidget {
  const Transaction({super.key});

  @override
  State<Transaction> createState() => _TransactionState();
}

class _TransactionState extends State<Transaction> {
  int selectedIndex = 0;
  final navItems = buildNavItems();
  DateTime? startDate;
  DateTime? endDate;

  List transactions = [];
  bool isLoading = true;

  String balance = "0.00";
  String totalCredit = "0.00";
  String totalDebit = "0.00";

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  Widget _label(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 2),
        child: Text(
          text,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    fetchTransactions();
  }


  Future<void> fetchTransactions({bool applyFilter = false}) async {
    try {
      final res = await AuthUser().callApi(
        method: "GET",
        api: "/user/transaction_history",
        data: {
          "page": "1",
          "txn_from": startDate == null
              ? ""
              : "${startDate!.year}-${startDate!.month}-${startDate!.day}",
          "txn_to": endDate == null
              ? ""
              : "${endDate!.year}-${endDate!.month}-${endDate!.day}",
        },
      );

      debugPrint("📥 Transaction API Response = $res");

      if (!mounted) return;

      if (res != null && res["status"] == 1) {
        final list =
        List<Map<String, dynamic>>.from(res["response"]["data"]["list"]);

        double credit = 0;
        double debit = 0;

        for (var item in list) {
          final amount = double.tryParse(item["Amount"].toString()) ?? 0;
          if (amount > 0) {
            credit += amount;
          } else {
            debit += amount.abs();
          }
        }

        setState(() {
          transactions = list;
          totalCredit = credit.toStringAsFixed(2);
          totalDebit = debit.toStringAsFixed(2);
          balance = (credit - debit).toStringAsFixed(2);
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint("❌ Transaction Error: $e");
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.backgroundColor, // Light Green Background
      drawer: const Sidebar(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppHeader(
            onMenuTap: () => _scaffoldKey.currentState!.openDrawer(),
            onNotificationTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const NotificationScreen(),
                ),
              );
            },
            onLanguageTap: () {},
          ),
          // ---------------- PAGE TITLE ----------------
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsetsGeometry.fromSTEB(15, 20, 15, 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionTitle(
                      normalText: "Transaction ",
                      boldText: "History",
                    ),

                    const SizedBox(height: 12),

                    // ---------------- DATE FILTER LABEL ----------------
                    _label("Select duration"),

                    const SizedBox(height: 8),

                    // ---------------- DATE FIELDS ----------------
                    Row(
                      children: [
                        // ------------ START DATE ------------
                        Expanded(
                          child: GestureDetector(
                            onTap: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: DateTime.now(),
                                firstDate: DateTime(2020),
                                lastDate: DateTime(2035),
                              );
                              if (picked != null) {
                                setState(() => startDate = picked);
                              }
                            },
                            child: Container(
                              height: 48,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(color: Colors.black12),
                              ),
                              alignment: Alignment.centerLeft,
                              child: Text(
                                startDate == null
                                    ? "From"
                                    : "${startDate!.day}/${startDate!.month}/${startDate!.year}",
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 10),

                        // ------------ END DATE ------------
                        Expanded(
                          child: GestureDetector(
                            onTap: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: DateTime.now(),
                                firstDate: DateTime(2020),
                                lastDate: DateTime(2035),
                              );
                              if (picked != null) {
                                setState(() => endDate = picked);
                              }
                            },
                            child: Container(
                              height: 48,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(color: Colors.black12),
                              ),
                              alignment: Alignment.centerLeft,
                              child: Text(
                                endDate == null
                                    ? "To"
                                    : "${endDate!.day}/${endDate!.month}/${endDate!.year}",
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // ---------------- SHOW TRANSACTION BUTTON ----------------

                    FullWidthButton(
                      title: "Show Transaction History",
                      onTap: () {
                        setState(() => isLoading = true);
                        fetchTransactions(applyFilter: true);
                      },
                    ),


                    const SizedBox(height: 10),

                    // ---------------- DOWNLOAD CSV DISABLED ----------------
                    _mainButton(
                      text: "Download CSV",
                      bg: Colors.transparent,
                      border: AppColors.primary,
                    ),

                    const SizedBox(height: 20),

                    // ---------------- SUMMARY CARDS ----------------
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _summaryCard(
                          imagePath: "assets/images/money1.png",
                          title: "Balance",
                          amount: "\$$balance",
                        ),
                        _summaryCard(
                          imagePath: "assets/images/money2.png",
                          title: "Total Credit",
                          amount: "\$$totalCredit",
                        ),
                        _summaryCard(
                          imagePath: "assets/images/money3.png",
                          title: "Total Debit",
                          amount: "\$$totalDebit",
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // ---------------- TRANSACTION DETAILS HEADING ----------------
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Transaction Details",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        Text(
                          "View All",
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // ---------------- TRANSACTION LIST ----------------
                    if (isLoading)
                      const Padding(
                        padding: EdgeInsets.only(top: 20),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (transactions.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(top: 20),
                        child: Center(child: Text("No transactions found")),
                      )
                    else
                      ListView.separated(
                        padding: EdgeInsets.zero, // ⭐ IMPORTANT
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: transactions.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 15),
                        itemBuilder: (context, index) {
                          final item = transactions[index];

                          final amount =
                              double.tryParse(item["Amount"].toString()) ?? 0;

                          final isCredit = amount > 0;

                          return transactionCard(
                            title: item["description"] ?? "",
                            amountText:
                            "${isCredit ? "Credit" : "Debit"}: \$${amount.abs().toStringAsFixed(2)}, "
                                "Date: ${DateFormatter.formatDateTime(item["transaction_date"])}",
                            status: item["status"] == "1" ? "Success" : "Pending",
                            statusBg: item["status"] == "1"
                                ? const Color(0xFFD7EECE)
                                : Colors.orange.shade100,
                            statusColor: item["status"] == "1"
                                ? const Color(0xFF64BE43)
                                : Colors.orange,
                          );
                        },
                      ),

                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNavigationBar(
        selectedIndex: selectedIndex,
        items: navItems,
        onItemSelected: (index) => setState(() => selectedIndex = index),
      ),
    );
  }

  // ---------------- MAIN BUTTON ----------------
  Widget _mainButton({
    required String text,
    required Color bg,
    required Color border,
  }) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: border, width: 2),
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        style: TextStyle(
          color: AppColors.primary,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // ---------------- SUMMARY CARD ----------------
  Widget _summaryCard({
    required String imagePath,   // <-- replaced IconData with imagePath
    required String title,
    required String amount,
  }) {
    return Container(
      width: 105,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            spreadRadius: 1,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Image.asset(
            imagePath,
            height: 28,
            width: 28,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 5),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            amount,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- TRANSACTION CARD ----------------
  Widget transactionCard({
    required String title,
    required String amountText,
    required String status,
    required Color statusBg,
    required Color statusColor,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            spreadRadius: 1,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            amountText,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.black87,
            ),
          ),

          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            decoration: BoxDecoration(
              color: statusBg,
              borderRadius: BorderRadius.circular(40),
            ),
            child: Text(
              status,
              style: TextStyle(
                color: statusColor,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

}
