import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:upwrkz/Utils/sidebar_state.dart';
import '../../../../Utils/auth_user.dart';
import '../../../../Utils/date_formatter.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/localization/t.dart';
import '../../../../core/routes/smooth_route.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';
import 'employer_dashboard.dart';
import '../../../contract/presentation/pages/contract_screen.dart';

class ContractList extends StatefulWidget {
  final bool isHourly;
  final String contractId;
  const ContractList({
    super.key,
    required this.isHourly,
    required this.contractId,
  });

  @override
  State<ContractList> createState() => _ActivityFeedListState();
}

class _ActivityFeedListState extends State<ContractList> {
  List contracts = [];
  int selectedIndex = 0; // Profile tab active by default
  final navItems = buildNavItems();
  Map<String, dynamic>? dashboardData;
  bool isLoading = true;
  bool get isHourly => widget.isHourly;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  @override
  void initState() {
    super.initState();
    fetchDashboard();
  }

  Future<void> fetchDashboard() async {
    try {
      final res = await AuthUser().callApi(method: "GET", api: "/dashboard");

      if (!mounted) return;

      if (res["status"] == 1) {
        final data = res["response"];

        setState(() {
          dashboardData = data;

          contracts = List<Map<String, dynamic>>.from(
            data["contract_list"] ?? [],
          );

          isLoading = false;
        });
        print("🔔 NOTIFICATIONS LIST:");
        print(const JsonEncoder.withIndent('  ').convert(contracts));
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      print("❌ Dashboard error: $e");
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.backgroundColor, // green background
      drawer: const Sidebar(),
      body: Column(
        children: [
          // --- REUSABLE HEADER ---
          AppHeader(
            onMenuTap: () {
              Navigator.push(context, slideLeftToRightRoute(const Sidebar()));
            },
            onNotificationTap: () {
              Navigator.push(context, smoothRoute(const NotificationScreen()));
            },
            onLanguageTap: () {
              // Open language selection popup
            },
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 25),

                  // Invitation for Bids
                  _sectionTitle(
                    t('recent', fallback: "Recent "),
                    t('contracts', fallback: "Contracts"),
                  ),
                  const SizedBox(height: 10),

                  if (isLoading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 30),
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      ),
                    )
                  else if (contracts.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Text(
                        t(
                          'no_contract_available',
                          fallback: "No contract available",
                        ),
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                        ),
                      ),
                    )
                  else
                    ...contracts.asMap().entries.map((entry) {
                      final index = entry.key;
                      final c = entry.value;
                      final bool completed = c["is_contract_ended"] == "1";

                      final contractThemes = [
                        {
                          "icon": Icons.desktop_windows,
                          "bg": const Color.fromARGB(255, 133, 41, 22),
                        },
                        {"icon": Icons.code, "bg": const Color(0xFF1565C0)},
                        {"icon": Icons.brush, "bg": const Color(0xFF6A1B9A)},
                        {
                          "icon": Icons.analytics,
                          "bg": const Color(0xFFE65100),
                        },
                      ];
                      final theme =
                          contractThemes[index % contractThemes.length];

                      return EmployerContractCard(
                        title: c["contract_title"] ?? "",
                        budget: "\$${c["contract_amount"]}",
                        date: DateFormatter.formatDateTime(c["contract_date"]),
                        progressStatus: completed
                            ? t('completed', fallback: "Completed")
                            : t('in_process', fallback: "In Process"),
                        progressBg: completed
                            ? const Color(0xFFBDE9F8)
                            : const Color(0xFFD7EECE),
                        progressText: completed
                            ? const Color(0xFF02A9E5)
                            : const Color(0xFF64BE43),
                        icon: theme["icon"] as IconData,
                        iconBg: theme["bg"] as Color,
                        onTap: () {
                          Navigator.push(
                            context,
                            smoothRoute(
                              MilestoneContract(
                                isHourly:
                                    c["is_hourly"] == "1", // ✅ safer if exists
                                contractId: c["contract_id"]
                                    .toString(), // ✅ correct ID
                                contractName:
                                    c["contract_title"] ??
                                    t(
                                      'contract_details',
                                      fallback: "Contract Details",
                                    ), // ✅ pass name
                              ),
                            ),
                          );
                        },
                      );
                    }),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String normal, String bold) {
    return RichText(
      text: TextSpan(
        text: normal,
        style: const TextStyle(
          fontSize: 22,
          color: Colors.black,
          fontWeight: FontWeight.w600,
        ),
        children: [
          TextSpan(
            text: bold,
            style: const TextStyle(
              color: Colors.green,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
