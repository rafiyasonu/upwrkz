import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:country_flags/country_flags.dart';
import 'package:intl/intl.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/Utils/auth_user.dart';
import 'package:upwrkz/core/session/session.dart';
import 'package:upwrkz/core/widgets/bottom_navigation/nav_item.dart';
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

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    fetchProfileDetails();
    fetchReviews();
  }

  Future<void> fetchProfileDetails() async {
    final response = await authUser.callApi(
      method: "GET",
      api: "/user/details",
      extraQuery: {
        "member_id": widget.memberId,
        "profile_id": widget.profileId,
        "originatesoft_lang": "en",
      },
    );

    if (response != null && response["status"] == 1) {
      final data = response["response"]["data"];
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

        if (!isAvailable && until != null) {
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
      debugPrint("❌ Failed to load public profile");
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

  Widget _reviewItem(
      String name,
      DateTime datetime,
      int rating,
      String text, {
        String? avatar,
      }) {
    final dateStr = DateFormat('d MMM yyyy').format(datetime);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 16,
          backgroundImage: avatar != null && avatar.isNotEmpty
              ? NetworkImage(avatar)
              : null,
          child: avatar == null || avatar.isEmpty
              ? const Icon(Icons.person, size: 16)
              : null,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    dateStr,
                    style: const TextStyle(color: Colors.black45, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: List.generate(
                  5,
                      (i) => Icon(
                    i < rating ? Icons.star : Icons.star_border,
                    size: 14,
                    color: Colors.amber,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                text,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13),
              ),
            ],
          ),
        ),
      ],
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
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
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

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context).size;

    if (isLoading) {
      return Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          child: Column(
            children: [
              // Header with Back Button
              Padding(
                padding: const EdgeInsets.only(bottom: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Padding(
                          padding: EdgeInsetsDirectional.fromSTEB(6, 0, 0, 0),
                          child: Icon(
                            Icons.arrow_back_ios,
                            size: 20,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                    const Text(
                      'Profile',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Container(width: 30), // Spacer for alignment
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 6),

                      // Avatar and Basic Info
                      Row(
                        children: [
                          _buildAvatar(),
                          const SizedBox(width: 12),
                          Expanded(child: _buildBasicInfo()),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // Bio/Overview Card
                      _memberOverviewCard(),

                      const SizedBox(height: 12),

                      // Stats Slider
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _statCard(
                              'Hourly Rate',
                              '\$ $hourlyRate / hr',
                              Icons.access_time_filled,
                              const Color(0xFF64BE43),
                            ),
                            const SizedBox(width: 10),
                            _statCard(
                              'Availability',
                              availabilityText,
                              Icons.hourglass_empty,
                              const Color(0xFDE47626),
                            ),
                            const SizedBox(width: 10),
                            _statCard(
                              'Total Hours',
                              totalHours,
                              Icons.hourglass_bottom,
                              const Color(0xFF02A9E5),
                            ),
                            const SizedBox(width: 10),
                            _statCard(
                              'Earned',
                              '\$ $totalEarned',
                              Icons.account_balance_wallet_outlined,
                              const Color(0xFFFFA91D),
                            ),
                            const SizedBox(width: 10),
                            _statCard(
                              'Jobs',
                              totalJobs,
                              Icons.work,
                              const Color(0xFF00DD84),
                            ),
                            const SizedBox(width: 10),
                            _statCard(
                              'Success Rate',
                              '$successRate%',
                              Icons.bar_chart,
                              const Color(0xFF4AE3DB),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 15),

                      // Tab Selector
                      _segmentedTabs(),

                      // Tab Content with fixed height
                      SizedBox(
                        height: 300, // Fixed height for tab content
                        child: TabBarView(
                          controller: _tabController,
                          children: [
                            _educationTab(),
                            _skillsTab(),
                            _experienceTab(),
                            _languageTab(),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Reviews Section
                      if (!isReviewsLoading && reviews.isNotEmpty) ...[
                        _infoCard(
                          child: Padding(
                            padding: const EdgeInsets.all(15),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Reviews',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const Divider(color: Color(0xFF818181)),
                                const SizedBox(height: 8),

                                for (final review in reviews.take(2))
                                  Column(
                                    children: [
                                      _reviewItem(
                                        review["member_name"] ?? "",
                                        DateTime.parse(review["review_date"]),
                                        double.tryParse(
                                          review["average_review"]
                                              ?.toString() ??
                                              "0",
                                        )?.round() ??
                                            0,
                                        review["review_comments"] ?? "",
                                        avatar: review["logo"],
                                      ),
                                      const Divider(color: Color(0xFFEDEDED)),
                                    ],
                                  ),

                                if (reviews.length > 2)
                                  Align(
                                    alignment: Alignment.center,
                                    child: TextButton(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => Reviews(
                                              memberId: widget.memberId,
                                            ),
                                          ),
                                        );
                                      },
                                      child: const Text('See all reviews →',
                                      style: TextStyle(
                                        color: AppColors.primary
                                      ),),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 15),
                      ],

                      // Portfolio Section
                      if (portfolios.isNotEmpty) ...[
                        const Text(
                          'Portfolio',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _portfolioSlider(),
                        const SizedBox(height: 20),
                      ],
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
      children: [
        // Green outer border
        Container(
          width: 84,
          height: 84,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.green,
          ),
          child: Center(
            child: Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
              child: ClipOval(child: _profileImageWidget()),
            ),
          ),
        ),
        // Online indicator
        Positioned(
          right: 4,
          bottom: 5,
          child: Container(
            width: 16,
            height: 16,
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
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),

        // Badges
        if (badges.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                for (final badge in badges)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Image.network(
                      badge["url"],
                      width: 18,
                      height: 18,
                      errorBuilder: (_, __, ___) => const SizedBox(),
                    ),
                  ),
              ],
            ),
          ),

        Text(
          memberInfo?["member_heading"] ?? "",
          style: const TextStyle(
            fontSize: 14,
            color: Colors.black45,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            // Country
            if (displayCountryCode != null && displayCountryCode!.isNotEmpty)
              Row(
                children: [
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
                    ),
                  ),
                ],
              ),

            if (displayCountryCode != null) const SizedBox(width: 10),

            // Rating
            Row(
              children: [
                const Icon(Icons.star, color: Colors.amber, size: 16),
                const SizedBox(width: 4),
                Text(
                  "$avgRating ($noOfReviews reviews)",
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _memberOverviewCard() {
    final overview = memberInfo?["member_overview"] ?? "";

    return _infoCard(
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Text(
          overview.isNotEmpty
              ? overview
              : "No description available",
          style: const TextStyle(
            color: Colors.black54,
            fontSize: 14,
            fontWeight: FontWeight.w400,
            height: 1.4,
          ),
        ),
      ),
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

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Container(
      width: 110,
      height: 105,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(fontSize: 12, color: Colors.black87),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: color,
            ),
          ),
        ],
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
        padding: EdgeInsets.only(top: 12),
        child: Center(
          child: Text(
            'No education information available',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        children: [
          for (final edu in educations)
            _infoCard(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          edu["education_school"] ?? "",
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(width: 8),
                        Container(height: 16, width: 1, color: Colors.grey),
                        const SizedBox(width: 8),
                        Text(
                          edu["education_degree"] ?? "",
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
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
                          "${edu["education_from_year"]} - ${edu["education_end_year"]},",
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            edu["education_area_of_study"] ?? "",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    if (edu["education_description"] != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text("${edu["education_description"]}"),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _skillsTab() {
    if (skills.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 12),
        child: Center(
          child: Text(
            'No skills information available',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        children: [
          for (final skill in skills)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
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
                  Icon(
                    Icons.check_circle,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    skill["skill_name"] ?? "",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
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
        padding: EdgeInsets.only(top: 12),
        child: Center(
          child: Text(
            'No experience information available',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        children: [
          for (final exp in experiences)
            SizedBox(
              width: double.infinity, // 👈 force full width
              child: _infoCard(
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exp["employment_title"] ?? "",
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(exp["employment_company"] ?? ""),
                      Text(
                        (exp["employment_is_working_on"].toString() == "1")
                            ? "Present"
                            : "${exp["employment_from"]} - ${exp["employment_to"]}",
                      ),
                      if (exp["country_name"] != null)
                        Row(
                          children: [
                            if (displayCountryCode != null)
                              SizedBox(
                                width: 18,
                                height: 12,
                                child: CountryFlag.fromCountryCode(
                                  displayCountryCode!.toUpperCase(),
                                ),
                              ),
                            const SizedBox(width: 5),
                            Text(
                              displayCountryName!,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      if (exp["employment_description"] != null &&
                          exp["employment_description"]
                              .toString()
                              .isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            exp["employment_description"].toString(),
                            style: const TextStyle(color: Colors.black54),
                          ),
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

  Widget _languageTab() {
    if (languages.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 12),
        child: Center(
          child: Text(
            'No language information available',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        children: [
          for (final lang in languages)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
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
                  const Icon(Icons.language, color: AppColors.primary, size: 22),
                  const SizedBox(width: 12),
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: lang["language_name"] ?? "Unknown",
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
                ],
              ),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}