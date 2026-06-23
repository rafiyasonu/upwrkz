import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/localization/t.dart';
import 'package:upwrkz/features/profile/presentation/pages/edit_profile.dart';
import 'package:upwrkz/features/sidebar_menu_screens/presentation/pages/notification.dart';
import 'package:upwrkz/main.dart';
import 'package:upwrkz/Utils/sidebar_state.dart';

import '../../../../Utils/auth_user.dart';
import '../../../../Utils/date_formatter.dart';
import '../../../../core/routes/smooth_route.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/cards/activity_card.dart';
import '../../../../core/widgets/cards/bid_card.dart';
import '../../../../core/widgets/cards/offer_card.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../authentication/presentation/pages/verify_profile.dart';
import '../../../job_list/data/models/job_model.dart';
import '../../../job_list/presentation/pages/job_list.dart';
import '../../../job_list/presentation/pages/milestone_submit_proposal.dart';
import '../../../job_list/presentation/pages/project_details.dart';
import '../../../project_screens_freelancer/data/models/offer_model.dart';
import '../../../project_screens_freelancer/data/models/proposal_model.dart';
import '../../../project_screens_freelancer/presentation/pages/my_contracts.dart';
import '../../../project_screens_freelancer/presentation/pages/my_offers.dart';
import '../../../contract/presentation/pages/contract_screen.dart';
import '../../../project_screens_freelancer/presentation/pages/offer_details.dart';
import '../../../project_screens_freelancer/services/offer_action_service.dart';

class FreelancerDashboard extends StatefulWidget {
  final String? contractId;
  const FreelancerDashboard({super.key, this.contractId});

  @override
  State<FreelancerDashboard> createState() => _FreelancerDashboardState();
}

