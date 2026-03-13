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
    // If text is empty, return empty span
    if (text.isEmpty) {
      return const TextSpan(text: "");
    }

    const ellipsis = "…";
    const readMoreText = " Read more";

    // First, check if the full text fits within maxLines
    final fullTextPainter = TextPainter(
      text: TextSpan(text: text, style: textStyle),
      maxLines: maxLines,
      textDirection: ui.TextDirection.ltr,
    )..layout(maxWidth: maxWidth);

    // If full text fits, just return it
    if (!fullTextPainter.didExceedMaxLines) {
      return TextSpan(text: text, style: textStyle);
    }

    // Text doesn't fit, we need to trim it
    String trimmedText = text;

    // Calculate the width of " Read more" to account for it in trimming
    final readMorePainter = TextPainter(
      text: TextSpan(text: readMoreText, style: readMoreStyle),
      textDirection: ui.TextDirection.ltr,
    )..layout();

    final readMoreWidth = readMorePainter.width;

    // Binary search for the right length
    int low = 0;
    int high = text.length;
    int bestLength = 0;

    while (low <= high) {
      final mid = (low + high) ~/ 2;
      final candidate = text.substring(0, mid) + ellipsis;

      final painter = TextPainter(
        text: TextSpan(text: candidate, style: textStyle),
        maxLines: maxLines,
        textDirection: ui.TextDirection.ltr,
      )..layout(maxWidth: maxWidth - readMoreWidth);

      if (!painter.didExceedMaxLines) {
        bestLength = mid;
        low = mid + 1;
      } else {
        high = mid - 1;
      }
    }

    // Get the trimmed text
    if (bestLength > 0) {
      trimmedText = text.substring(0, bestLength);
    } else {
      // If no text fits, at least show something
      trimmedText = text.substring(0, 1);
    }

    // Return the combined span
    return TextSpan(
      children: [
        TextSpan(text: trimmedText + ellipsis, style: textStyle),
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

      // Store current skills before updating
      final currentSkills = List<Map<String, dynamic>>.from(skills);

      setState(() {
        profileCountryCode = data["memberInfo"]?["country"];
        profileData = data;
        memberInfo = data["memberInfo"];
        loadLanguagesFromDetails(response);
        prefillSelectedLanguage(data);
        displayCountryCode = memberInfo?["country_code_short"];
        displayCountryName = memberInfo?["country_name"];

        hourlyRate = memberInfo?["member_hourly_rate"]?.toString() ?? "0";

        final perWeek = memberInfo?["available_per_week"]?.toString();
        final until = memberInfo?["not_available_until"];
        final isAvailable = memberInfo?["is_available"]?.toString() != "0";

        if (!isAvailable && until != null && until.toString().isNotEmpty) {
          availabilityText = "Offline till ${DateFormat('dd MMM yyyy').format(DateTime.parse(until))}";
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

        // Get skills from API but merge with current skills if API returns empty
        final apiSkills = memberInfo?["skills"] ?? [];

        if (apiSkills.isEmpty && currentSkills.isNotEmpty) {
          // API returned empty but we have skills - keep our current skills
          skills = currentSkills;
          debugPrint('🔍 Keeping existing skills: $skills');
        } else {
          // API has skills - use them
          skills = apiSkills;
          debugPrint('🔍 Skills from API: $skills');
        }

        debugPrint('🔍 Skills count: ${skills.length}');

        languages = memberInfo?["language"] ?? [];
        portfolios = memberInfo?["portfolio"] ?? [];

        isLoading = false;
      });
    } else {
      debugPrint("❌ Failed to load profile");
      setState(() => isLoading = false);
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
        backgroundColor: Color(0xFFF6F4F1),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return FutureBuilder<List<BottomNavItem>>(
      future: buildNavItems(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            backgroundColor: Color(0xFFF6F4F1),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: Color(0xFFF6F4F1),
            body: Center(child: Text('Error: ${snapshot.error}')),
          );
        }

        final navItems = snapshot.data!;

        return Scaffold(
          backgroundColor: Color(0xFFF6F4F1),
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
              padding: const EdgeInsetsGeometry.fromSTEB(15, 10, 15, 20),
              child: Column(
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(0, 0, 0, 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Text(
                          'My Profile',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const NotificationScreen(),
                              ),
                            );
                          },
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                height: 40,
                                width: 40,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0xFF1F5F1A), // dark green background
                                ),
                                child: const Icon(
                                  Icons.notifications_none,
                                  color: Colors.white,
                                  size: 22,
                                ),
                              ),

                              /// Notification Dot
                              Positioned(
                                top: -2,
                                right: -2,
                                child: Container(
                                  height: 14,
                                  width: 14,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF7ED321), // light green
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  _buildAvatar(media),
                                  const SizedBox(width: 15),
                                  Expanded(child: _buildBasicInfo()),
                                ],
                              ),
                            ),
                          ),



                          const SizedBox(height: 12),

                          earningsSummaryCard(),

                          const SizedBox(height: 12),
                          // Bio card
                          _memberOverviewCard(),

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

                          const SizedBox(height: 20),
                          // Reviews Card
                          if (!isReviewsLoading && reviews.isNotEmpty) ...[
                            Padding(
                              padding: const EdgeInsetsGeometry.fromSTEB(5, 0, 5, 0),
                              child: _sectionTitle(
                                "Reviews & Ratings",
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const Reviews(),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 8),
                            _infoCard(
                              child: Padding(
                                padding: const EdgeInsetsDirectional.fromSTEB(
                                  15,
                                  15,
                                  15,
                                  5,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [

                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [

                                        /// ===== TOP RATING SUMMARY =====
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                          decoration: BoxDecoration(
                                            color: Colors.transparent,
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(color: Colors.black12),
                                          ),
                                          child: Row(
                                            children: [
                                              const Icon(Icons.star, color: Colors.orange, size: 32),
                                              const SizedBox(width: 10),

                                              Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Text(
                                                      memberInfo?["avg_rating"],// your avg rating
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
                                                      const Icon(Icons.verified, color: Colors.orange, size: 16)
                                                    ],
                                                  ),
                                                  Text(
                                                    "Based on ${memberInfo?["no_of_reviews"]} reviews",
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                      color: Colors.black54,
                                                      fontWeight: FontWeight.w900
                                                    ),
                                                  )
                                                ],
                                              )
                                            ],
                                          ),
                                        ),

                                        const SizedBox(height: 14),

                                        /// ===== REVIEWS LIST =====
                                        for (int i = 0; i < reviews.take(2).length; i++) ...[
                                          _reviewItem(
                                            reviews[i]["member_name"] ?? "",
                                            DateTime.parse(reviews[i]["review_date"]),
                                            double.tryParse(
                                              reviews[i]["average_review"]?.toString() ?? "0",
                                            )?.round() ??
                                                0,
                                            reviews[i]["review_comments"] ?? "",
                                            avatar: reviews[i]["logo"],
                                          ),

                                          if (i != reviews.take(2).length - 1)
                                            const Divider(color: Color(0xFFEDEDED)),
                                        ]
                                      ],
                                    )
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
                          const SizedBox(height: 10),

                          // Portfolio
                          if (portfolios.isNotEmpty) ...[
                            _sectionTitle(
                              "Portfolio",
                              onTap: () {
                                // Navigator.push(
                                //   context,
                                //   MaterialPageRoute(
                                //     builder: (_) => const Reviews(),
                                //   ),
                                // );
                              },
                            ),
                            const SizedBox(height: 10),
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
      clipBehavior: Clip.none, // ✅ allow overflow
      children: [
        /// Profile Image
        Center(
          child: Container(
            width: 70,
            height: 70,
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

        /// 📸 Camera icon
        Positioned(
          right: -2,
          bottom: -1, // small adjustment
          child: GestureDetector(
            onTap: _isUploadingImage ? null : _showProfileImagePicker,
            child: CircleAvatar(
              radius: 14,
              backgroundColor: Color(0xFF64BE43),
              child: _isUploadingImage
                  ? const SizedBox(
                width: 0,
                height: 0,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : const Icon(
                Icons.camera_alt,
                size: 15,
                color: Colors.white,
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
    // Get rating and review count with null handling
    final avgRating = memberInfo?["avg_rating"]?.toString() ?? "0";
    final noOfReviews = memberInfo?["no_of_reviews"]?.toString() ?? "0";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                memberInfo?["member_name"] ?? "",
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
              ),
            ),

            // In your _EditProfileState class, update the GestureDetector onTap for editing basic info:
            // Edit icon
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
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF6E5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.edit,
                  size: 18,
                  color: Color(0xFF64BE43),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 1),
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


            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFF6F4F1), // chip background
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
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFF6F4F1), // same chip background
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (displayCountryCode != null && displayCountryCode!.length == 2)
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
            )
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

  Widget earningsSummaryCard() {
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

          /// TOP ROW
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

          /// MIDDLE 3 STATS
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

          /// BOTTOM ROW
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
                    "$totalJobs",
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF64BE43),
                        fontWeight: FontWeight.w900
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    "Jobs Completed",
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.black87,
                        fontWeight: FontWeight.w900
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          /// Availability
          RichText(
            text: TextSpan(
              style: const TextStyle(fontSize: 13, color: Colors.black87),
              children: [
                const TextSpan(text: "Availability:  ",
                  style: const TextStyle(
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
      return Column(
        children: [
          const SizedBox(height: 20),
          const Text('No education added yet'),
          _addButton("+ Add Education", () => _openAddEducation()),
        ],
      );
    }

    return Padding(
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

                  /// ICON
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

                  /// TEXT DATA
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        /// SCHOOL
                        Text(
                          edu["education_school"] ?? "",
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        /// DEGREE
                        Text(
                          edu["education_degree"] ?? "",
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black54,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: 4),

                        /// YEARS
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

                        /// AREA OF STUDY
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

                        /// DESCRIPTION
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

                  /// ACTIONS
                  Column(
                    children: [

                      /// EDIT
                      GestureDetector(
                        onTap: () => _openEditEducationSheet(edu),
                        child: Container(
                          height: 30,
                          width: 30,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F5E9),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(
                            Icons.edit,
                            size: 16,
                            color: Color(0xFF64BE43),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      /// DELETE
                      GestureDetector(
                        onTap: () {
                          final educationId =
                          edu["education_id"]?.toString();
                          if (educationId != null) {
                            _confirmDeleteEducation(educationId, edu);
                          }
                        },
                        child: const Icon(
                          Icons.delete,
                          size: 18,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  )
                ],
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
      builder: (context) => AddSkillSheet(
        profileData: profileData,
      ),
    );

    if (result != null && mounted) {
      setState(() {
        isLoading = true;
      });

      try {
        // Get the list of skill IDs from the result
        List skillIds = result["skill_ids"];
        List skillNames = result["skills"];

        debugPrint('📤 Sending skill IDs: $skillIds');
        debugPrint('📤 Skill names: $skillNames');

        // Create form data with multiple skills[] entries
        Map<String, dynamic> formData = {};
        for (int i = 0; i < skillIds.length; i++) {
          formData["skills[$i]"] = skillIds[i].toString();
        }

        final response = await authUser.callApi(
          method: "POST",
          api: "/user/save_profile",
          extraQuery: {
            "originatesoft_lang": "en",
            "member_id": userSession.memberId,
            "for": "skills",
          },
          data: formData,
        );

        debugPrint('📥 Response: $response');

        if (response != null && response["status"] == 1) {
          // Create new skill objects from the selected skills
          List<Map<String, dynamic>> newSkills = [];
          for (int i = 0; i < skillIds.length; i++) {
            newSkills.add({
              "skill_name": skillNames[i],
              // If you need the ID for future operations
              "skill_id": skillIds[i],
            });
          }

          setState(() {
            // Add new skills to existing skills list
            skills = [...skills, ...newSkills];
            isLoading = false;
          });

          // Show success message
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text("${skillNames.length} skill(s) added successfully"),
                backgroundColor: Colors.green,
              ),
            );
          }

          // DON'T call fetchProfileDetails() here since it's clearing your skills
          // Instead, you might want to refresh other parts of the profile if needed
          // but skip refreshing skills

        } else {
          if (mounted) {
            setState(() {
              isLoading = false;
            });

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(response?["message"] ?? "Failed to add skills"),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      } catch (e) {
        debugPrint("❌ Error adding skills: $e");

        if (mounted) {
          setState(() {
            isLoading = false;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Error adding skills: ${e.toString()}"),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _openAddLanguage() async {
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddLanguageSheet(
        profileData: profileData, // Pass the profile data
      ),
    );

    if (result != null && mounted) {
      // Show loading indicator
      setState(() {
        isLoading = true;
      });

      try {
        // Get the selected language and proficiency IDs
        final languageId = result["language_id"];
        final proficiencyId = result["proficiency_id"];

        // Call the save language API
        final response = await authUser.callApi(
          method: "POST",
          api: "/user/save_profile",
          extraQuery: {
            "originatesoft_lang": "en",
            "member_id": userSession.memberId,
            "for": "language",
          },
          data: {
            "language": languageId,
            "language_preference": proficiencyId,
          },
        );

        if (response != null && response["status"] == 1) {
          // Refresh profile data to show the new language
          await fetchProfileDetails();

          // Show success message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("${result["language"]} added successfully"),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          // Show error message
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Failed to add language"),
              backgroundColor: Colors.red,
            ),
          );
        }
      } catch (e) {
        debugPrint("❌ Error adding language: $e");
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Error adding language"),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        if (mounted) {
          setState(() {
            isLoading = false;
          });
        }
      }
    }
  }

  Widget _skillsTab() {
    if (skills.isEmpty) {
      return Column(
        children: [
          const SizedBox(height: 20),
          const Text('No skills added yet'),
          const SizedBox(height: 20),
          _addButton("+ Add Skill", _openAddSkill),
          const SizedBox(height: 20), // Bottom padding
        ],
      );
    }

    debugPrint('📊 Displaying ${skills.length} skills: $skills');

    return Padding(
      padding: const EdgeInsets.only(top: 12), // Top padding for the tab
      child: Column(
        children: [
          // Extra spacing at the top
          const SizedBox(height: 4),

          // List all skills
          ...skills.map((skill) => _skillTile(skill)).toList(),
          const SizedBox(height: 10),
          // Add more skills button
          _addButton("+ Add Skills", _openAddSkill),

        ],
      ),
    );
  }

  Widget _experienceTab() {
    if (experiences.isEmpty) {
      return Column(
        children: [
          const SizedBox(height: 20),
          const Text('No experience added yet'),
          const SizedBox(height: 10),
          _addButton("+ Add Experience", () => _openAddExperience()),
        ],
      );
    }

    return Padding(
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

                  /// COMPANY ICON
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

                  /// TEXT CONTENT
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        /// JOB TITLE
                        Text(
                          exp["employment_title"] ?? "",
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: 1),

                        /// COMPANY
                        Text(
                          exp["employment_company"] ?? "",
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                        ),

                        const SizedBox(height: 4),

                        /// DURATION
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

                        /// LOCATION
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

                        /// DESCRIPTION
                        // if (exp["employment_description"] != null &&
                        //     exp["employment_description"].toString().isNotEmpty) ...[
                        //   const SizedBox(height: 6),
                        //   Text(
                        //     exp["employment_description"],
                        //     style: const TextStyle(
                        //       fontSize: 12,
                        //       color: Colors.black87,
                        //     ),
                        //   ),
                        // ],
                      ],
                    ),
                  ),

                  /// ACTION ICONS
                  Column(
                    children: [

                      /// EDIT
                      GestureDetector(
                        onTap: () => _openEditExperienceSheet(exp),
                        child: Container(
                          height: 30,
                          width: 30,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F5E9),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(
                            Icons.edit,
                            size: 16,
                            color: Color(0xFF64BE43),
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),

                      /// DELETE
                      GestureDetector(
                        onTap: () {
                          final employmentId = exp["employment_id"]?.toString();
                          if (employmentId != null) {
                            _confirmDeleteExperience(employmentId, exp);
                          }
                        },
                        child: const Icon(
                          Icons.delete,
                          color: Colors.red,
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          _addButton("+ Add Experience", () => _openAddExperience()),
        ],
      ),
    );
  }

  // Add this method to show delete confirmation dialog for experience
  void _confirmDeleteExperience(
      String employmentId,
      Map<String, dynamic> exp,
      ) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Experience"),
        content: const Text("Are you sure you want to delete this experience?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);

              final success = await deleteExperience(employmentId);

              if (success) {
                setState(() {
                  experiences.removeWhere(
                        (e) => e["employment_id"].toString() == employmentId,
                  );
                });

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Experience deleted successfully")),
                  );
                }
              } else {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Failed to delete experience"),
                    ),
                  );
                }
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

// Add this method to call the delete experience API
  Future<bool> deleteExperience(String employmentId) async {
    final response = await authUser.callApi(
      method: "POST",
      api: "/user/save_profile",
      extraQuery: {
        "for": "delete_employment",
        "originatesoft_lang": "en",
        "member_id": userSession.memberId,
      },
      data: {
        "id": employmentId, // Backend expects this
      },
    );

    return response != null &&
        response["status"] == 1 &&
        response["response"]?["data"]?["status"] == 1;
  }

  Widget _languageTab() {
    if (languages.isEmpty) {
      return Column(
        children: [
          const SizedBox(height: 20),
          const Text('No languages added yet'),
          _addButton("+ Add Language", () => _openAddLanguage()),
        ],
      );
    }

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
    final dateStr = DateFormat('d MMM yyyy, hh:mm a').format(datetime);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              /// AVATAR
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

              /// REVIEW CONTENT
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    /// NAME + DATE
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

                    /// STARS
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

          /// REVIEW TEXT
          RichText(
            text: TextSpan(
              style: const TextStyle(
                fontSize: 13,
                color: Colors.black87,
              ),
              children: [
                TextSpan(
                  text: text,
                ),
                const TextSpan(
                  text: " Read More",
                  style: TextStyle(
                    color: Colors.black54,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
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
          mainAxisAlignment: MainAxisAlignment.end, // 👈 move content to bottom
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

  Widget _skillTile(Map<String, dynamic> skill) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12), // Increased bottom margin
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Skill name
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

          // Delete icon with confirmation
          InkWell(
            onTap: () => _confirmDeleteSkill(skill),
            child: Container(
              padding: const EdgeInsets.all(0),
              child: const Icon(
                Icons.delete,
                color: Colors.red,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
  // Add this method to show confirmation dialog
  void _confirmDeleteSkill(Map<String, dynamic> skill) {
    final skillName = skill["skill_name"] ?? "this skill";

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Skill"),
        content: Text("Are you sure you want to delete '$skillName'?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteSkill(skill);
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

// Add this method to handle the actual deletion
  Future<void> _deleteSkill(Map<String, dynamic> skill) async {
    final skillName = skill["skill_name"] ?? "this skill";

    setState(() {
      // Remove the skill from the local list
      skills.removeWhere((s) =>
      s["skill_name"] == skill["skill_name"] ||
          s["skill_id"]?.toString() == skill["skill_id"]?.toString()
      );
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("$skillName removed from list"),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Widget _languageTile(Map<String, dynamic> lang) {
    return Container(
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
              color: Colors.red,
              size: 20,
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
          border: Border.all(color: AppColors.primary, width: 1.2),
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
      color: Colors.black87,
      fontSize: 13,
      fontWeight: FontWeight.w400,
      height: 1.3,
    );

    const readMoreStyle = TextStyle(
      color: AppColors.primary,
      fontWeight: FontWeight.w600,
      fontSize: 14,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        return Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                /// HEADER (Title + Edit)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "About",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: Colors.black87,
                      ),
                    ),

                    GestureDetector(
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
                                result["availabilityDisplay"] ??
                                    availabilityText;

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
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF6E5),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.edit,
                          size: 18,
                          color: Color(0xFF64BE43),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 6),

                /// OVERVIEW TEXT
                GestureDetector(
                  onTap: () {
                    if (_isTextOverflow(
                      overview,
                      textStyle,
                      constraints.maxWidth,
                    )) {
                      _showFullOverviewPopup(overview);
                    }
                  },
                  child: RichText(
                    maxLines: 3,
                    overflow: TextOverflow.clip,
                    text: _buildTrimmedOverviewText(
                      text: overview,
                      textStyle: textStyle,
                      readMoreStyle: readMoreStyle,
                      maxWidth: constraints.maxWidth,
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
                fontSize: 16,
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