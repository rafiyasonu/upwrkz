import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/localization/t.dart';
import 'package:upwrkz/features/contract/presentation/pages/contract_screen.dart';
import 'package:upwrkz/features/dashboard/presentation/pages/application_details.dart';
import 'package:upwrkz/features/freelancer_list/presentation/pages/freelancer_list.dart';
import 'package:upwrkz/features/project_screens_employer/presentation/pages/all_contract.dart';
import 'package:upwrkz/main.dart';
import 'package:upwrkz/Utils/sidebar_state.dart';

import '../../../../Utils/auth_user.dart';
import '../../../../Utils/date_formatter.dart';
import '../../../../core/routes/smooth_route.dart';

import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../finance_screens/presentation/pages/add_fund.dart';
import '../../../job_post/presentation/pages/job_post_step_one.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';

class EmployerDashboard extends StatefulWidget {
  final String? contractId;
  const EmployerDashboard({super.key, this.isHourly, this.contractId});
  final bool? isHourly;
  @override
  State<EmployerDashboard> createState() => _EmployerDashboardState();
}

class _EmployerDashboardState extends State<EmployerDashboard>
    with SingleTickerProviderStateMixin, RouteAware {
  int selectedIndex = 0;
  bool get isHourly => widget.isHourly ?? false;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  bool isLoading = true;

  List notifications = [];
  List contracts = [];
  List proposals = [];

  Map<String, dynamic>? stats;
  Map<String, dynamic>? wallet;

  String memberName = "";
  String walletBalance = "0.00";

  Future<void> fetchDashboard() async {
    try {
      final res = await AuthUser().callApi(method: "GET", api: "/dashboard");

      if (!mounted) return;
      if (res["status"] == 1) {
        final data = res["response"];

        // ✅ ADD THIS
        final prefs = await SharedPreferences.getInstance();
        prefs.setString('member_name', data["member_name"] ?? "");
        prefs.setString('organization_name', data["organisation_name"] ?? "");
        setState(() {
          notifications = List<Map<String, dynamic>>.from(
            data["notification_list"] ?? [],
          );

          contracts = List<Map<String, dynamic>>.from(
            data["contract_list"] ?? [],
          );

          proposals = List<Map<String, dynamic>>.from(
            data["all_proposal"] ?? [],
          );

          stats = data["stat"];
          wallet = data["member_wallet"];

          memberName = data["member_name"] ?? "";
          walletBalance = data["member_wallet"]?["balance"] ?? "0.00";

          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint("❌ Employer Dashboard error: $e");
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    fetchDashboard();
    dashboardRefreshNotifier.addListener(_onGlobalRefresh);
  }

  void _onGlobalRefresh() {
    if (mounted) {
      setState(() {
        isLoading = true;
      });
      fetchDashboard();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context)!);
  }

  @override
  void dispose() {
    dashboardRefreshNotifier.removeListener(_onGlobalRefresh);
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    setState(() {
      isLoading = true;
    });
    fetchDashboard();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.backgroundColor,
      drawer: const Sidebar(),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() {
            isLoading = true;
          });
          fetchDashboard();
        },
        backgroundColor: AppColors.primary,
        mini: true,
        child: const Icon(Icons.refresh, color: Colors.white),
      ),
      body: Column(
        children: [
          // Header Section - Green background
          Container(
            padding: const EdgeInsets.only(
              top: 50,
              left: 16,
              right: 16,
              bottom: 25,
            ),
            decoration: const BoxDecoration(color: AppColors.primary),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row with Menu, Greeting, and Notification
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // MENU ICON
                    GestureDetector(
                      onTap: () {
                        _scaffoldKey.currentState!.openDrawer();
                      },
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.20),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.menu,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 15),

                    // GREETING TEXT
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "${t('hi', fallback: "Hi")}, $memberName 👋",
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 1),
                          const Text(
                            "Good Morning",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // NOTIFICATION ICON
                    GestureDetector(
                      onTap: () async {
                        await Navigator.push(
                          context,
                          smoothRoute(NotificationScreen()),
                        );
                        fetchDashboard();
                      },
                      child: Stack(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.20),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.notifications_none,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          Positioned(
                            right: 2,
                            top: 0,
                            child: Container(
                              height: 8,
                              width: 8,
                              decoration: const BoxDecoration(
                                color: Color(0xFF73CA1D),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                // Search Bar
                GestureDetector(
                  onTap: () async {
                    // Navigate to Job List screen when tapped
                    await Navigator.push(
                      context,
                      smoothRoute(const FreelancerList()),
                    );
                    fetchDashboard();
                  },
                  child: Container(
                    height: 46,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.20),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search, color: Colors.white70),
                        const SizedBox(width: 10),
                        Text(
                          t(
                            'search_freelancers',
                            fallback: "Search Freelancers...",
                          ),
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 22),

                // Profile Card
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2F2F2),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      // Left Side (Wallet Text + Amount)
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t('wallet_balance', fallback: "Wallet Balance"),
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.black87,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "\$$walletBalance",
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Add Money Button
                      GestureDetector(
                        onTap: () async {
                          await Navigator.push(
                            context,
                            smoothRoute(const AddFund()),
                          );
                          fetchDashboard();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF64BE43), // Green button
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Text(
                            t('add_money', fallback: "Add Money"),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0xFFF6F4F1),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(25),
                  topRight: Radius.circular(25),
                ),
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(25),
                  topRight: Radius.circular(25),
                ),
                child: isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      )
                    : SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            /// STATS
                            _statsGrid(),

                            const SizedBox(height: 18),

                            /// POST JOB BUTTON
                            _postJobButton(),

                            const SizedBox(height: 25),

                            /// RECENT APPLICATIONS
                            if (proposals.isNotEmpty) _recentApplications(),

                            const SizedBox(height: 25),

                            /// RECENT CONTRACTS
                            if (contracts.isNotEmpty) ...[
                              _sectionTitle(
                                t(
                                  'recent_contracts',
                                  fallback: "Recent Contracts",
                                ),
                                onTap: () async {
                                  await Navigator.push(
                                    context,
                                    smoothRoute(AllContract()),
                                  );
                                  fetchDashboard();
                                },
                              ),

                              const SizedBox(height: 12),

                              ...contracts.take(3).map((c) {
                                /// APPROVAL STATUS
                                // final bool approved =
                                //     c["contract_status"] == "1";

                                /// PROGRESS STATUS
                                final bool completed =
                                    c["is_contract_ended"] == "1";

                                return EmployerContractCard(
                                  title: c["contract_title"] ?? "",
                                  budget: "\$${c["contract_amount"]}",
                                  date: DateFormatter.formatDateTime(
                                    c["contract_date"],
                                  ),

                                  progressStatus: completed
                                      ? t('completed', fallback: "Completed")
                                      : t('in_process', fallback: "In Process"),
                                  progressBg: completed
                                      ? const Color(0xFFBDE9F8)
                                      : const Color(0xFFD7EECE),
                                  progressText: completed
                                      ? const Color(0xFF02A9E5)
                                      : const Color(0xFF64BE43),

                                  onTap: () async {
                                    await Navigator.push(
                                      context,
                                      smoothRoute(
                                        MilestoneContract(
                                          isHourly: c["is_hourly"] == "1",
                                          contractId:
                                              c["contract_id"]?.toString() ??
                                              "",
                                          contractName:
                                              c["contract_title"] ??
                                              t(
                                                'contract_details',
                                                fallback: "Contract Details",
                                              ), // ✅ ADD THIS
                                        ),
                                      ),
                                    );
                                    fetchDashboard();
                                  },
                                );
                              }),
                              const SizedBox(height: 30),
                              // Column(
                              //   mainAxisSize: MainAxisSize.min,
                              //   crossAxisAlignment: CrossAxisAlignment.start, // 👈 Align column children to left
                              //   children: [
                              //     const SizedBox(height: 25),
                              //
                              //     // Big Heading
                              //     RichText(
                              //       textAlign: TextAlign.left, // 👈 Align text inside RichText
                              //       text: TextSpan(
                              //         children: [
                              //           TextSpan(
                              //             text: 'Made With ',
                              //             style: TextStyle(
                              //               fontSize: 36,
                              //               fontWeight: FontWeight.w800,
                              //               color: Colors.grey.shade400,
                              //               height: 1.2,
                              //             ),
                              //           ),
                              //           const TextSpan(
                              //             text: '❤️',
                              //             style: TextStyle(fontSize: 30),
                              //           ),
                              //           TextSpan(
                              //             text: '\nfrom Upwrkz.',
                              //             style: TextStyle(
                              //               fontSize: 36,
                              //               fontWeight: FontWeight.w800,
                              //               color: Colors.grey.shade400,
                              //               height: 1.2,
                              //             ),
                              //           ),
                              //         ],
                              //       ),
                              //     ),
                              //
                              //     const SizedBox(height: 8),
                              //
                              //     // App Version
                              //     Text(
                              //       'App Version v1.01',
                              //       textAlign: TextAlign.left,
                              //       style: TextStyle(
                              //         fontSize: 14,
                              //         color: Colors.grey.shade400,
                              //         fontWeight: FontWeight.w600,
                              //       ),
                              //     ),
                              //
                              //     const SizedBox(height: 60),
                              //   ],
                              // )
                            ],
                          ],
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statItem(String title, String value, IconData icon, Color bgColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(blurRadius: 6, color: Colors.black.withValues(alpha: 0.05)),
        ],
      ),
      child: Row(
        children: [
          // 🔵 Circular Icon Background
          Container(
            height: 35,
            width: 35,
            decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
            child: Padding(
              padding: const EdgeInsets.all(5),
              child: Icon(icon, color: Colors.white, size: 18),
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                    color: Color(0xFF64BE43),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(
    String title, {
    bool showNew = false,
    VoidCallback? onTap,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        /// LEFT SIDE (Title + Optional New Badge)
        Row(
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Color(0xFF33343A), // dark grey like image
              ),
            ),

            if (showNew) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF833AB4), // reddish
                      Color(0xFFFD1D1D), // orange
                      Color(0xFFFCB045), // orange
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  "New",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),

        /// RIGHT SIDE ARROW BUTTON
        if (onTap != null)
          GestureDetector(
            onTap: onTap,
            child: Container(
              height: 22,
              width: 38,
              decoration: BoxDecoration(
                color: Color(0xFF1B5E20), // dark green like screenshot
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Center(
                child: Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _statsGrid() {
    if (stats == null) return const SizedBox();

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 13,
      childAspectRatio: 2.0,
      children: [
        _statItem(
          t('open_contracts', fallback: "Open Contracts"),
          stats!["open_contract"].toString(),
          Icons.folder,
          Colors.orange,
        ),
        _statItem(
          t('completed_contracts', fallback: "Completed Contracts"),
          stats!["complete_contract"].toString(),
          Icons.done_all,
          Colors.green,
        ),
        _statItem(
          t('total_spent', fallback: "Total Spent"),
          "\$${stats!["total_spent"]}",
          Icons.attach_money,
          Colors.blue,
        ),
        _statItem(
          t('wallet_balance', fallback: "Wallet Balance"),
          "\$${wallet?["balance"] ?? "0"}",
          Icons.wallet,
          Colors.redAccent,
        ),
      ],
    );
  }

  Widget _postJobButton() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 10),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF64BE43),
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        onPressed: () async {
          await Navigator.push(context, smoothRoute(const JobPostStepOne()));
          fetchDashboard();
        },
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add, color: Colors.white, size: 20),
            SizedBox(width: 8),
            Text(
              "Post a Job",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _recentApplications() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(
          t(
            'recent_applications',
            fallback: "Recent Applications (${proposals.length})",
          ),
        ),
        const SizedBox(height: 12),

        SizedBox(
          height: 200,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: proposals.length, // ✅ ALL proposals
            itemBuilder: (context, index) {
              final proposal = proposals[index];
              return Padding(
                padding: EdgeInsets.only(
                  right: index < proposals.length - 1 ? 12 : 0,
                ),
                child: _buildApplicationCard(proposal),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildApplicationCard(Map<String, dynamic> proposal) {
    // Parse rating as double
    double rating = 0.0;
    try {
      rating = double.parse(proposal["avg_review"]?.toString() ?? "0");
    } catch (e) {
      rating = 0.0;
    }

    // Get profile image URL
    String profileImage =
        proposal["logo"] ??
        "https://upwrkz.com/assets/default/images/default/thumb/default-member-logo.svg";

    // Get member name
    String memberName =
        proposal["member_name"] ?? t('unknown', fallback: "Unknown");

    // Get member heading/role
    String memberRole =
        proposal["member_heading"] ?? t('freelancer', fallback: "Freelancer");
    if (memberRole.isEmpty)
      memberRole = t('freelancer', fallback: "Freelancer");

    // Get project title
    String projectTitle =
        proposal["project_title"] ?? t('project', fallback: "Project");

    // Get bid amount/rate
    String bidAmount = "";
    String amount = proposal["bid_amount"]?.toString() ?? "0";

    bool isHourly = proposal["is_hourly"] == "1";
    bool isFixed = proposal["is_fixed"] == "1";

    if (isHourly) {
      bidAmount = "\$$amount/hr";
    } else if (isFixed) {
      bidAmount = "\$$amount";
    } else {
      bidAmount = "\$$amount";
    }

    // Get review count
    String reviewCount = proposal["no_of_reviews"]?.toString() ?? "0";

    // Get success rate
    // String successRate = proposal["success_rate"]?.toString() ?? "0";

    return Container(
      width: 260,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// TOP ROW (Avatar + Rating & Price)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: Colors.grey.shade300,
                child: ClipOval(
                  child: (profileImage.isNotEmpty)
                      ? Image.network(
                          profileImage,
                          width: 44,
                          height: 44,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(
                              Icons.person,
                              size: 26,
                              color: Colors.grey,
                            );
                          },
                        )
                      : const Icon(Icons.person, size: 26, color: Colors.grey),
                ),
              ),

              const Spacer(),

              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  /// ⭐ RATING (WITH LIGHT BG)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F6), // light orange bg
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.star, size: 14, color: Colors.orange),
                        const SizedBox(width: 4),
                        Text(
                          "$rating ($reviewCount)",
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 4),

                  /// 💰 PRICE (NOW BELOW RATING)
                  Text(
                    bidAmount,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 4),

          /// NAME
          Text(
            memberName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),

          const SizedBox(height: 1),

          /// ROLE
          Text(
            memberRole,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14, color: Colors.black54),
          ),

          /// PROJECT TITLE
          const SizedBox(height: 4),
          Text(
            projectTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF64BE43),
            ),
          ),

          const SizedBox(height: 18),

          /// VIEW APPLICATION BUTTON
          Container(
            height: 38,
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.green),
            ),
            alignment: Alignment.center,
            child: InkWell(
              borderRadius: BorderRadius.circular(30),
              onTap: () async {
                String bidId = proposal["bid_id"]?.toString() ?? "";

                debugPrint("🟢 Bid ID: $bidId");
                await Navigator.push(
                  context,
                  smoothRoute(ApplicationDetailsScreen(bidId: bidId)),
                );
                fetchDashboard();
              },
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.visibility_outlined,
                    size: 18,
                    color: Color(0xFF64BE43),
                  ),
                  SizedBox(width: 8),
                  Text(
                    "View Application",
                    style: TextStyle(
                      color: Color(0xFF64BE43),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class EmployerContractCard extends StatelessWidget {
  final String title;
  final String budget;
  final String date;

  // final String approvalStatus;
  // final Color approvalBg;
  // final Color approvalText;

  final String progressStatus;
  final Color progressBg;
  final Color progressText;

  final VoidCallback? onTap;

  const EmployerContractCard({
    super.key,
    required this.title,
    required this.budget,
    required this.date,
    // required this.approvalStatus,
    // required this.approvalBg,
    // required this.approvalText,
    required this.progressStatus,
    required this.progressBg,
    required this.progressText,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 13),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              blurRadius: 6,
              color: Colors.black.withValues(alpha: 0.06),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// TITLE
            Row(
              children: [
                /// TITLE (Now safe)
                Expanded(
                  child: Text(
                    title, // use your dynamic title
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),

                /// STATUS CHIP
                _statusChip(progressStatus, progressBg, progressText),
              ],
            ),

            const SizedBox(height: 8),

            /// BUDGET + DATE
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  date,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 15, color: Colors.black54),
                ),
                Text(
                  budget,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusChip(String label, Color bg, Color text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: text,
        ),
      ),
    );
  }
}
