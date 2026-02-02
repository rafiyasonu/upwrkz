import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/features/sidebar_menu_screens/presentation/pages/notification.dart';

import '../../../../Utils/auth_user.dart';
import '../../../../core/session/session.dart';
import '../../../../core/widgets/bottom_sheets/add_education_sheet.dart';
import '../../../../core/widgets/bottom_sheets/add_experience_sheet.dart';
import '../../../../core/widgets/bottom_sheets/add_language_sheet.dart';
import '../../../../core/widgets/bottom_sheets/add_skill_sheet.dart';
import '../../../../core/widgets/bottom_sheets/edit_about_sheet.dart';
import '../../../../core/widgets/bottom_sheets/edit_basic_info_sheet.dart';
import '../../../../core/widgets/bottom_sheets/edit_education_sheet.dart';
import '../../../../core/widgets/bottom_sheets/edit_experience_sheet.dart';
import '../../../../core/widgets/bottom_navigation/bottom_navigation bar.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../sidebar_menu_screens/presentation/pages/reviews.dart';

class EditProfile extends StatefulWidget {
  const EditProfile({Key? key}) : super(key: key);

  @override
  State<EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfile>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final String imagePath =
      'assets/images/profileimg.png'; // <-- uploaded file path
  int _selectedNavIndex = 3; // Profile tab is typically index 3
  int selectedIndex = 0; // Profile tab active by default

  List<dynamic> portfolios = [];

  Map<String, dynamic>? profileData;
  Map<String, dynamic>? memberInfo;

  List<dynamic> educations = [];
  List<dynamic> experiences = [];
  List<dynamic> languages = [];
  List<dynamic> skills = [];

  bool isLoading = true;

  final AuthUser authUser = AuthUser();

  String? displayCountryCode;
  String? displayCountryName;
  String? profileImageUrl;

  String hourlyRate = "0";
  String availabilityText = "";

  String get totalEarned => memberInfo?["total_earning"]?.toString() ?? "0";

  String get totalJobs => memberInfo?["total_jobs"]?.toString() ?? "0";

  String get totalHours => memberInfo?["total_working_hour"]?.toString() ?? "0";

  String get successRate => memberInfo?["success_rate"]?.toString() ?? "0";

  List<dynamic> reviews = [];
  bool isReviewsLoading = true;

  final Set<String> _deletedEducationIds = {};

  List<Map<String, String>> languageOptions = [];
  List<Map<String, String>> languageLevelOptions = [];

  String? selectedLanguageName;
  String? selectedLanguageId;
  String? selectedLanguageLevelName;
  String? selectedLanguageLevelId;

  File? _pickedProfileImage;
  bool _isUploadingImage = false;

  final ImagePicker _picker = ImagePicker();
  String? profileCountryCode; // ✅ backend value like IND

  Future<File?> _pickImage(ImageSource source) async {
    final XFile? file = await _picker.pickImage(
      source: source,
      imageQuality: 90,
    );
    if (file == null) return null;
    return File(file.path);
  }

