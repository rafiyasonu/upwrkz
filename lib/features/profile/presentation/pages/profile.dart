import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:country_flags/country_flags.dart';
import 'package:intl/intl.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/Utils/auth_user.dart';
import '../../../sidebar_menu_screens/presentation/pages/reviews.dart';

class PublicProfile extends StatefulWidget {
  final String profileId; // Profile ID to fetch
  final String memberId; // Member ID to fetch

  const PublicProfile({
    Key? key,
    required this.profileId,
    required this.memberId,
  }) : super(key: key);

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
    debugPrint("Fetching profile for memberId: ${widget.memberId}, profileId: ${widget.profileId}");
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
          "Offline till ${DateFormat('dd MMM yyyy').format(DateTime.parse(until))}";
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
    if (value == null || value.isEmpty) return "Not sure";
    switch (value.toLowerCase()) {
      case "fulltime":
        return "More than 30 hrs/week";
      case "parttime":
        return "Less than 30 hrs/week";
      case "notsure":
        return "Not sure";
      default:
        return "Not sure";
    }
  }

  String _resolveLanguageName(Map<String, dynamic> lang) {
    final directName = lang["language_name"];
    if (directName != null && directName.toString().trim().isNotEmpty) {
      return directName.toString();
    }
    return lang["language_name"] ?? "Unknown";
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
      return Scaffold(
        backgroundColor: const Color(0xFFF6F4F1),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF6F4F1),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          child: Column(
            children: [
              // Header with Back Button (matching EditProfile style)
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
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
                        const Text(
                          "Profile",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        //
                        // const Spacer(),
                        //
                        // /// Notification icon
                        // GestureDetector(
                        //   onTap: () {
                        //     Navigator.push(
                        //       context,
                        //       MaterialPageRoute(
                        //         builder: (context) => const NotificationScreen(),
                        //       ),
                        //     );
                        //   },
                        //   child: Stack(
                        //     clipBehavior: Clip.none,
                        //     children: [
                        //       Container(
                        //         height: 40,
                        //         width: 40,
                        //         decoration: const BoxDecoration(
                        //           shape: BoxShape.circle,
                        //           color: Color(0xFF1F5F1A), // dark green background
                        //         ),
                        //         child: const Icon(
                        //           Icons.notifications_none,
                        //           color: Colors.white,
                        //           size: 22,
                        //         ),
                        //       ),
                        //
                        //       /// Notification Dot
                        //       Positioned(
                        //         top: -2,
                        //         right: -2,
                        //         child: Container(
                        //           height: 14,
                        //           width: 14,
                        //           decoration: BoxDecoration(
                        //             color: const Color(0xFF7ED321), // light green
                        //             shape: BoxShape.circle,
                        //             border: Border.all(
                        //               color: Colors.white,
                        //               width: 2,
                        //             ),
                        //           ),
                        //         ),
                        //       ),
                        //     ],
                        //   ),
                        // )
                      ],
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Profile Card (matching EditProfile design)
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              _buildAvatar(),
                              const SizedBox(width: 15),
                              Expanded(child: _buildBasicInfo()),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Earnings Summary Card (matching EditProfile design)
                      _earningsSummaryCard(),

                      const SizedBox(height: 12),

                      // Bio Card (matching EditProfile design)
                      _memberOverviewCard(),

                      const SizedBox(height: 15),

                      // Tab selector (matching EditProfile design)
                      _segmentedTabs(),

                      // Tab Content
                      AnimatedSize(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: _getSelectedTab(),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Reviews Section (matching EditProfile design)
                      if (!isReviewsLoading && reviews.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.only(left: 5, right: 5),
                          child: _sectionTitle(
                            "Reviews & Ratings",
                            onTap: reviews.length > 2
                                ? () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => Reviews(
                                    memberId: widget.memberId,
                                  ),
                                ),
                              );
                            }
                                : null,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _infoCard(
                          child: Padding(
                            padding: const EdgeInsets.all(15),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Top Rating Summary
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 12),
                                  decoration: BoxDecoration(
                                    color: Colors.transparent,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: Colors.black12),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.star,
                                          color: Colors.orange, size: 32),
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
                                                  fontSize: 22,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              const Text(
                                                "Very Satisfied",
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  color: Colors.black54,
                                                ),
                                              ),
                                              const SizedBox(width: 4),
                                              const Icon(Icons.verified,
                                                  color: Colors.orange, size: 16)
                                            ],
                                          ),
                                          Text(
                                            "Based on $noOfReviews reviews",
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.black54,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          )
                                        ],
                                      )
                                    ],
                                  ),
                                ),

                                const SizedBox(height: 14),

                                // Reviews List
                                for (int i = 0;
                                i < reviews.take(2).length;
                                i++) ...[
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
                                    const Divider(color: Color(0xFFEDEDED)),
                                ],

                                // if (reviews.length > 2)
                                //   Align(
                                //     alignment: Alignment.centerRight,
                                //     child: TextButton(
                                //       onPressed: () {
                                //         Navigator.push(
                                //           context,
                                //           MaterialPageRoute(
                                //             builder: (_) => Reviews(
                                //               memberId: widget.memberId,
                                //             ),
                                //           ),
                                //         );
                                //       },
                                //       child: const Text(
                                //         'See all reviews →',
                                //         style: TextStyle(
                                //           color: AppColors.primary,
                                //           fontWeight: FontWeight.w600,
                                //         ),
                                //       ),
                                //     ),
                                //   ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],

                      // Portfolio Section (matching EditProfile design)
                      if (portfolios.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.only(left: 5, right: 5),
                          child: _sectionTitle(
                            "Portfolio",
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
            width: 70,
            height: 70,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
            child: ClipOval(
              child: _profileImageWidget(),
            ),
          ),
        ),
        // Online indicator (matching EditProfile's notification dot style)
        if (memberInfo?["is_available"]?.toString() == "1")
          Positioned(
            right: -2,
            bottom: 0,
            child: Container(
              height: 14,
              width: 14,
              decoration: BoxDecoration(
                color: AppColors.primary,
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
          placeholderBuilder: (_) =>
          const Center(child: CircularProgressIndicator(strokeWidth: 2)),
        );
      }
      return Image.network(
        profileImageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) =>
        const Icon(Icons.person, size: 50, color: Colors.grey),
      );
    }
    return const Icon(Icons.person, size: 50, color: Colors.grey);
  }

  Widget _buildBasicInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          memberInfo?["member_name"] ?? "",
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 1),
        // Badges row
        if (badges.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: [
                for (final badge in badges)
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Image.network(
                      badge["url"],
                      width: 16,
                      height: 16,
                      errorBuilder: (_, __, ___) => const SizedBox(),
                    ),
                  ),
              ],
            ),
          ),
        Text(
          memberInfo?["member_heading"] ?? "",
          style: const TextStyle(
            fontSize: 13,
            color: Colors.black54,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            // Rating Chip
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFF6F4F1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.star,
                    color: Colors.amber,
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    "$avgRating ($noOfReviews reviews)",
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            // Country Chip
            if (displayCountryCode != null && displayCountryCode!.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF6F4F1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (displayCountryCode!.length == 2)
                      SizedBox(
                        width: 18,
                        height: 12,
                        child: CountryFlag.fromCountryCode(
                          displayCountryCode!.toUpperCase(),
                        ),
                      ),
                    const SizedBox(width: 5),
                    Text(
                      displayCountryName ?? "",
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.black54,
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
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Total Earnings",
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              Text(
                "\$ $totalEarned",
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF64BE43),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Middle Stats
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _circleStat(
                Icons.access_time_outlined,
                "\$ $hourlyRate",
                "Hourly Rate",
              ),
              _circleStat(
                Icons.verified_outlined,
                "$successRate%",
                "Success Rate",
              ),
              _circleStat(
                Icons.hourglass_empty_outlined,
                totalHours,
                "Total Hours",
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Bottom Row - Jobs Completed
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Color(0xFFFFC107),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.trending_up,
                  size: 12,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 8),
              Row(
                children: [
                  Text(
                    totalJobs,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF64BE43),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    "Jobs Completed",
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.black87,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Availability
          RichText(
            text: TextSpan(
              style: const TextStyle(fontSize: 13, color: Colors.black87),
              children: [
                const TextSpan(
                  text: "Availability:  ",
                  style: TextStyle(
                    color: Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextSpan(
                  text: availabilityText,
                  style: const TextStyle(
                    color: Color(0xFF64BE43),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _circleStat(IconData icon, String value, String label) {
    return Column(
      children: [
        Container(
          height: 38,
          width: 38,
          decoration: const BoxDecoration(
            color: Color(0xFF64BE43),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.white, size: 22),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _infoCard({required Widget child}) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: child,
      ),
    );
  }

  Widget _memberOverviewCard() {
    final overview = memberInfo?["member_overview"] ?? "";

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "About",
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w900,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              overview.isNotEmpty ? overview : "No description available",
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 13,
                fontWeight: FontWeight.w400,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _segmentedTabs() {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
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
          unselectedLabelColor: Colors.black87,
          tabs: const [
            Tab(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                child: Text('Education'),
              ),
            ),
            Tab(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                child: Text('Skills'),
              ),
            ),
            Tab(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                child: Text('Experience'),
              ),
            ),
            Tab(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                child: Text('Language'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _educationTab() {
    if (educations.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: Text('No education added yet'),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        children: [
          for (final edu in educations)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon
                  Container(
                    height: 35,
                    width: 35,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xffEEF3FF),
                    ),
                    child: const Icon(Icons.school, color: Colors.blue),
                  ),
                  const SizedBox(width: 12),
                  // Text Data
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          edu["education_school"] ?? "",
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          edu["education_degree"] ?? "",
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black54,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.calendar_today_outlined,
                              size: 13,
                              color: Colors.black87,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              "${edu["education_from_year"]} - ${(edu["education_end_year"] == null || edu["education_end_year"].toString().isEmpty) ? "Present" : edu["education_end_year"]}",
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                        if (edu["education_area_of_study"] != null)
                          Row(
                            children: [
                              const Text(
                                "Area of study:",
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.black54,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                "${edu["education_area_of_study"]}",
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        if (edu["education_description"] != null &&
                            edu["education_description"].toString().isNotEmpty)
                          Text(
                            "${edu["education_description"]}",
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.black54,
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
    );
  }

  Widget _skillsTab() {
    if (skills.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: Text('No skills added yet'),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        children: [
          const SizedBox(height: 4),
          for (final skill in skills)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      skill["skill_name"] ?? "",
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _experienceTab() {
    if (experiences.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: Text('No experience added yet'),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        children: [
          for (final exp in experiences)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Company Icon
                  Container(
                    height: 35,
                    width: 35,
                    decoration: const BoxDecoration(
                      color: Colors.blue,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.work, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  // Text Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          exp["employment_title"] ?? "",
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          exp["employment_company"] ?? "",
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          (exp["employment_is_working_on"].toString() == "1")
                              ? "Present"
                              : "${exp["employment_from"]} - ${exp["employment_to"]}",
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 0),
                        if (exp["country_name"] != null)
                          Row(
                            children: [
                              if (exp["country_code_short"] != null &&
                                  exp["country_code_short"].toString().length == 2)
                                SizedBox(
                                  width: 18,
                                  height: 12,
                                  child: CountryFlag.fromCountryCode(
                                    exp["country_code_short"]
                                        .toString()
                                        .toUpperCase(),
                                  ),
                                ),
                              const SizedBox(width: 5),
                              Text(
                                exp["country_name"] ?? "",
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.black54,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _languageTab() {
    if (languages.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: Text('No languages added yet'),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        children: [
          for (final lang in languages)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: _resolveLanguageName(lang),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                            ),
                          ),
                          const TextSpan(
                            text: "  -  ",
                            style: TextStyle(fontSize: 15, color: Colors.grey),
                          ),
                          TextSpan(
                            text: lang["language_preference_name"] ?? "",
                            style: const TextStyle(
                              fontSize: 15,
                              color: Colors.grey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _reviewItem(
      String name,
      DateTime datetime,
      int rating,
      String text, {
        String? avatar,
      }) {
    final dateStr = DateFormat('d MMM yyyy, hh:mm a').format(datetime);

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
                backgroundImage: avatar != null && avatar.isNotEmpty
                    ? NetworkImage(avatar)
                    : null,
                child: avatar == null || avatar.isEmpty
                    ? const Icon(Icons.person, size: 18)
                    : null,
              ),
              const SizedBox(width: 10),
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
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          dateStr,
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.black45,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 0),
                    // Stars
                    Row(
                      children: List.generate(
                        5,
                            (i) => Icon(
                          i < rating ? Icons.star : Icons.star_border,
                          size: 14,
                          color: Colors.orange,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Review Text
          Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.black87,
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
            child: Container(
              height: 22,
              width: 38,
              decoration: BoxDecoration(
                color: const Color(0xFF1B5E20),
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

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}