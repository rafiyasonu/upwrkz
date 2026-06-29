import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:country_flags/country_flags.dart';
import 'package:intl/intl.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/localization/t.dart';
import 'package:upwrkz/Utils/auth_user.dart';
import '../../../../core/routes/smooth_route.dart';
import '../../../sidebar_menu_screens/presentation/pages/reviews.dart';

class PublicProfile extends StatefulWidget {
  final String profileId; // Profile ID to fetch
  final String memberId; // Member ID to fetch

  const PublicProfile({
    super.key,
    required this.profileId,
    required this.memberId,
  });

  @override
  State<PublicProfile> createState() => _PublicProfileState();
}

class _PublicProfileState extends State<PublicProfile>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  Map<String, dynamic>? profileData;
  Map<String, dynamic>? memberInfo;

  List<dynamic> educations = [];
  List<dynamic> experiences = [];
  List<dynamic> languages = [];
  List<dynamic> skills = [];
  List<dynamic> portfolios = [];
  List<dynamic> badges = [];
  List<dynamic> reviews = [];

  bool isLoading = true;
  bool isReviewsLoading = true;

  final AuthUser authUser = AuthUser();

  String? displayCountryCode;
  String? displayCountryName;
  String? profileImageUrl;

  String hourlyRate = "0";
  String availabilityText = "";
  String successRate = "0";
  String totalEarned = "0";
  String totalJobs = "0";
  String totalHours = "0";
  String avgRating = "0";
  String noOfReviews = "0";

  List<Map<String, String>> languageOptions = [];
  List<Map<String, String>> languageLevelOptions = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging == false) {
        setState(() {});
      }
    });
    fetchProfileDetails();
    fetchReviews();
  }

  Future<void> fetchProfileDetails() async {
    debugPrint(
      "Fetching profile for memberId: ${widget.memberId}, profileId: ${widget.profileId}",
    );
    final response = await authUser.callApi(
      method: "GET",
      api: "/user/details",
      extraQuery: {
        "member_id": widget.memberId,
        "profile_id": widget.profileId,
        "originatesoft_lang": "en",
      },
      requireAuth: false,
    );
    debugPrint("Response: $response");
    if (response != null && response["status"] == 1) {
      final data = response["response"]["data"];
      final fetchedMemberInfo = data["memberInfo"];

      debugPrint("Fetched member name: ${fetchedMemberInfo?["member_name"]}");
      setState(() {
        profileData = data;
        memberInfo = data["memberInfo"];

        // Personal Info
        displayCountryCode = memberInfo?["country_code_short"];
        displayCountryName = memberInfo?["country_name"];
        profileImageUrl = memberInfo?["logo"];

        // Stats
        hourlyRate = memberInfo?["member_hourly_rate"]?.toString() ?? "0";
        successRate = memberInfo?["success_rate"]?.toString() ?? "0";
        totalEarned = memberInfo?["total_earning"]?.toString() ?? "0";
        totalJobs = memberInfo?["total_jobs"]?.toString() ?? "0";
        totalHours = memberInfo?["total_working_hour"]?.toString() ?? "0";
        avgRating = memberInfo?["avg_rating"]?.toString() ?? "0";
        noOfReviews = memberInfo?["no_of_reviews"]?.toString() ?? "0";

        // Availability
        final perWeek = memberInfo?["available_per_week"]?.toString();
        final until = memberInfo?["not_available_until"];
        final isAvailable = memberInfo?["is_available"]?.toString() != "0";

        if (!isAvailable && until != null && until.toString().isNotEmpty) {
          availabilityText =
              "${t('offline_till', fallback: "Offline till")} ${DateFormat('dd MMM yyyy').format(DateTime.parse(until))}";
        } else {
          availabilityText = _mapAvailability(perWeek ?? "");
        }

        // Lists
        badges = memberInfo?["badges"] ?? [];
        educations = memberInfo?["education"] ?? [];
        experiences = memberInfo?["employment"] ?? [];
        skills = memberInfo?["skills"] ?? [];
        languages = memberInfo?["language"] ?? [];
        portfolios = memberInfo?["portfolio"] ?? [];

        isLoading = false;
      });
    } else {
      debugPrint("❌ Failed to load public profile. Response: $response");
      setState(() => isLoading = false);
    }
  }

  Future<void> fetchReviews() async {
    try {
      final res = await authUser.callApi(
        method: "GET",
        api: "/user/reviews",
        extraQuery: {
          "member_id": widget.memberId,
          "originatesoft_lang": "en",
          "page": "1",
        },
      );

      if (!mounted) return;

      if (res != null && res["status"] == 1) {
        setState(() {
          reviews = res["response"]["data"]["list"] ?? [];
          isReviewsLoading = false;
        });
      } else {
        setState(() => isReviewsLoading = false);
      }
    } catch (e) {
      debugPrint("❌ Reviews error: $e");
      if (mounted) setState(() => isReviewsLoading = false);
    }
  }

  String _mapAvailability(String? value) {
    if (value == null || value.isEmpty)
      return t('not_sure', fallback: "Not sure");
    switch (value.toLowerCase()) {
      case "fulltime":
        return t('more_than_30_hrs', fallback: "More than 30 hrs/week");
      case "parttime":
        return t('less_than_30_hrs', fallback: "Less than 30 hrs/week");
      case "notsure":
        return t('not_sure', fallback: "Not sure");
      default:
        return t('not_sure', fallback: "Not sure");
    }
  }

  String _resolveLanguageName(Map<String, dynamic> lang) {
    final directName = lang["language_name"];
    if (directName != null && directName.toString().trim().isNotEmpty) {
      return directName.toString();
    }
    return lang["language_name"] ?? t('unknown', fallback: "Unknown");
  }

  Widget _getSelectedTab() {
    switch (_tabController.index) {
      case 0:
        return _educationTab();
      case 1:
        return _skillsTab();
      case 2:
        return _experienceTab();
      case 3:
        return _languageTab();
      default:
        return const SizedBox();
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context).size;

    if (isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF9FAFB),
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 253, 252, 250),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Column(
            children: [
              // Header with Back Button
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.02),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.arrow_back_rounded,
                          size: 20,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                    ),
                    const SizedBox(width: 15),
                    Text(
                      t('profile', fallback: "Profile"),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF111827),
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Profile Card
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFFF1F3F5),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.02),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildAvatar(),
                              const SizedBox(width: 15),
                              Expanded(child: _buildBasicInfo()),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Earnings Summary Card
                      _earningsSummaryCard(),

                      const SizedBox(height: 14),

                      // Bio Card
                      _memberOverviewCard(),

                      const SizedBox(height: 16),

                      // Tab selector
                      _segmentedTabs(),

                      // Tab Content
                      AnimatedSize(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeInOut,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: _getSelectedTab(),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Reviews Section
                      if (!isReviewsLoading && reviews.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: _sectionTitle(
                            t('reviews_ratings', fallback: "Reviews & Ratings"),
                            onTap: reviews.length > 2
                                ? () {
                                    Navigator.push(
                                      context,
                                      smoothRoute(
                                        Reviews(memberId: widget.memberId),
                                      ),
                                    );
                                  }
                                : null,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _infoCard(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Top Rating Summary
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFFDF9),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: const Color(0xFFFDE68A),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.star_rounded,
                                        color: Colors.amber,
                                        size: 28,
                                      ),
                                      const SizedBox(width: 10),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Text(
                                                avgRating,
                                                style: const TextStyle(
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.w900,
                                                  color: Color(0xFF111827),
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                () {
                                                  final ratingVal =
                                                      double.tryParse(
                                                        avgRating,
                                                      ) ??
                                                      0.0;
                                                  if (ratingVal >= 4.5) {
                                                    return t(
                                                      'very_satisfied',
                                                      fallback:
                                                          "Very Satisfied",
                                                    );
                                                  } else if (ratingVal >= 4.0) {
                                                    return t(
                                                      'satisfied',
                                                      fallback: "Satisfied",
                                                    );
                                                  } else if (ratingVal >= 3.0) {
                                                    return t(
                                                      'average',
                                                      fallback: "Average",
                                                    );
                                                  } else if (ratingVal >= 2.0) {
                                                    return t(
                                                      'dissatisfied',
                                                      fallback: "Dissatisfied",
                                                    );
                                                  } else {
                                                    return t(
                                                      'very_dissatisfied',
                                                      fallback:
                                                          "Very Dissatisfied",
                                                    );
                                                  }
                                                }(),
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.black54,
                                                ),
                                              ),
                                              const SizedBox(width: 4),
                                              const Icon(
                                                Icons.verified_rounded,
                                                color: Colors.amber,
                                                size: 16,
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            "${t('based_on', fallback: "Based on")} $noOfReviews ${t('reviews', fallback: "reviews")}",
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: Colors.black38,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(height: 14),

                                // Reviews List
                                for (
                                  int i = 0;
                                  i < reviews.take(2).length;
                                  i++
                                ) ...[
                                  _reviewItem(
                                    reviews[i]["member_name"] ?? "",
                                    DateTime.parse(reviews[i]["review_date"]),
                                    double.tryParse(
                                          reviews[i]["average_review"]
                                                  ?.toString() ??
                                              "0",
                                        )?.round() ??
                                        0,
                                    reviews[i]["review_comments"] ?? "",
                                    avatar: reviews[i]["logo"],
                                  ),
                                  if (i != reviews.take(2).length - 1)
                                    const Divider(
                                      color: Color(0xFFF1F3F5),
                                      height: 20,
                                    ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 15),
                      ],

                      // Portfolio Section
                      if (portfolios.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: _sectionTitle(
                            t('portfolio', fallback: "Portfolio"),
                            onTap: portfolios.length > 1 ? () {} : null,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _portfolioSlider(),
                      ],

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Center(
          child: Container(
            width: 55,
            height: 55,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFE5E7EB),
            ),
            child: ClipOval(child: _profileImageWidget()),
          ),
        ),
        // Online indicator
        if (memberInfo?["is_available"]?.toString() == "1")
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              height: 12,
              width: 12,
              decoration: BoxDecoration(
                color: const Color(0xFF10B981),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ),
      ],
    );
  }

  Widget _profileImageWidget() {
    if (profileImageUrl != null &&
        profileImageUrl!.isNotEmpty &&
        !profileImageUrl!.contains("default")) {
      if (profileImageUrl!.endsWith(".svg")) {
        return SvgPicture.network(
          profileImageUrl!,
          fit: BoxFit.cover,
          placeholderBuilder: (_) => const Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primary,
            ),
          ),
        );
      }
      return Image.network(
        profileImageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) =>
            const Icon(Icons.person, size: 38, color: Colors.black26),
      );
    }
    return const Icon(Icons.person, size: 38, color: Colors.black26);
  }

  Widget _buildBasicInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          memberInfo?["member_name"] ?? "",
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w900,
            color: Color(0xFF111827),
          ),
        ),
        const SizedBox(height: 1),
        // Badges row
        // if (badges.isNotEmpty)
        //   Padding(
        //     padding: const EdgeInsets.only(bottom: 6),
        //     child: Row(
        //       children: [
        //         for (final badge in badges)
        //           Padding(
        //             padding: const EdgeInsets.only(right: 5),
        //             child: Image.network(
        //               badge["url"],
        //               width: 16,
        //               height: 16,
        //               errorBuilder: (_, __, ___) => const SizedBox(),
        //             ),
        //           ),
        //       ],
        //     ),
        //   ),
        Text(
          memberInfo?["member_heading"] ?? "",
          style: const TextStyle(
            fontSize: 13,
            color: Colors.black54,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            // Rating Chip
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star_rounded, color: Colors.amber, size: 15),
                  const SizedBox(width: 4),
                  Text(
                    "$avgRating ($noOfReviews)",
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFD97706),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Country Chip
            if (displayCountryCode != null && displayCountryCode!.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFDBEAFE)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (displayCountryCode!.length == 2)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: SizedBox(
                          width: 16,
                          height: 11,
                          child: CountryFlag.fromCountryCode(
                            displayCountryCode!.toUpperCase(),
                          ),
                        ),
                      ),
                    const SizedBox(width: 5),
                    Text(
                      displayCountryName ?? "",
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E40AF),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _earningsSummaryCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F3F5), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Total Earnings Banner
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFECFDF5), Color(0xFFD1FAE5)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFA7F3D0)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.payments_rounded,
                        color: Color(0xFF059669),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        t('total_earnings', fallback: "Total Earnings"),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF059669),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    "\$ $totalEarned",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF047857),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // 2x2 Grid of Stats
            Row(
              children: [
                Expanded(
                  child: _statGridItem(
                    icon: Icons.monetization_on_rounded,
                    value: "\$$hourlyRate",
                    label: t('hourly_rate', fallback: "Hourly Rate"),
                    color: const Color(0xFF7C3AED),
                    bgColor: const Color(0xFFFAF5FF),
                    borderColor: const Color(0xFFF3E8FF),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _statGridItem(
                    icon: Icons.verified_rounded,
                    value: "$successRate%",
                    label: t('success_rate', fallback: "Success Rate"),
                    color: const Color(0xFF2563EB),
                    bgColor: const Color(0xFFEFF6FF),
                    borderColor: const Color(0xFFDBEAFE),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _statGridItem(
                    icon: Icons.alarm_rounded,
                    value: totalHours,
                    label: t('total_hours', fallback: "Total Hours"),
                    color: const Color(0xFFD97706),
                    bgColor: const Color(0xFFFFFBEB),
                    borderColor: const Color(0xFFFEF3C7),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _statGridItem(
                    icon: Icons.assignment_turned_in_rounded,
                    value: totalJobs,
                    label: t('jobs_completed', fallback: "Jobs Completed"),
                    color: const Color(0xFFE11D48),
                    bgColor: const Color(0xFFFFF1F2),
                    borderColor: const Color(0xFFFFE4E6),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),
            const Divider(color: Color(0xFFF1F3F5), height: 1),
            const SizedBox(height: 14),

            // Availability Banner
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_today_rounded,
                    size: 16,
                    color: Colors.black45,
                  ),
                  const SizedBox(width: 8),
                  RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black87,
                      ),
                      children: [
                        TextSpan(
                          text:
                              "${t('availability', fallback: "Availability:")}  ",
                          style: const TextStyle(
                            color: Colors.black54,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextSpan(
                          text: availabilityText,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statGridItem({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
    required Color bgColor,
    required Color borderColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.black45,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F3F5), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _memberOverviewCard() {
    final overview = memberInfo?["member_overview"] ?? "";

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F3F5), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t('aboutt', fallback: "About"),
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            overview.isNotEmpty
                ? overview
                : t(
                    'no_description_available',
                    fallback: "No description available",
                  ),
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 13,
              fontWeight: FontWeight.w500,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _segmentedTabs() {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: TabBar(
          controller: _tabController,
          isScrollable: true,
          dividerColor: Colors.transparent,
          tabAlignment: TabAlignment.start,
          labelPadding: EdgeInsets.zero,
          indicator: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(10),
          ),
          labelColor: Colors.white,
          unselectedLabelColor: Colors.black54,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
          unselectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
          tabs: [
            Tab(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                child: Text(t('education', fallback: 'Education')),
              ),
            ),
            Tab(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                child: Text(t('skills', fallback: 'Skills')),
              ),
            ),
            Tab(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                child: Text(t('experiencee', fallback: 'Experience')),
              ),
            ),
            Tab(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                child: Text(t('language', fallback: 'Language')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _educationTab() {
    if (educations.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 30),
        child: Center(
          child: Text(
            t('no_education_added', fallback: 'No education added yet'),
            style: const TextStyle(
              color: Colors.black38,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        for (final edu in educations)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFF1F3F5), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.01),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Icon
                    Container(
                      height: 38,
                      width: 38,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFFEFF6FF),
                      ),
                      child: const Icon(
                        Icons.school_rounded,
                        color: Color(0xFF2563EB),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 14),
                    // Text Data
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  edu["education_school"] ?? "",
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF111827),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF3F4F6),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0xFFE5E7EB),
                                  ),
                                ),
                                child: Text(
                                  "${edu["education_from_year"]} - ${(edu["education_end_year"] == null || edu["education_end_year"].toString().isEmpty) ? t('present', fallback: "Present") : edu["education_end_year"]}",
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.black54,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                edu["education_degree"] ?? "",
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF2563EB),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (edu["education_area_of_study"] != null &&
                                  edu["education_area_of_study"]
                                      .toString()
                                      .isNotEmpty) ...[
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  child: Container(
                                    width: 4,
                                    height: 4,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF2563EB),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                                Text(
                                  edu["education_area_of_study"],
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF2563EB),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (edu["education_description"] != null &&
                    edu["education_description"].toString().isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    "${edu["education_description"]}",
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.black54,
                      height: 1.35,
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _skillsTab() {
    if (skills.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 30),
        child: Center(
          child: Text(
            t('no_skills_added', fallback: 'No skills added yet'),
            style: const TextStyle(
              color: Colors.black38,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F3F5), width: 1.5),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final skill in skills)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFDBEAFE)),
              ),
              child: Text(
                skill["skill_name"] ?? "",
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E40AF),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _experienceTab() {
    if (experiences.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 30),
        child: Center(
          child: Text(
            t('no_experience_added', fallback: 'No experience added yet'),
            style: const TextStyle(
              color: Colors.black38,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        for (final exp in experiences)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFF1F3F5), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.01),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Company Icon
                Container(
                  height: 38,
                  width: 38,
                  decoration: const BoxDecoration(
                    color: Color(0xFFECFDF5),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.work_rounded,
                    color: Color(0xFF059669),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 14),
                // Text Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              exp["employment_title"] ?? "",
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF111827),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3F4F6),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFFE5E7EB),
                              ),
                            ),
                            child: Text(
                              () {
                                final isWorkingOn =
                                    exp["employment_is_working_on"]
                                        .toString() ==
                                    "1";
                                if (isWorkingOn) {
                                  return t('present', fallback: "Present");
                                }
                                final fromVal =
                                    exp["employment_from"]?.toString() ?? "";
                                final toVal =
                                    exp["employment_to"]?.toString() ?? "";
                                final fromYear =
                                    RegExp(
                                      r'\b\d{4}\b',
                                    ).firstMatch(fromVal)?.group(0) ??
                                    fromVal;
                                final toYear =
                                    RegExp(
                                      r'\b\d{4}\b',
                                    ).firstMatch(toVal)?.group(0) ??
                                    toVal;
                                return "$fromYear - $toYear";
                              }(),
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.black54,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 0),
                      Text(
                        exp["employment_company"] ?? "",
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF059669),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (exp["country_name"] != null &&
                          exp["country_name"].toString().isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            if (exp["country_code_short"] != null &&
                                exp["country_code_short"].toString().length ==
                                    2)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(1),
                                child: SizedBox(
                                  width: 16,
                                  height: 11,
                                  child: CountryFlag.fromCountryCode(
                                    exp["country_code_short"]
                                        .toString()
                                        .toUpperCase(),
                                  ),
                                ),
                              ),
                            const SizedBox(width: 6),
                            Text(
                              exp["country_name"] ?? "",
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.black45,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _languageTab() {
    if (languages.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 30),
        child: Center(
          child: Text(
            t('no_languages_added', fallback: 'No languages added yet'),
            style: const TextStyle(
              color: Colors.black38,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        for (final lang in languages)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFF1F3F5), width: 1.5),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _resolveLanguageName(lang),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF111827),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: Text(
                    lang["language_preference_name"] ?? "",
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.black54,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _reviewItem(
    String name,
    DateTime datetime,
    int rating,
    String text, {
    String? avatar,
  }) {
    final dateStr = DateFormat('d MMM yyyy').format(datetime);
    final initials = name
        .split(' ')
        .map((e) => e.isNotEmpty ? e[0] : '')
        .take(2)
        .join()
        .toUpperCase();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar
              CircleAvatar(
                radius: 18,
                backgroundColor: const Color(0xFFEFF6FF),
                backgroundImage: avatar != null && avatar.isNotEmpty
                    ? NetworkImage(avatar)
                    : null,
                child: avatar == null || avatar.isEmpty
                    ? Text(
                        initials,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E40AF),
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              // Review Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                            color: Color(0xFF111827),
                          ),
                        ),
                        Text(
                          dateStr,
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.black38,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    // Stars
                    Row(
                      children: List.generate(
                        5,
                        (i) => Icon(
                          Icons.star_rounded,
                          size: 15,
                          color: i < rating
                              ? Colors.amber
                              : const Color(0xFFE5E7EB),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // Review Text
          Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.black87,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _portfolioCard({
    required String title,
    required String subtitle,
    required String imageUrl,
  }) {
    return Container(
      height: 160,
      width: 300,
      margin: const EdgeInsets.only(right: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        image: DecorationImage(
          image: imageUrl.isNotEmpty
              ? NetworkImage(imageUrl)
              : const AssetImage('assets/images/portfolio1.png')
                    as ImageProvider,
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: LinearGradient(
            colors: [Colors.black.withOpacity(0.45), Colors.transparent],
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _portfolioSlider() {
    return SizedBox(
      height: 180,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: portfolios.length,
        separatorBuilder: (_, __) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          final item = portfolios[index];
          return _portfolioCard(
            title: item["portfolio_title"] ?? "",
            subtitle: item["category_subchild_name"] ?? "",
            imageUrl: item["portfolio_image"]?["url"] ?? "",
          );
        },
      ),
    );
  }

  Widget _sectionTitle(String title, {VoidCallback? onTap}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF33343A),
          ),
        ),
        if (onTap != null)
          GestureDetector(
            onTap: onTap,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  t('see_all', fallback: "See All"),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 2),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 16,
                  color: AppColors.primary,
                ),
              ],
            ),
          ),
      ],
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}