  Future<File?> _cropImage(File image) async {
    final cropped = await ImageCropper().cropImage(
      sourcePath: image.path,
      aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
      compressQuality: 90,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Crop Photo',
          toolbarColor: AppColors.primary,
          toolbarWidgetColor: Colors.white,
          lockAspectRatio: true,
        ),
        IOSUiSettings(
          title: 'Crop Photo',
          aspectRatioLockEnabled: true,
        ),
      ],
    );

    if (cropped == null) return null;
    return File(cropped.path);
  }

  Future<String> _fileToBase64(File file) async {
    final bytes = await file.readAsBytes();
    return base64Encode(bytes);
  }

  Future<void> _uploadProfileImage(File image) async {
    setState(() => _isUploadingImage = true);

    try {
      final base64 = await _fileToBase64(image);

      final response = await authUser.callApi(
        method: "POST",
        api: "/user/save_profile",
        extraQuery: {
          "for": "logo",
          "originatesoft_lang": "en",
        },
        data: {
          "logo_data": base64,
        },
      );

      if (response != null && response["status"] == 1) {
        setState(() {
          profileImageUrl =
          response["response"]["data"]["attachment"]["logo"];
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Profile photo updated")),
        );
      }
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to update profile photo")),
      );
    }

    setState(() => _isUploadingImage = false);
  }

  Future<void> _chooseAndUpload(ImageSource source) async {
    final file = await _pickImage(source);
    if (file == null) return;

    final cropped = await _cropImage(file);
    if (cropped == null) return;

    setState(() {
      _pickedProfileImage = cropped; // instant UI update
    });

    await _uploadProfileImage(cropped);
  }

  void _showProfileImagePicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo),
              title: const Text("Gallery"),
              onTap: () {
                Navigator.pop(context);
                _chooseAndUpload(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text("Camera"),
              onTap: () {
                Navigator.pop(context);
                _chooseAndUpload(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  bool _isTextOverflow(
      String text,
      TextStyle style,
      double maxWidth, {
        int maxLines = 3,
      }) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: maxLines,
      textDirection: ui.TextDirection.ltr, // ✅ FIX
    )..layout(maxWidth: maxWidth);

    return tp.didExceedMaxLines;
  }

  InlineSpan _buildTrimmedOverviewText({
    required String text,
    required TextStyle textStyle,
    required TextStyle readMoreStyle,
    required double maxWidth,
    int maxLines = 3,
  }) {
    final readMoreText = " Read more";
    final ellipsis = "…";

    final painter = TextPainter(
      textDirection: ui.TextDirection.ltr,
      maxLines: maxLines,
    );

    // If full text fits, return normal text
    painter.text = TextSpan(text: text, style: textStyle);
    painter.layout(maxWidth: maxWidth);

    if (!painter.didExceedMaxLines) {
      return TextSpan(text: text, style: textStyle);
    }

    // Trim text char by char
    String trimmed = text;
    while (trimmed.isNotEmpty) {
      trimmed = trimmed.substring(0, trimmed.length - 1);

      painter.text = TextSpan(
        children: [
          TextSpan(text: trimmed + ellipsis, style: textStyle),
          TextSpan(text: readMoreText, style: readMoreStyle),
        ],
      );

      painter.layout(maxWidth: maxWidth);

      if (!painter.didExceedMaxLines) {
        break;
      }
    }

    return TextSpan(
      children: [
        TextSpan(text: trimmed + ellipsis, style: textStyle),
        TextSpan(text: readMoreText, style: readMoreStyle),
      ],
    );
  }

  Future<void> fetchReviews() async {
    try {
      final res = await authUser.callApi(
        method: "GET",
        api: "/user/reviews",
        extraQuery: {
          "member_id": userSession.memberId,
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

  void _confirmDeleteEducation(
      String educationId,
      Map<String, dynamic> edu,
      ) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Education"),
        content: const Text("Are you sure you want to delete this education?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);

              final success = await deleteEducation(educationId);

              if (success) {
                setState(() {
                  _deletedEducationIds.add(educationId);

                  educations.removeWhere(
                        (e) => e["education_id"].toString() == educationId,
                  );
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Education deleted successfully")),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Failed to delete education"),
                  ),
                );
              }
            },
            child: const Text(
              "Delete",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteLanguage(Map<String, dynamic> lang) {
    final memberLanguageId = lang["member_language_id"]?.toString();
    if (memberLanguageId == null) return;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Language"),
        content: const Text("Are you sure you want to delete this language?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);

              final success = await deleteLanguage(memberLanguageId);

              if (success && mounted) {
                setState(() {
                  languages.removeWhere(
                        (e) =>
                    e["member_language_id"].toString() ==
                        memberLanguageId,
                  );
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Language deleted successfully"),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Failed to delete language"),
                  ),
                );
              }
            },
            child: const Text(
              "Delete",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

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
    fetchReviews(); // 👈 ADD THIS
  }

  Future<void> fetchProfileDetails() async {
    final memberId = userSession.memberId;
    final response = await authUser.callApi(
      method: "GET",
      api: "/user/details",
      extraQuery: {
        "member_id": memberId,
        "profile_id": memberId,
        "originatesoft_lang": "en",
      },
    );

    if (response != null && response["status"] == 1) {
      final data = response["response"]["data"];
      print("profile details: $response");
      setState(() {
        profileCountryCode = data["memberInfo"]?["country"]; // e.g. IND
        profileData = data;
        memberInfo = data["memberInfo"];
        loadLanguagesFromDetails(response); // 👈 MOVE INSIDE
        prefillSelectedLanguage(data);
        displayCountryCode = memberInfo?["country_code_short"];
        displayCountryName = memberInfo?["country_name"];
        print("🌍 COUNTRY CODE => $displayCountryCode");
        print("🌍 COUNTRY NAME => $displayCountryName");
        // ✅ Hourly Rate
        hourlyRate = memberInfo?["member_hourly_rate"]?.toString() ?? "0";

        // ✅ Availability (correct for this API)
        final perWeek = memberInfo?["available_per_week"]?.toString();
        final until = memberInfo?["not_available_until"];

        final isAvailable = memberInfo?["is_available"]?.toString() != "0";

        if (!isAvailable && until != null) {
          availabilityText =
          "Offline till ${DateFormat('dd MMM yyyy').format(DateTime.parse(until))}";
        } else {
          availabilityText = _mapAvailability(perWeek ?? "");
        }

        profileImageUrl = memberInfo?["logo"];

        final serverEducations = List<Map<String, dynamic>>.from(
          memberInfo?["education"] ?? [],
        );

        educations = serverEducations.where((edu) {
          final id = edu["education_id"]?.toString();
          return id != null && !_deletedEducationIds.contains(id);
        }).toList();

        experiences = memberInfo?["employment"] ?? [];
        skills = memberInfo?["skills"] ?? [];
        languages = memberInfo?["language"] ?? [];
        portfolios = memberInfo?["portfolio"] ?? [];

        isLoading = false;
      });
      print("🖼 PROFILE IMAGE => $profileImageUrl");
    } else {
      debugPrint("❌ Failed to load profile");
      setState(() => isLoading = false); // ✅ ADD THIS
    }
  }

  void loadLanguagesFromDetails(Map<String, dynamic> response) {
    final options = response["response"]["options"];

    languageOptions = (options["all_language"] as List)
        .map<Map<String, String>>((e) => {
      "id": e["language_id"].toString(),
      "name": e["language_name"].toString(),
    })
        .toList();

    languageLevelOptions = (options["language_preference"] as List)
        .map<Map<String, String>>((e) => {
      "id": e["language_preference_id"].toString(),
      "name": e["language_preference_name"].toString(),
    })
        .toList();
  }

  void prefillSelectedLanguage(Map<String, dynamic> profile) {
    final savedLanguages = profile["memberInfo"]["language"] as List;

    if (savedLanguages.isEmpty) return;

    final saved = savedLanguages.first;

    // Match preference
    final pref = languageLevelOptions.firstWhere(
          (e) => e["name"] == saved["language_preference_name"],
      orElse: () => {},
    );

    selectedLanguageLevelName = pref["name"];
    selectedLanguageLevelId = pref["id"];

    // TEMP fallback until backend fixes language_name
    if (saved["language_name"] != null) {
      selectedLanguageName = saved["language_name"];
    }
  }

  Future<void> _saveBasicInfo({
    required String name,
    required String designation,
    required String countryCode, // 3-letter code
  }) async {
    try {
      final response = await authUser.callApi(
        method: "POST",
        api: "/user/save_profile",
        extraQuery: {
          "for": "basic_info",
          "originatesoft_lang": "en",
        },
        data: {
          "member_name": name,
          "member_heading": designation,
          "country": countryCode, // Backend expects 3-letter code like "HKG"
        },
      );

      if (response != null && response["status"] == 1) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Profile updated successfully")),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to update profile")),
        );
      }
    } catch (e) {
      debugPrint("Error saving basic info: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error updating profile")),
      );
    }
  }
  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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

    return FutureBuilder<List<BottomNavItem>>(
      future: buildNavItems(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            backgroundColor: AppColors.backgroundColor,
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: AppColors.backgroundColor,
            body: Center(child: Text('Error: ${snapshot.error}')),
          );
        }

        final navItems = snapshot.data!;

        return Scaffold(
          backgroundColor: AppColors.backgroundColor,
          bottomNavigationBar: AppBottomNavigationBar(
            selectedIndex: _selectedNavIndex,
            items: navItems,
            onItemSelected: (index) {
              if (index != _selectedNavIndex) {
                final navItem = navItems[index];
                if (navItem.screen != null) {
                  // Navigate to the selected screen
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => navItem.screen!),
                  );
                } else if (navItem.onTap != null) {
                  navItem.onTap!(context);
                }
              }
            },
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsetsGeometry.fromSTEB(15, 8, 15, 15),
              child: Column(
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(0, 0, 0, 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Text(
                          'My Profile',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => NotificationScreen(),
                                  ),
                                );
                              },
                              child: Icon(
                                Icons.notifications,
                                color: AppColors.primary,
                                size: 22,
                              ),
                            ),

                            // Notification Badge
                            Positioned(
                              right: 2,
                              top: 1,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 0,
                        vertical: 0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 6),
                          // Avatar and basic info
                          Row(
                            children: [
                              _buildAvatar(media),
                              const SizedBox(width: 13),
                              Expanded(child: _buildBasicInfo()),
                            ],
                          ),

                          const SizedBox(height: 12),
                          // Bio card
                          _memberOverviewCard(),

                          const SizedBox(height: 12),

                          // Stats slider row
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

                          // Tab selector
                          _segmentedTabs(),

                          AnimatedSize(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 250),
                              switchInCurve: Curves.easeIn,
                              switchOutCurve: Curves.easeOut,
                              child: KeyedSubtree(
                                // ensure proper identity so AnimatedSwitcher animates on index change
                                key: ValueKey<int>(_tabController.index),
                                child: _activeTabWidget(),
                              ),
                            ),
                          ),

                          const SizedBox(height: 8),
                          // Reviews Card
                          if (!isReviewsLoading && reviews.isNotEmpty) ...[
                            _infoCard(
                              child: Padding(
                                padding: const EdgeInsetsDirectional.fromSTEB(
                                  15,
                                  15,
                                  15,
                                  10,
                                ),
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
                                            DateTime.parse(
                                                review["review_date"]),
                                            double.tryParse(
                                              review["average_review"]
                                                  ?.toString() ??
                                                  "0",
                                            )?.round() ??
                                                0,
                                            review["review_comments"] ?? "",
                                            avatar: review["logo"],
                                          ),
                                          const Divider(
                                              color: Color(0xFFEDEDED)),
                                        ],
                                      ),

                                    Align(
                                      alignment: Alignment.center,
                                      child: TextButton(
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => const Reviews(),
                                            ),
                                          );
                                        },
                                        child: const Text('See all reviews →'),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
                          const SizedBox(height: 10),

                          // Portfolio
                          if (portfolios.isNotEmpty) ...[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Portfolio',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const Text(
                                  'See All',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _portfolioSlider(),
                          ],
                          const SizedBox(height: 20), // Extra space for bottom nav
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAvatar(Size media) {
    return Stack(
      children: [
        /// Green outer border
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
              child: ClipOval(
                child: _pickedProfileImage != null
                    ? Image.file(
                  _pickedProfileImage!,
                  fit: BoxFit.cover,
                )
                    : _profileImageWidget(),
              ),
            ),
          ),
        ),

        /// 📸 Camera icon (replaces online dot)
        Positioned(
          right: 4,
          bottom: 5,
          child: GestureDetector(
            onTap: _isUploadingImage ? null : _showProfileImagePicker,
            child: CircleAvatar(
              radius: 16,
              backgroundColor: Colors.white,
              child: _isUploadingImage
                  ? const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : const Icon(
                Icons.camera_alt,
                size: 18,
                color: AppColors.primary,
              ),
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
      // SVG image
      if (profileImageUrl!.endsWith(".svg")) {
        return SvgPicture.network(
          profileImageUrl!,
          fit: BoxFit.cover,
          placeholderBuilder: (_) =>
          const Center(child: CircularProgressIndicator(strokeWidth: 2)),
        );
      }

      // Normal image
      return Image.network(
        profileImageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) =>
        const Icon(Icons.person, size: 50, color: Colors.grey),
      );
    }

    // Fallback icon
    return const Icon(Icons.person, size: 50, color: Colors.grey);
  }

  Widget _buildBasicInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              memberInfo?["member_name"] ?? "",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),

            const SizedBox(width: 10),

            // In your _EditProfileState class, update the GestureDetector onTap for editing basic info:

            GestureDetector(
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (ctx) => Padding(
                    padding: EdgeInsets.only(
                      bottom: MediaQuery.of(ctx).viewInsets.bottom,
                    ),
                    child: EditBasicInfoSheet(
                      name: memberInfo?["member_name"] ?? "",
                      designation: memberInfo?["member_heading"] ?? "",
                      // Pass the 2-letter country code from profile (e.g., "HK" for Hong Kong)
                      countryCode: displayCountryCode?.toLowerCase() ?? "",
                    ),
                  ),
                ).then((result) {
                  if (result != null && mounted) {
                    // Save to backend API
                    _saveBasicInfo(
                      name: result["name"],
                      designation: result["designation"],
                      countryCode: result["countryFullCode"], // 3-letter code for backend
                    );

                    // Update UI immediately
                    setState(() {
                      memberInfo?["member_name"] = result["name"];
                      memberInfo?["member_heading"] = result["designation"];
                      displayCountryCode = result["countryCode"]; // 2-letter code
                      displayCountryName = result["countryName"];
                    });
                  }
                });
              },
              child: Icon(Icons.edit, color: AppColors.primary, size: 16),
            ),
          ],
        ),
        if ((memberInfo?["badges"] ?? []).isNotEmpty)
          Row(
            children: [
              for (final badge in memberInfo!["badges"])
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
            Row(
              children: [
                if (displayCountryCode != null &&
                    displayCountryCode!.length == 2)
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
            const SizedBox(width: 10),
            Icon(Icons.star, color: Colors.amber, size: 16),
            const SizedBox(width: 4),
            Text(
              "${memberInfo?["avg_rating"] ?? "0"} (${memberInfo?["no_of_reviews"] ?? "0"} reviews)",
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ],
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

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Container(
      width: 110, // optional: keeps slider consistent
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
    return Padding(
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
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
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

                        Row(
                          children: [
                            /// ✏️ EDIT
                            GestureDetector(
                              onTap: () => _openEditEducationSheet(edu),
                              child: const Icon(Icons.edit,
                                  color: AppColors.primary, size: 18),
                            ),

                            const SizedBox(width: 6),

                            /// 🗑 DELETE
                            InkWell(
                              onTap: () {
                                final educationId =
                                edu["education_id"]?.toString();
                                if (educationId != null) {
                                  _confirmDeleteEducation(educationId, edu);
                                }
                              },
                              child: const Icon(Icons.delete,
                                  color: Colors.red, size: 18),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today_outlined,
                              size: 13,
                              color: Colors.black87,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              "${edu["education_from_year"]} - ${edu["education_end_year"]},",
                            ),
                          ],
                        ),
                        const SizedBox(width: 10),
                        Text(
                          "${edu["education_area_of_study"]}",
                        ),
                      ],
                    ),
                    Text(
                      "${edu["education_description"]}",
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 10),
          _addButton("+ Add Education", () => _openAddEducation()),
        ],
      ),
    );
  }

  Future<void> _openEditEducationSheet(Map<String, dynamic> edu) async {
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => EditEducationSheet(educationData: edu),
    );

    if (result != null) {
      await fetchProfileDetails();
    }
  }

  Future<void> _openAddEducation() async {
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddEducationSheet(
        profileData: profileData!, // ✅ PASS PROFILE DATA
      ),
    );

    if (result == true) {
      await fetchProfileDetails(); // ✅ REFRESH FROM API
    }
  }

  Future<void> _openEditExperienceSheet(Map<String, dynamic> exp) async {
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => EditExperienceSheet(experienceData: exp),
    );

    if (result != null) {
      await fetchProfileDetails();
    }
  }

  Future<void> _openAddExperience() async {
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddExperienceSheet(),
    );

    if (result != null) {
      await fetchProfileDetails();
    }
  }

  Future<void> _openAddSkill() async {
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddSkillSheet(),
    );

    if (result != null) {
      await fetchProfileDetails();
    }
  }

  Future<void> _openAddLanguage() async {
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddLanguageSheet(),
    );

    if (result != null) {
      await fetchProfileDetails();
    }
  }

  Widget _skillsTab() {
    if (skills.isEmpty) {
      return _addButton("+ Add Skill", _openAddSkill);
    }

    return Column(
      children: [
        for (final skill in skills)
          _skillTile(skill["skill_name"] ?? "", ""),
        _addButton("+ Add Skill", _openAddSkill),
      ],
    );
  }

  Widget _experienceTab() {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        children: [
          for (final exp in experiences)
            _infoCard(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          exp["employment_title"] ?? "",
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => _openEditExperienceSheet(exp),
                          child: const Icon(
                            Icons.edit,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(exp["employment_company"] ?? ""),
                    Text(
                      (exp["employment_is_working_on"].toString() == "1")
                          ? "Present"
                          : "${exp["employment_from"]} - ${exp["employment_to"]}",
                    ),
                    Row(
                      children: [
                        if (displayCountryCode != null &&
                            displayCountryCode!.length == 2)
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
                  ],
                ),
              ),
            ),
          const SizedBox(height: 10),
          _addButton("+ Add More", () => _openAddExperience()),
        ],
      ),
    );
  }

  Widget _languageTab() {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        children: [
          for (final lang in languages)
            _languageTile(lang),
          const SizedBox(height: 12),
          _addButton("+ Add Language", () => _openAddLanguage()),
        ],
      ),
    );
  }

  String _resolveLanguageName(Map<String, dynamic> lang) {
    // 1️⃣ Backend already sent name (future-proof)
    final directName = lang["language_name"];
    if (directName != null && directName.toString().trim().isNotEmpty) {
      return directName.toString();
    }

    // 2️⃣ Resolve via options list
    final langId = lang["language_id"]?.toString();
    if (langId == null || languageOptions.isEmpty) {
      return "Unknown";
    }

    for (final option in languageOptions) {
      if (option["id"] == langId) {
        return option["name"] ?? "Unknown";
      }
    }

    return "Unknown";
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
    if (portfolios.isEmpty) return const SizedBox();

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

  Widget _skillTile(String title, String level) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: title,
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
                  text: level,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          const Icon(Icons.delete, color: Color(0xFFFF6A38), size: 22),
        ],
      ),
    );
  }

  Widget _languageTile(Map<String, dynamic> lang) {
    return Container(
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          RichText(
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

          /// 🗑 DELETE
          InkWell(
            onTap: () => _confirmDeleteLanguage(lang),
            child: const Icon(
              Icons.delete,
              color: Color(0xFFFF6A38),
              size: 22,
            ),
          ),
        ],
      ),
    );
  }

  Widget _activeTabWidget() {
    // return only the currently active tab widget — this ensures
    // the layout measures to the active tab's height only.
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
        return _educationTab();
    }
  }

  Widget _addButton(String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: AppColors.primary, width: 1.5),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _memberOverviewCard() {
    final overview = memberInfo?["member_overview"] ?? "";

    const textStyle = TextStyle(
      color: Colors.black54,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.4,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isOverflowing = _isTextOverflow(
          overview,
          textStyle,
          constraints.maxWidth - 30, // space for edit icon
        );

        return Card(
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Stack(
              children: [
                /// Text
                Padding(
                  padding: const EdgeInsets.only(right: 28),
                  child: GestureDetector(
                    onTap: isOverflowing
                        ? () => _showFullOverviewPopup(overview)
                        : null,
                    child: RichText(
                      maxLines: 3,
                      overflow: TextOverflow.clip,
                      text: _buildTrimmedOverviewText(
                        text: overview,
                        textStyle: textStyle,
                        readMoreStyle: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                        maxWidth: constraints.maxWidth - 30,
                      ),
                    ),
                  ),
                ),

                /// Edit icon
                Positioned(
                  top: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: () async {
                      final result = await showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) => EditAboutSheet(
                          hourlyRate: hourlyRate,
                          availability: memberInfo?["is_available"]
                              ?.toString() ==
                              "0"
                              ? "offline_until:${memberInfo?["not_available_until"] ?? ""}"
                              : (_mapAvailablePerWeekToKey(
                            memberInfo?["available_per_week"],
                          ) ??
                              ""),
                          description: overview,
                        ),
                      );

                      if (result != null && mounted) {
                        setState(() {
                          hourlyRate = result["hourlyRate"] ?? hourlyRate;

                          availabilityText =
                              result["availabilityDisplay"] ?? availabilityText;

                          final status = result["availabilityStatus"];

                          if (status == AvailabilityStatus.available) {
                            memberInfo?["is_available"] = "1";
                            memberInfo?["available_per_week"] =
                            result["availabilityKey"];
                            memberInfo?["not_available_until"] = null;
                          } else {
                            memberInfo?["is_available"] = "0";
                            memberInfo?["available_per_week"] = null;
                            memberInfo?["not_available_until"] =
                                result["availableDate"]?.toString();
                          }

                          memberInfo?["member_overview"] =
                              result["description"] ??
                                  memberInfo?["member_overview"];
                        });
                      }
                    },
                    child: const Icon(
                      Icons.edit,
                      size: 18,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showFullOverviewPopup(String overview) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          backgroundColor: Colors.white,
          child: Padding(
            padding: const EdgeInsetsGeometry.fromSTEB(15, 15, 15, 5),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "About",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),

                const SizedBox(height: 12),

                Flexible(
                  child: SingleChildScrollView(
                    child: Text(
                      overview,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.3,
                        color: Colors.black54,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 5),

                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      "Close",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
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

  Future<bool> deleteEducation(String educationId) async {
    final response = await authUser.callApi(
      method: "POST",
      api: "/user/save_profile",
      extraQuery: {
        "for": "delete_education",
      },
      data: {
        "id": educationId, // ✅ BACKEND EXPECTS THIS
      },
    );

    return response != null &&
        response["status"] == 1 &&
        response["response"]?["data"]?["status"] == 1;
  }

  Future<bool> deleteLanguage(String memberLanguageId) async {
    final response = await authUser.callApi(
      method: "POST",
      api: "/user/save_profile",
      extraQuery: {
        "for": "delete_language",
        "member_id": userSession.memberId,
        "originatesoft_lang": "en",
      },
      data: {
        "id": memberLanguageId, // ✅ MUST be member_language_id
      },
    );

    return response != null &&
        response["status"] == 1 &&
        response["response"]?["data"]?["status"] == 1;
  }
}

String? _mapAvailablePerWeekToKey(dynamic value) {
  if (value == null) return null;

  switch (value.toString()) {
    case "fulltime":
    case "40":
      return "fulltime"; // 🔑 MUST match dropdown key
    case "parttime":
    case "20":
      return "parttime";
    case "notsure":
      return "notsure";
    default:
      return null;
  }
}