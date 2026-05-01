import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:media_store_plus/media_store_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:open_file/open_file.dart';

import '../../../../Utils/auth_user.dart';
import '../../../../Utils/date_formatter.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/localization/t.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/buttons/full_width_button.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';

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
  bool isDownloading = false;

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
            fontSize: 14,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _initMediaStore();
    fetchTransactions();
    _requestPermissions();
  }

  Future<void> _initMediaStore() async {
    await MediaStore.ensureInitialized();

    // ✅ REQUIRED
    MediaStore.appFolder = "Upwrkz";
  }

  // Request permissions on app start
  Future<void> _requestPermissions() async {
    if (Platform.isAndroid) {
      final androidVersion = await _getAndroidVersion();
      if (androidVersion >= 33) {
        // Android 13+ - request media permissions
        await [
          Permission.photos,
          Permission.videos,
          Permission.audio,
        ].request();
      } else {
        // Android 12 and below - request storage permission
        await Permission.storage.request();
      }
    }
  }

  // Get Android version
  Future<int> _getAndroidVersion() async {
    if (Platform.isAndroid) {
      try {
        // You can use device_info_plus package for accurate version
        // For now, return a safe default
        return 33; // Assuming Android 13+
      } catch (e) {
        return 30;
      }
    }
    return 0;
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
        final list = List<Map<String, dynamic>>.from(
          res["response"]["data"]["list"],
        );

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

  // Method to download CSV file directly
  Future<void> downloadCSV() async {
    if (isDownloading) return;

    setState(() {
      isDownloading = true;
    });

    try {
      // Check and request permissions based on Android version
      if (Platform.isAndroid) {
        final androidVersion = await _getAndroidVersion();
        bool hasPermission = false;

        if (androidVersion >= 33) {
          // Android 13+ - check media permissions
          final photosStatus = await Permission.photos.status;
          final videosStatus = await Permission.videos.status;
          final audioStatus = await Permission.audio.status;

          if (!photosStatus.isGranted &&
              !videosStatus.isGranted &&
              !audioStatus.isGranted) {
            final result = await [
              Permission.photos,
              Permission.videos,
              Permission.audio,
            ].request();
            hasPermission =
                result[Permission.photos]?.isGranted == true ||
                result[Permission.videos]?.isGranted == true ||
                result[Permission.audio]?.isGranted == true;
          } else {
            hasPermission = true;
          }
        } else {
          // Android 12 and below
          final status = await Permission.storage.request();
          hasPermission = status.isGranted;
        }

        if (!hasPermission) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  t(
                    'storage_permission_denied',
                    fallback:
                        'Storage permission denied. Cannot download file.',
                  ),
                ),
                backgroundColor: Colors.red,
              ),
            );
          }
          setState(() => isDownloading = false);
          return;
        }
      }

      // Make API call with CSV=1 parameter
      final res = await AuthUser().callApi(
        method: "GET",
        api: "/user/transaction_history",
        data: {
          "page": "1",
          "CSV": "1",
          "txn_from": startDate == null
              ? ""
              : "${startDate!.year}-${startDate!.month}-${startDate!.day}",
          "txn_to": endDate == null
              ? ""
              : "${endDate!.year}-${endDate!.month}-${endDate!.day}",
        },
      );

      debugPrint("📥 CSV API Response = $res");

      if (!mounted) {
        setState(() => isDownloading = false);
        return;
      }

      if (res != null &&
          res["status"] == 1 &&
          res["response"] != null &&
          res["response"]["data"] != null &&
          res["response"]["data"]["csv"] != null) {
        final csvData = res["response"]["data"]["csv"];
        final fileUrl = csvData["url"];
        final fileName = csvData["file_name"];

        if (fileUrl != null && fileName != null) {
          // Show downloading message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.green,
              content: Text(
                t('downloading_file', fallback: 'Downloading file...'),
              ),
              duration: Duration(seconds: 1),
            ),
          );

          // Download and save the file
          final success = await _downloadAndSaveFile(fileUrl, fileName);

          if (success && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text("✓  File downloaded successfully"),
                backgroundColor: Colors.green,
                duration: const Duration(seconds: 3),
              ),
            );
          } else if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  t(
                    'failed_to_download_csv',
                    fallback: 'Failed to download CSV file',
                  ),
                ),
                backgroundColor: Colors.red,
              ),
            );
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                t(
                  'invalid_csv_response',
                  fallback: 'Invalid CSV response from server',
                ),
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              t(
                'failed_to_get_csv_data',
                fallback: 'Failed to get CSV data from server',
              ),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      debugPrint("❌ CSV Download Error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              t(
                'error_downloading_csv',
                fallback: 'Error downloading CSV: ${e.toString()}',
              ),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isDownloading = false;
        });
      }
    }
  }

  // Helper method to download and save file
  Future<bool> _downloadAndSaveFile(String url, String fileName) async {
    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        // ✅ Use MediaStore (BEST for Android 10+)
        final result = await MediaStore().saveFile(
          tempFilePath: await _createTempFile(response.bodyBytes, fileName),
          dirType: DirType.download,
          dirName: DirName.download,
        );

        debugPrint("Saved via MediaStore: $result");

        return true;
      } else {
        return false;
      }
    } catch (e) {
      debugPrint("Download error: $e");
      return false;
    }
  }

  Future<String> _createTempFile(List<int> bytes, String fileName) async {
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/$fileName');
    await file.writeAsBytes(bytes);
    return file.path;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF6F4F1),
      drawer: const Sidebar(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsGeometry.fromSTEB(15, 38, 15, 10),
            child: Row(
              children: [
                /// Back
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: const Icon(
                    Icons.arrow_back,
                    size: 24,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(width: 12),

                /// Title
                Text(
                  t('transaction_history', fallback: "Transaction History"),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsetsGeometry.fromSTEB(15, 20, 15, 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ---------------- DATE FILTER LABEL ----------------
                    _label(t('select_duration', fallback: "Select duration")),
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
                                    ? t('from', fallback: "From")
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
                                    ? t('to', fallback: "To")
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
                      title: t(
                        'show_transaction_history',
                        fallback: "Show Transaction History",
                      ),
                      onTap: () {
                        setState(() => isLoading = true);
                        fetchTransactions(applyFilter: true);
                      },
                    ),
                    const SizedBox(height: 12),

                    // ---------------- DOWNLOAD CSV BUTTON ----------------
                    GestureDetector(
                      onTap: isDownloading ? null : downloadCSV,
                      child: Container(
                        height: 48,
                        decoration: BoxDecoration(
                          color: isDownloading
                              ? Colors.grey.shade300
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(40),
                          border: Border.all(
                            color: AppColors.primary,
                            width: 2,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: isDownloading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    AppColors.primary,
                                  ),
                                ),
                              )
                            : Text(
                                t('download_csv', fallback: "Download CSV"),
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ---------------- SUMMARY CARDS ----------------
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _summaryCard(
                          imagePath: "assets/images/money1.png",
                          title: t('balance', fallback: "Balance"),
                          amount: "\$$balance",
                        ),
                        _summaryCard(
                          imagePath: "assets/images/money2.png",
                          title: t('total_credit', fallback: "Total Credit"),
                          amount: "\$$totalCredit",
                        ),
                        _summaryCard(
                          imagePath: "assets/images/money3.png",
                          title: t('total_debit', fallback: "Total Debit"),
                          amount: "\$$totalDebit",
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // ---------------- TRANSACTION DETAILS HEADING ----------------
                    Text(
                      t('transaction_details', fallback: "Transaction Details"),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // ---------------- TRANSACTION LIST ----------------
                    if (isLoading)
                      const Padding(
                        padding: EdgeInsets.only(top: 20),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (transactions.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 20),
                        child: Center(
                          child: Text(
                            t(
                              'no_transactions_found',
                              fallback: "No transactions found",
                            ),
                          ),
                        ),
                      )
                    else
                      ListView.separated(
                        padding: EdgeInsets.zero,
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
                                "${isCredit ? t('credit', fallback: "Credit") : t('debit', fallback: "Debit")}: \$${amount.abs().toStringAsFixed(2)}, "
                                "${t('date', fallback: "Date")}: ${DateFormatter.formatDateTime(item["transaction_date"])}",
                            status: item["status"] == "1"
                                ? t('success', fallback: "Success")
                                : t('pending', fallback: "Pending"),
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
    );
  }

  // ---------------- SUMMARY CARD ----------------
  Widget _summaryCard({
    required String imagePath,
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
          Image.asset(imagePath, height: 28, width: 28, fit: BoxFit.contain),
          const SizedBox(height: 5),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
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
            style: const TextStyle(fontSize: 13, color: Colors.black87),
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