class _FreelancerDashboardState extends State<FreelancerDashboard>
    with SingleTickerProviderStateMixin, RouteAware {
  int selectedIndex = 0; // Profile tab active by default
  final navItems = buildNavItems();

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  Map<String, dynamic>? dashboardData;

  bool isVerified = false;
  bool isDocSubmitted = false;
  bool isVerificationLoading = true;

  List notifications = [];
  List contracts = [];
  List bidInvites = [];
  List offerInvites = [];

  Map<String, dynamic>? stats;
  Map<String, dynamic>? wallet;

  bool isLoading = true;

  String get totalEarned => stats?["total_earning"]?.toString() ?? "0";

  String get totalJobs => stats?["total_jobs"]?.toString() ?? "0";

  String get totalHours => stats?["total_working_hour"]?.toString() ?? "0";

  String get balance => wallet?["balance"]?.toString() ?? "0.00";

  // UPDATED: Returns raw name without any processing
  String get memberName {
    try {
      if (dashboardData == null) {
        print("Dashboard data is null");
        return "User";
      }

      final rawName = dashboardData!["member_name"];
      print("Raw member name from dashboardData: '$rawName'");

      if (rawName == null || rawName.toString().isEmpty) {
        print("Member name is null or empty");
        return "User";
      }

      // Return the raw name as-is without removing " New" or any other processing
      return rawName.toString();
    } catch (e) {
      print("Error getting member name: $e");
      return "User";
    }
  }

  String get memberHeading {
    try {
      final heading = dashboardData?["member_heading"]?.toString() ?? "";
      print("Member heading: '$heading'");
      return heading;
    } catch (e) {
      return "";
    }
  }

  String get successRate => dashboardData?["success_rate"]?.toString() ?? "0";

  String get percentage =>
      dashboardData?["completeness"]["percentage"]?.toString() ?? "0";

  String get profileImage => dashboardData?["logo"]?.toString() ?? "";

  final OfferActionService _offerActionService = OfferActionService();

  Future<void> fetchVerificationStatus() async {
    try {
      final res = await AuthUser().callApi(
        method: "GET",
        api: "/user/profile_verification",
        extraQuery: {"member_id": "1", "originatesoft_lang": "en"},
      );

      if (res["status"] == 1) {
        final data = res["response"]["data"];

        final isDocVerified = data["is_doc_verified"];
        final lastApplication = data["last_application"];

        setState(() {
          isVerified = isDocVerified?.toString() == "1";

          /// 🔥 CORE LOGIC
          if (isDocVerified == null && lastApplication == null) {
            isDocSubmitted = false; // show button
          } else if (isDocVerified == null && lastApplication != null) {
            isDocSubmitted = true; // show "under process"
          } else {
            isDocSubmitted = false; // verified → show nothing
          }

          isVerificationLoading = false;
        });
      } else {
        setState(() => isVerificationLoading = false);
      }
    } catch (e) {
      print("Verification API error: $e");
      setState(() => isVerificationLoading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    fetchDashboard();
    fetchVerificationStatus(); // ✅ ADD THIS
    dashboardRefreshNotifier.addListener(_onGlobalRefresh);
  }

  void _onGlobalRefresh() {
    debugPrint(
      "🔄 FREELANCER_DASHBOARD: _onGlobalRefresh called! mounted: $mounted, Current value: ${dashboardRefreshNotifier.value}",
    );
    if (mounted) {
      setState(() {
        isLoading = true;
        isVerificationLoading = true;
      });
      fetchDashboard();
      fetchVerificationStatus();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context)!);
  }

  @override
  void dispose() {
    debugPrint(
      "🔄 FREELANCER_DASHBOARD: dispose called! Unregistering listener.",
    );
    dashboardRefreshNotifier.removeListener(_onGlobalRefresh);
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    setState(() {
      isLoading = true;
      isVerificationLoading = true;
    });
    fetchDashboard();
    fetchVerificationStatus();
  }

  Future<void> fetchDashboard() async {
    try {
      print("Fetching dashboard...");
      final res = await AuthUser().callApi(method: "GET", api: "/dashboard");

      print("API Response status: ${res["status"]}");
      print("Full API Response: $res");

      if (!mounted) return;

      if (res["status"] == 1) {
        final data = res["response"];
        print("Response data: $data");
        print("Member name from response: ${data["member_name"]}");
        print("Member heading from response: ${data["member_heading"]}");

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(
          'member_data',
          jsonEncode(res), // ✅ SAVE FULL RESPONSE
        );

        setState(() {
          dashboardData = data;
          print("Dashboard data set in state: $dashboardData");
          print("Member name in state: ${data["member_name"]}");

          notifications = List<Map<String, dynamic>>.from(
            data["notification_list"] ?? [],
          );

          contracts = List<Map<String, dynamic>>.from(
            data["contract_list"] ?? [],
          );

          bidInvites = List<Map<String, dynamic>>.from(
            data["bid_invitation_list"] ?? [],
          );

          offerInvites = List<Map<String, dynamic>>.from(
            data["offer_invitation_list"] ?? [],
          );

          stats = data["stat"];
          wallet = data["member_wallet"];

          isLoading = false;
        });
      } else {
        print("API returned status != 1: ${res["status"]}");
        setState(() => isLoading = false);
      }
    } catch (e) {
      print("Error fetching dashboard: $e");
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    print(
      "Building FreelancerDashboard, memberName: $memberName, isLoading: $isLoading",
    );

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.backgroundColor, // Match header color
      drawer: const Sidebar(),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() {
            isLoading = true;
            isVerificationLoading = true;
          });
          fetchDashboard();
          fetchVerificationStatus();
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
                        Navigator.push(
                          context,
                          slideLeftToRightRoute(const Sidebar()),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.20),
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
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  "${t('hi', fallback: 'Hi')}, $memberName",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 0),
                              const Text("👋", style: TextStyle(fontSize: 16)),
                              const SizedBox(width: 5),
                            ],
                          ),
                          const SizedBox(height: 1),
                          Text(
                            t(
                              'good_morningg',
                              fallback: "Good to see you back!",
                            ),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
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
                          smoothRoute(const NotificationScreen()),
                        );
                        fetchDashboard();
                      },
                      child: Stack(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.20),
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
                    await Navigator.push(context, smoothRoute(const JobList()));
                    fetchDashboard();
                  },
                  child: Container(
                    height: 46,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.20),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.search, color: Colors.white70),
                        SizedBox(width: 10),
                        Text(
                          t('search_jobs', fallback: "Search Jobs..."),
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

                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    children: [
                      // Top row with profile image, name, and edit button
                      Row(
                        children: [
                          // Profile Image with Progress
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                height: 45,
                                width: 45,
                                child: CircularProgressIndicator(
                                  value:
                                      (double.tryParse(percentage) ?? 0) / 100,
                                  strokeWidth: 6,
                                  backgroundColor: const Color(0xFFC7FFB2),
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                        Color(0xFF64BE43),
                                      ),
                                ),
                              ),
                              CircleAvatar(
                                radius: 22,
                                backgroundColor: Colors.grey.shade200,
                                backgroundImage: profileImage.isNotEmpty
                                    ? NetworkImage(profileImage)
                                    : null,
                                child: profileImage.isEmpty
                                    ? const Icon(
                                        Icons.person,
                                        size: 24,
                                        color: Colors.grey,
                                      )
                                    : null,
                              ),
                            ],
                          ),

                          const SizedBox(width: 10),

                          // Name and Heading
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        memberName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFC7FFB2),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        "$percentage%",
                                        style: const TextStyle(
                                          color: Colors.green,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  memberHeading,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.black54,
                                    fontSize: 13,
                                  ),
                                ),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.wallet_outlined,
                                      color: Colors.green,
                                      size: 20,
                                    ),
                                    SizedBox(width: 5),
                                    Text(
                                      balance,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.green,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          // Edit Button
                          GestureDetector(
                            onTap: () async {
                              await Navigator.push(
                                context,
                                smoothRoute(const EditProfile()),
                              );
                              fetchDashboard();
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.green.shade100,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.edit,
                                size: 19,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),

                      if (isVerificationLoading)
                        const SizedBox()
                      else if (isVerified)
                        const SizedBox()
                      else if (isDocSubmitted)
                        Padding(
                          padding: const EdgeInsetsGeometry.fromSTEB(
                            0,
                            10,
                            0,
                            0,
                          ),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.orange.shade50,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.access_time,
                                  color: Colors.orange,
                                  size: 18,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  t(
                                    'verification_under_process',
                                    fallback: "Verification is under process",
                                  ),
                                  style: TextStyle(
                                    color: Colors.orange,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        GestureDetector(
                          onTap: () async {
                            await Navigator.push(
                              context,
                              smoothRoute(const VerifyProfile()),
                            );
                            fetchDashboard();
                            fetchVerificationStatus();
                          },
                          child: Padding(
                            padding: const EdgeInsetsGeometry.fromSTEB(
                              0,
                              10,
                              0,
                              0,
                            ),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF833AB4),
                                    Color(0xFFFD1D1D),
                                    Color(0xFFFCB045),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.verified_user,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    t(
                                      'verify_your_profile',
                                      fallback: "Verify your Profile",
                                    ),
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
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

          // Body Section - White with rounded top corners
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
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 0,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 20),
                            _statsGrid(),

                            const SizedBox(height: 15),

                            if (offerInvites.isNotEmpty) ...[
                              _sectionTitle(
                                t(
                                  'invitation_for_offer',
                                  fallback: "Invitation for offer",
                                ),
                                showNew: true,
                                onTap: () async {
                                  await Navigator.push(
                                    context,
                                    smoothRoute(const MyOffers()),
                                  );
                                  fetchDashboard();
                                },
                              ),
                              const SizedBox(height: 12),

                              // Horizontal slider for offers
                              SizedBox(
                                height: 165,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: offerInvites.length,
                                  itemBuilder: (context, index) {
                                    final o = offerInvites[index];
                                    final offerModel = OfferModel.fromJson(o);

                                    final String status =
                                        o["contract_status"]?.toString() ?? "0";

                                    final String? clientName =
                                        o["owner"]?["member_name"] ??
                                        o["client_name"] ??
                                        o["owner_name"] ??
                                        o["member_name"];

                                    final String? clientAvatar =
                                        o["owner"]?["member_avatar"] ??
                                        o["owner"]?["avatar"] ??
                                        o["client_logo"] ??
                                        o["logo"] ??
                                        o["member_avatar"];

                                    final ribbonColors = [
                                      const Color(0xFF1976D2), // Blue
                                      const Color(0xFFFD8C00), // Orange
                                      const Color(0xFF64BE43), // Green
                                      const Color(0xFF7B1FA2), // Purple
                                    ];
                                    final Color ribbonColor =
                                        ribbonColors[index %
                                            ribbonColors.length];

                                    return Container(
                                      width: 240,
                                      margin: const EdgeInsets.only(right: 13),
                                      child: InkWell(
                                        onTap: () async {
                                          await Navigator.push(
                                            context,
                                            smoothRoute(
                                              OfferDetails(offer: offerModel),
                                            ),
                                          );
                                          fetchDashboard();
                                        },
                                        child: OfferCard(
                                          title:
                                              o["project_title"] ??
                                              t('project', fallback: "Project"),
                                          contractAmount: o["is_hourly"] == "1"
                                              ? "\$${o["contract_amount"] ?? '0'}/hr"
                                              : "\$${o["contract_amount"] ?? '0'}",
                                          date: DateFormatter.formatDateTime(
                                            o["contract_date"],
                                          ),
                                          status: _statusText(status),
                                          statusBg: _statusBg(status),
                                          statusColor: _statusColor(status),
                                          clientName: clientName,
                                          clientAvatar: clientAvatar,
                                          ribbonColor: ribbonColor,
                                          onAccept: () async {
                                            final success =
                                                await _offerActionService
                                                    .acceptOffer(
                                                      offerId:
                                                          offerModel.offerId,
                                                    );

                                            if (success) {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    t(
                                                      'offer_accepted_success',
                                                      fallback:
                                                          "Offer accepted successfully 🎉",
                                                    ),
                                                  ),
                                                ),
                                              );
                                              fetchDashboard();
                                            }
                                          },
                                          onReject: () async {
                                            final success =
                                                await _offerActionService
                                                    .rejectOffer(
                                                      offerId:
                                                          offerModel.offerId,
                                                    );

                                            if (success) {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    t(
                                                      'offer_rejected_success',
                                                      fallback:
                                                          "Offer rejected successfully",
                                                    ),
                                                  ),
                                                ),
                                              );
                                              fetchDashboard();
                                            }
                                          },
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 15),
                            ],

                            if (bidInvites.isNotEmpty) ...[
                              _sectionTitle(
                                t(
                                  'invitation_for_bids',
                                  fallback: "Invitation for bids",
                                ),
                                // onTap: () {
                                //   Navigator.push(
                                //     context,
                                //     MaterialPageRoute(
                                //       builder: (_) => const BidList(),
                                //     ),
                                //   );
                                // },
                              ),
                              const SizedBox(height: 12),

                              SizedBox(
                                height: 196,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: bidInvites.length,
                                  itemBuilder: (context, index) {
                                    final b = bidInvites[index];

                                    final bidId = b["bid_id"];
                                    final hasBid =
                                        bidId != null &&
                                        bidId.toString().isNotEmpty &&
                                        bidId.toString() != "0";

                                    final String displayBudget =
                                        b["is_hourly"] == "1"
                                        ? "\$${b["budget"] ?? '0'}/hr"
                                        : "\$${b["budget"] ?? '0'}";

                                    final themeColors = [
                                      {
                                        "color": const Color(0xFF1976D2),
                                        "bg": const Color(0xFFE3F2FD),
                                      }, // Blue
                                      {
                                        "color": const Color.fromARGB(
                                          255,
                                          255,
                                          29,
                                          255,
                                        ),
                                        "bg": const Color.fromARGB(
                                          255,
                                          250,
                                          205,
                                          249,
                                        ),
                                      }, // Yellow
                                      {
                                        "color": const Color(0xFF64BE43),
                                        "bg": const Color(0xFFD7EECE),
                                      }, // Green
                                      {
                                        "color": const Color(0xFF7B1FA2),
                                        "bg": const Color(0xFFF3E5F5),
                                      }, // Purple
                                    ];
                                    final theme =
                                        themeColors[index % themeColors.length];

                                    return Padding(
                                      padding: const EdgeInsets.only(right: 13),
                                      child: SizedBox(
                                        width:
                                            MediaQuery.of(context).size.width *
                                            0.79,
                                        child: BidCard(
                                          title: b["project_title"] ?? "",
                                          posted: yearsAgoFromDate(
                                            b["project_posted_date"] ?? "",
                                          ),
                                          date: DateFormatter.formatDateTime(
                                            b["invite_date"],
                                          ),
                                          tag1: b["is_hourly"] == "1"
                                              ? t('hourly', fallback: "Hourly")
                                              : b["is_fixed"] == "1"
                                              ? t('fixed', fallback: "Fixed")
                                              : "",
                                          tag1Bg: const Color(0xFFFDE6BF),
                                          tag1Color: const Color(0xFFFFA91D),
                                          tag2: hasBid
                                              ? t(
                                                  'already_bid',
                                                  fallback: "Already Bid",
                                                )
                                              : t(
                                                  'pending',
                                                  fallback: "Pending",
                                                ),
                                          tag2Bg: theme["bg"]!,
                                          tag2Color: theme["color"]!,
                                          hasSubmittedProposal: hasBid,
                                          budget: displayBudget,
                                          category:
                                              b["project_type_name"] ??
                                              b["experience_level_name"] ??
                                              "General",
                                          bidsCount:
                                              b["total_proposal"]?.toString() ??
                                              "0",
                                          onTap: () async {
                                            final proposal =
                                                ProposalModel.fromJson(b);
                                            final job = JobModel.fromProposal(
                                              proposal,
                                            );

                                            await Navigator.push(
                                              context,
                                              smoothRoute(JobDetails(job: job)),
                                            );
                                            fetchDashboard();
                                          },
                                          onSendProposal: () async {
                                            final projectId =
                                                b["project_id"]?.toString() ??
                                                "";
                                            final isHourly =
                                                b["is_hourly"]?.toString() ==
                                                "1";

                                            await Navigator.push(
                                              context,
                                              smoothRoute(
                                                SendProposal(
                                                  projectId: projectId,
                                                  isHourly: isHourly,
                                                ),
                                              ),
                                            );
                                            fetchDashboard();
                                          },
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 15),
                            ],

                            if (contracts.isNotEmpty) ...[
                              _sectionTitle(
                                t(
                                  'recent_contracts',
                                  fallback: "Recent Contracts",
                                ),
                                onTap: () async {
                                  await Navigator.push(
                                    context,
                                    smoothRoute(
                                      MyContracts(
                                        contractId: widget.contractId,
                                      ),
                                    ),
                                  );
                                  fetchDashboard();
                                },
                              ),
                              const SizedBox(height: 12),

                              ...contracts.take(3).toList().asMap().entries.map(
                                (entry) {
                                  final index = entry.key;
                                  final c = entry.value;
                                  final bool completed =
                                      c["is_contract_ended"] == "1";

                                  final contractThemes = [
                                    {
                                      "icon": Icons.desktop_windows,
                                      "bg": const Color.fromARGB(
                                        255,
                                        133,
                                        41,
                                        22,
                                      ),
                                    },
                                    {
                                      "icon": Icons.code,
                                      "bg": const Color(0xFF1565C0),
                                    },
                                    {
                                      "icon": Icons.brush,
                                      "bg": const Color(0xFF6A1B9A),
                                    },
                                    {
                                      "icon": Icons.analytics,
                                      "bg": const Color(0xFFE65100),
                                    },
                                  ];
                                  final theme =
                                      contractThemes[index %
                                          contractThemes.length];

                                  return FreelancerContractCard(
                                    title: c["contract_title"] ?? "",
                                    budget: "\$${c["contract_amount"]}",
                                    date: DateFormatter.formatDateTime(
                                      c["contract_date"],
                                    ),
                                    progressStatus: completed
                                        ? t('completed', fallback: "Completed")
                                        : t(
                                            'in_process',
                                            fallback: "In Process",
                                          ),
                                    progressBg: completed
                                        ? const Color(0xFFBDE9F8)
                                        : const Color(0xFFD7EECE),
                                    progressText: completed
                                        ? const Color(0xFF02A9E5)
                                        : const Color(0xFF64BE43),
                                    icon: theme["icon"] as IconData,
                                    iconBg: theme["bg"] as Color,
                                    onTap: () async {
                                      await Navigator.push(
                                        context,
                                        smoothRoute(
                                          MilestoneContract(
                                            isHourly:
                                                c["is_hourly"] ==
                                                "1", // ✅ correct source
                                            contractId:
                                                c["contract_id"]?.toString() ??
                                                "", // ✅ correct ID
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
                                },
                              ),
                              const SizedBox(height: 0),
                            ],

                            if (notifications.isNotEmpty) ...[
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    t(
                                      'activity_feed',
                                      fallback: "Activity Feed",
                                    ),
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF33343A),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () async {
                                      await Navigator.push(
                                        context,
                                        smoothRoute(const NotificationScreen()),
                                      );
                                      fetchDashboard();
                                    },
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          t('view_all', fallback: "View all"),
                                          style: const TextStyle(
                                            color: Color(0xFF1B5E20),
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        const Icon(
                                          Icons.chevron_right,
                                          color: Color(0xFF1B5E20),
                                          size: 16,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.04),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                  horizontal: 12,
                                ),
                                child: _buildActivityTimeline(
                                  notifications.take(3).toList(),
                                ),
                              ),
                              const SizedBox(height: 40),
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

  // ---------------------------
  // COMPONENTS
  // ---------------------------

  Widget _statsGrid() {
    if (stats == null) return const SizedBox();

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final items = [
            _statItem(
              title: t('totall', fallback: "Total"),
              value: totalJobs,
              subtitle: t('jobss', fallback: "Jobs"),
              icon: Icons.shopping_bag_outlined,
              iconColor: const Color(0xFF2E7D32),
              bgColor: const Color(0xFFEFFDF4),
            ),
            _statItem(
              title: t('totall', fallback: "Total"),
              value: "\$$totalEarned",
              subtitle: t('earnings', fallback: "Earnings"),
              icon: Icons.monetization_on_outlined,
              iconColor: const Color(0xFF6A1B9A),
              bgColor: const Color(0xFFF3E5F5),
            ),
            _statItem(
              title: t('totall', fallback: "Total"),
              value: stats?["total_offer"]?.toString() ?? "0",
              subtitle: t('offerss', fallback: "Offers"),
              icon: Icons.assignment_outlined,
              iconColor: const Color(0xFFE65100),
              bgColor: const Color(0xFFFFF3E0),
            ),
            _statItem(
              title: t('totall', fallback: "Total"),
              value: totalHours,
              subtitle: t('workingg', fallback: "Working Hours"),
              icon: Icons.access_time_rounded,
              iconColor: const Color(0xFF1565C0),
              bgColor: const Color(0xFFE3F2FD),
            ),
          ];

          // If screen is wide enough to display all comfortably without scrolling (e.g. tablet or landscape)
          final bool canFitAll = constraints.maxWidth >= 540;

          if (canFitAll) {
            return IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(child: items[0]),
                  _verticalDivider(),
                  Expanded(child: items[1]),
                  _verticalDivider(),
                  Expanded(child: items[2]),
                  _verticalDivider(),
                  Expanded(child: items[3]),
                ],
              ),
            );
          } else {
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    SizedBox(width: 120, child: items[0]),
                    _verticalDivider(),
                    const SizedBox(width: 10),
                    SizedBox(width: 120, child: items[1]),
                    _verticalDivider(),
                    const SizedBox(width: 10),
                    SizedBox(width: 120, child: items[2]),
                    _verticalDivider(),
                    const SizedBox(width: 10),
                    SizedBox(width: 120, child: items[3]),
                  ],
                ),
              ),
            );
          }
        },
      ),
    );
  }

  Widget _verticalDivider() {
    return Container(width: 1, height: 35, color: Colors.grey.shade200);
  }

  Widget _statItem({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Circular Icon
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 8),
          // Text details
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF94A3B8),
                    fontWeight: FontWeight.w400,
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
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  t('view_all', fallback: "View all"),
                  style: const TextStyle(
                    color: Color(0xFF1B5E20),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.chevron_right,
                  color: Color(0xFF1B5E20),
                  size: 16,
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildActivityTimeline(List items) {
    return Column(
      children: List.generate(items.length, (index) {
        final item = items[index];
        final bool isFirst = index == 0;
        final bool isLast = index == items.length - 1;
        final String notificationText = item["notification"] ?? "";
        final String timeAgoText = item["time_ago"] ?? "";

        final style = _getNotificationStyle(notificationText);

        final themeColors = [
          {
            "color": const Color(0xFF1976D2),
            "bg": const Color(0xFFE3F2FD),
          }, // Blue
          {
            "color": const Color(0xFFFFA91D),
            "bg": const Color(0xFFFDE6BF),
          }, // Yellow
          {
            "color": const Color(0xFF64BE43),
            "bg": const Color(0xFFD7EECE),
          }, // Green
          {
            "color": const Color(0xFF7B1FA2),
            "bg": const Color(0xFFF3E5F5),
          }, // Purple
        ];
        final theme = themeColors[index % themeColors.length];

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Timeline vertical dashed line and grey dot
              SizedBox(
                width: 16,
                child: Column(
                  children: [
                    if (!isFirst)
                      Expanded(
                        child: CustomPaint(
                          size: const Size(1, double.infinity),
                          painter: DashedLinePainter(),
                        ),
                      )
                    else
                      const SizedBox(height: 16),
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        shape: BoxShape.circle,
                      ),
                    ),
                    if (!isLast)
                      Expanded(
                        child: CustomPaint(
                          size: const Size(1, double.infinity),
                          painter: DashedLinePainter(),
                        ),
                      )
                    else
                      const SizedBox(height: 16),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              // Solid circle with white icon
              Center(
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: theme["bg"] as Color,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    style["icon"] as IconData,
                    color: theme["color"] as Color,
                    size: 14,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Message text
              Expanded(
                child: Center(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Text(
                            notificationText,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        timeAgoText,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Map<String, dynamic> _getNotificationStyle(String title) {
    final lowerTitle = title.toLowerCase();
    if (lowerTitle.contains("offer")) {
      return {
        "color": const Color(0xFF1B5E20), // Solid green like screenshot
        "icon": Icons.description_outlined,
      };
    } else if (lowerTitle.contains("contract") ||
        lowerTitle.contains("ended")) {
      return {
        "color": const Color(0xFF1976D2), // Solid blue
        "icon": Icons.business_center_outlined,
      };
    } else if (lowerTitle.contains("submission") ||
        lowerTitle.contains("accepted")) {
      return {
        "color": const Color(0xFF7B1FA2), // Solid purple
        "icon": Icons.check_circle_outline,
      };
    } else if (lowerTitle.contains("payment") ||
        lowerTitle.contains("received") ||
        lowerTitle.contains("\$")) {
      return {
        "color": const Color(0xFFE65100), // Solid orange
        "icon": Icons.monetization_on_outlined,
      };
    } else if (lowerTitle.contains("message")) {
      return {
        "color": const Color(0xFF616161), // Solid grey
        "icon": Icons.chat_bubble_outline,
      };
    } else {
      return {
        "color": const Color(0xFF616161),
        "icon": Icons.notifications_none,
      };
    }
  }
}

class FreelancerContractCard extends StatelessWidget {
  final String title;
  final String budget;
  final String date;

  final String progressStatus;
  final Color progressBg;
  final Color progressText;
  final IconData icon;
  final Color iconBg;
  final VoidCallback? onTap;

  const FreelancerContractCard({
    super.key,
    required this.title,
    required this.budget,
    required this.date,
    required this.progressStatus,
    required this.progressBg,
    required this.progressText,
    required this.icon,
    required this.iconBg,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 13),
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              blurRadius: 10,
              color: Colors.black.withOpacity(0.04),
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Left Section: Dynamic Icon & Background
              Container(
                width: 35,
                height: 35,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Icon(icon, color: Colors.white, size: 21),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "Started: $date",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              // Vertical Divider
              Container(
                width: 1,
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                color: Colors.grey.shade200,
              ),
              // Right Section: Budget + Status Badge + Chevron Right
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    budget,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 4),
                  _chip(progressStatus, progressBg, progressText),
                ],
              ),
              const SizedBox(width: 10),
              const Icon(Icons.chevron_right, color: Colors.black54, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(String label, Color bg, Color text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: text,
        ),
      ),
    );
  }
}

String yearsAgoFromDate(String dateString) {
  if (dateString.isEmpty) return "";

  final postedDate = DateTime.parse(dateString);
  final now = DateTime.now();

  int years = now.year - postedDate.year;

  // Adjust if the anniversary hasn't occurred yet this year
  if ((now.month == postedDate.month && now.day < postedDate.day)) {
    years--;
  }

  if (years <= 0) return "Posted less than a year ago";
  if (years == 1) return "Posted about 1 year ago";

  return "Posted about $years years ago";
}

String _statusText(String status) {
  switch (status) {
    case "1":
      return t('approved', fallback: "Approved");
    case "2":
      return t('rejected', fallback: "Rejected");
    case "0":
    default:
      return t('pending', fallback: "Pending");
  }
}

Color _statusBg(String status) {
  switch (status) {
    case "1":
      return const Color(0xFFD7EECE);
    case "2":
      return const Color(0xFFF8D7DA);
    case "0":
    default:
      return const Color(0xFFFFF7E0);
  }
}

Color _statusColor(String status) {
  switch (status) {
    case "1":
      return const Color(0xFF64BE43);
    case "2":
      return const Color(0xFFD32F2F);
    case "0":
    default:
      return const Color(0xFFFFA91D);
  }
}

class DashedLinePainter extends CustomPainter {
  final Color color;
  final double dashHeight;
  final double dashGap;
  final double strokeWidth;

  DashedLinePainter({
    this.color = const Color(0xFFCCCCCC),
    this.dashHeight = 4,
    this.dashGap = 3,
    this.strokeWidth = 1,
  });

  @override
  void paint(Canvas canvas, Size size) {
    double startY = 0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    while (startY < size.height) {
      canvas.drawLine(
        Offset(size.width / 2, startY),
        Offset(size.width / 2, startY + dashHeight),
        paint,
      );
      startY += dashHeight + dashGap;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
