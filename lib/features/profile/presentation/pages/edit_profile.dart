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
import 'package:upwrkz/core/localization/t.dart';
import 'package:upwrkz/features/sidebar_menu_screens/presentation/pages/notification.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/widgets/bottom_sheets/show_profile_sheet.dart';

import '../../../../Utils/auth_user.dart';
import '../../../../core/routes/smooth_route.dart';
import '../../../../core/session/session.dart';
import '../../../../core/widgets/bottom_sheets/add_education_sheet.dart';
import '../../../../core/widgets/bottom_sheets/add_experience_sheet.dart';
import '../../../../core/widgets/bottom_sheets/add_language_sheet.dart';
import '../../../../core/widgets/bottom_sheets/add_skill_sheet.dart';
import '../../../../core/widgets/bottom_sheets/edit_about_sheet.dart';
import '../../../../core/widgets/bottom_sheets/edit_basic_info_sheet.dart';
import '../../../../core/widgets/bottom_sheets/edit_education_sheet.dart';
import '../../../../core/widgets/bottom_sheets/edit_experience_sheet.dart';
import '../../../bottom_navigation/base_nav_screen.dart';
import '../../../sidebar_menu_screens/presentation/pages/reviews.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';

class EditProfile extends StatefulWidget {
  const EditProfile({super.key});

  @override
  State<EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfile>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final String imagePath = 'assets/images/profileimg.png';
  int selectedIndex = 4; // Profile tab is index 4
  Future<List<BottomNavItem>>? _navItemsFuture;

  List<dynamic> portfolios = [];

  Map<String, dynamic>? profileData;
  Map<String, dynamic>? memberInfo;

  List<dynamic> educations = [];
  List<dynamic> experiences = [];
  List<dynamic> languages = [];
  List<dynamic> skills = [];

  bool isLoading = true;
  bool _isInitialized = false;
  bool _isFirstLoad = true;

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
  String? profileCountryCode;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging == false) {
        setState(() {});
      }
    });

    _navItemsFuture = buildNavItems();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeProfile();
    });
  }

  void _navigateToDashboardAndClearStack() {
    Navigator.of(context).pushAndRemoveUntil(
      smoothRoute(const BaseNavScreen(initialIndex: 0)),
      (route) => false,
    );
  }

  Future<void> _initializeProfile() async {
    if (_isInitialized) return;

    try {
      await userSession.init();

      debugPrint('🔍 EditProfile - Session Member ID: ${userSession.memberId}');

      final isLoggedIn = await userSession.isLoggedIn();
      if (!isLoggedIn) {
        debugPrint('❌ No valid session - redirecting to login');
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/login');
        }
        return;
      }

      await Future.wait([fetchProfileDetails(), fetchReviews()]);

      if (mounted) {
        setState(() {
          _isInitialized = true;
          isLoading = false;
          _isFirstLoad = false;
        });
      }
    } catch (e) {
      debugPrint('❌ Error initializing profile: $e');
      if (mounted) {
        setState(() {
          isLoading = false;
          _isInitialized = true;
          _isFirstLoad = false;
        });
      }
    }
  }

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
          toolbarTitle: t('crop_photo', fallback: 'Crop Photo'),
          toolbarColor: AppColors.primary,
          toolbarWidgetColor: Colors.white,
          lockAspectRatio: true,
        ),
        IOSUiSettings(
          title: t('crop_photo', fallback: 'Crop Photo'),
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
        extraQuery: {"for": "logo", "originatesoft_lang": "en"},
        data: {"logo_data": base64},
      );

      if (response != null && response["status"] == 1) {
        setState(() {
          profileImageUrl = response["response"]["data"]["attachment"]["logo"];
        });

        if (mounted) {
          // 🔥 Update SharedPreferences to keep local data in sync
          try {
            final prefs = await SharedPreferences.getInstance();
            final memberDataString = prefs.getString('member_data');
            if (memberDataString != null && memberDataString.isNotEmpty) {
              final memberData = jsonDecode(memberDataString);
              if (memberData["status"] == 1 && memberData["response"] != null) {
                final responseData = memberData["response"];
                final newLogo =
                    response["response"]["data"]["attachment"]["logo"];

                // Handle both nested and flat structures
                if (responseData.containsKey("data")) {
                  responseData["data"]["logo"] = newLogo;
                } else {
                  responseData["logo"] = newLogo;
                }

                await prefs.setString('member_data', jsonEncode(memberData));
                await prefs.setString('logo', newLogo); // 🔥 Sync separate key
                debugPrint('✅ Updated logo in SharedPreferences');
              }
            }
          } catch (e) {
            debugPrint('❌ Error updating SharedPreferences: $e');
          }

          // 🔥 Clear ShowProfileSheet cache
          ShowProfileSheet.clearCache();

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.green,
              content: Text(
                t(
                  'profile_photo_updated',
                  fallback: "Profile photo updated successfully",
                ),
              ),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('❌ Error uploading image: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              t(
                'failed_to_update_profile_photo',
                fallback: "Failed to update profile photo",
              ),
            ),
          ),
        );
      }
    }

    setState(() => _isUploadingImage = false);
  }

  Future<void> _chooseAndUpload(ImageSource source) async {
    final file = await _pickImage(source);
    if (file == null) return;

    final cropped = await _cropImage(file);
    if (cropped == null) return;

    setState(() {
      _pickedProfileImage = cropped;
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
              title: Text(t('gallery', fallback: "Gallery")),
              onTap: () {
                Navigator.pop(context);
                _chooseAndUpload(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: Text(t('camera', fallback: "Camera")),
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
      textDirection: ui.TextDirection.ltr,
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
    if (text.isEmpty) {
      return const TextSpan(text: "");
    }

    const ellipsis = "…";
    const readMoreText = " Read more";

    final fullTextPainter = TextPainter(
      text: TextSpan(text: text, style: textStyle),
      maxLines: maxLines,
      textDirection: ui.TextDirection.ltr,
    )..layout(maxWidth: maxWidth);

    if (!fullTextPainter.didExceedMaxLines) {
      return TextSpan(text: text, style: textStyle);
    }

    String trimmedText = text;

    final readMorePainter = TextPainter(
      text: TextSpan(text: readMoreText, style: readMoreStyle),
      textDirection: ui.TextDirection.ltr,
    )..layout();

    final readMoreWidth = readMorePainter.width;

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

    if (bestLength > 0) {
      trimmedText = text.substring(0, bestLength);
    } else {
      trimmedText = text.substring(0, 1);
    }

    return TextSpan(
      children: [
        TextSpan(text: trimmedText + ellipsis, style: textStyle),
        TextSpan(
          text: t('read_more', fallback: " Read more"),
          style: readMoreStyle,
        ),
      ],
    );
  }

  Future<void> fetchReviews() async {
    if (!mounted) return;

    try {
      if (userSession.memberId == null || userSession.memberId!.isEmpty) {
        debugPrint('❌ Cannot fetch reviews: No member ID');
        return;
      }

      final res = await authUser.callApi(
        method: "GET",
        api: "/user/reviews",
        extraQuery: {
          "member_id": userSession.memberId!,
          "originatesoft_lang": "en",
          "page": "1",
        },
      );

      if (!mounted) return;

      if (res != null && res["status"] == 1) {
        reviews = res["response"]["data"]["list"] ?? [];
      }
      isReviewsLoading = false;
    } catch (e) {
      debugPrint("❌ Reviews error: $e");
      isReviewsLoading = false;
    }
  }

  void _confirmDeleteEducation(String educationId, Map<String, dynamic> edu) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(t('delete_education', fallback: "Delete Education")),
        content: Text(
          t(
            'confirm_delete_education',
            fallback: "Are you sure you want to delete this education?",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t('cancel', fallback: "Cancel")),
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

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        t(
                          'education_deleted_successfully',
                          fallback: "Education deleted successfully",
                        ),
                      ),
                    ),
                  );
                }
              } else {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        t(
                          'failed_to_delete_education',
                          fallback: "Failed to delete education",
                        ),
                      ),
                    ),
                  );
                }
              }
            },
            child: Text(
              t('delete', fallback: "Delete"),
              style: const TextStyle(color: Colors.red),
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
        title: Text(t('delete_language', fallback: "Delete Language")),
        content: Text(
          t(
            'confirm_delete_language',
            fallback: "Are you sure you want to delete this language?",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t('cancel', fallback: "Cancel")),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);

              final success = await deleteLanguage(memberLanguageId);

              if (success && mounted) {
                setState(() {
                  languages.removeWhere(
                    (e) =>
                        e["member_language_id"].toString() == memberLanguageId,
                  );
                });

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        t(
                          'language_deleted_successfully',
                          fallback: "Language deleted successfully",
                        ),
                      ),
                    ),
                  );
                }
              } else {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        t(
                          'failed_to_delete_language',
                          fallback: "Failed to delete language",
                        ),
                      ),
                    ),
                  );
                }
              }
            },
            child: Text(
              t('delete', fallback: "Delete"),
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> fetchProfileDetails() async {
    if (!mounted) return;

    try {
      if (userSession.memberId == null || userSession.memberId!.isEmpty) {
        debugPrint('❌ Cannot fetch profile: No member ID');
        return;
      }

      debugPrint('🔍 Fetching profile for member ID: ${userSession.memberId}');

      final response = await authUser.callApi(
        method: "GET",
        api: "/user/details",
        extraQuery: {
          "member_id": userSession.memberId,
          "profile_id": userSession.memberId,
          "originatesoft_lang": "en",
        },
      );

      if (!mounted) return;

      if (response != null && response["needs_login"] == true) {
        debugPrint('❌ Session expired - redirecting to login');
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/login');
        }
        return;
      }

      if (response != null && response["status"] == 1) {
        final data = response["response"]["data"];

        debugPrint('✅ Profile data received successfully');

        final allSkillsList =
            response["response"]?["options"]?["all_skills"] ?? [];

        Map<String, String> skillNameToIdMap = {};
        for (var skill in allSkillsList) {
          String name = skill["skill_name"]?.toString() ?? "";
          String id = skill["skill_id"]?.toString() ?? "";
          if (name.isNotEmpty && id.isNotEmpty) {
            skillNameToIdMap[name] = id;
          }
        }

        debugPrint(
          '🔍 Created skill mapping for ${skillNameToIdMap.length} skills',
        );

        profileCountryCode = data["memberInfo"]?["country"];
        profileData = data;
        memberInfo = data["memberInfo"];
        loadLanguagesFromDetails(response);
        prefillSelectedLanguage(data);
        displayCountryCode = memberInfo?["country_code_short"];
        displayCountryName = memberInfo?["country_name"];

        hourlyRate = memberInfo?["member_hourly_rate"]?.toString() ?? "0";

        final perWeek =
            memberInfo?["available_per_week"]?.toString() ??
            memberInfo?["available per week"]?.toString();
        final until = memberInfo?["not_available_until"];

        debugPrint('📅 Availability debug:');
        debugPrint('  - not_available_until: $until');
        debugPrint('  - available_per_week: $perWeek');

        if (until != null &&
            until.toString().isNotEmpty &&
            until.toString() != "null") {
          try {
            String untilStr = until.toString();
            DateTime parsedDate;

            if (untilStr.contains('T')) {
              parsedDate = DateTime.parse(untilStr);
            } else if (untilStr.contains('-')) {
              parsedDate = DateTime.parse(untilStr);
            } else if (untilStr.contains('/')) {
              List<String> parts = untilStr.split('/');
              if (parts.length == 3) {
                parsedDate = DateTime(
                  int.parse(parts[2]),
                  int.parse(parts[1]),
                  int.parse(parts[0]),
                );
              } else {
                parsedDate = DateTime.parse(untilStr);
              }
            } else {
              parsedDate = DateTime.parse(untilStr);
            }

            availabilityText =
                "${t('offline_till', fallback: "Offline till")} ${DateFormat('dd MMM yyyy').format(parsedDate)}";
            debugPrint('📅 Set availabilityText to: $availabilityText');
          } catch (e) {
            debugPrint('Error parsing date: $until, error: $e');
            availabilityText = t('offline', fallback: "Offline");
          }
        } else {
          availabilityText = _mapAvailability(perWeek ?? "");
          debugPrint(
            '📅 Set availabilityText (available) to: $availabilityText',
          );
        }

        profileImageUrl = memberInfo?["logo"];

        final serverEducations = List<Map<String, dynamic>>.from(
          memberInfo?["education"] ?? [],
        );

        educations = serverEducations.where((edu) {
          final id = edu["education_id"]?.toString();
          return id != null && !_deletedEducationIds.contains(id);
        }).toList();

        experiences = List<Map<String, dynamic>>.from(
          memberInfo?["employment"] ?? [],
        );

        final apiSkills = memberInfo?["skills"] ?? [];

        if (apiSkills.isNotEmpty) {
          skills = apiSkills.map((skill) {
            String skillName = skill["skill_name"]?.toString() ?? "";
            String skillId = skillNameToIdMap[skillName] ?? "";

            if (skillId.isEmpty) {
              debugPrint('⚠️ Warning: Could not find ID for skill: $skillName');
            }

            return {"skill_name": skillName, "skill_id": skillId};
          }).toList();

          debugPrint(
            '🔍 Loaded ${skills.length} skills from API with IDs: ${skills.map((s) => "${s["skill_name"]}(${s["skill_id"]})").toList()}',
          );
        } else {
          skills = [];
          debugPrint('🔍 No skills found in API response');
        }

        languages = List<Map<String, dynamic>>.from(
          memberInfo?["language"] ?? [],
        );

        portfolios = List<Map<String, dynamic>>.from(
          memberInfo?["portfolio"] ?? [],
        );
      } else {
        debugPrint("❌ Failed to load profile: ${response?["message"]}");
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                response?["message"] ??
                    t(
                      'failed_to_load_profile',
                      fallback: "Failed to load profile",
                    ),
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint("❌ Error fetching profile: $e");
    }
  }

  void loadLanguagesFromDetails(Map<String, dynamic> response) {
    try {
      final options = response["response"]["options"];

      if (options != null) {
        languageOptions = (options["all_language"] as List? ?? [])
            .map<Map<String, String>>(
              (e) => {
                "id": e["language_id"].toString(),
                "name": e["language_name"].toString(),
              },
            )
            .toList();

        languageLevelOptions = (options["language_preference"] as List? ?? [])
            .map<Map<String, String>>(
              (e) => {
                "id": e["language_preference_id"].toString(),
                "name": e["language_preference_name"].toString(),
              },
            )
            .toList();
      }
    } catch (e) {
      debugPrint('❌ Error loading language options: $e');
    }
  }

  void prefillSelectedLanguage(Map<String, dynamic> profile) {
    try {
      final savedLanguages = profile["memberInfo"]?["language"] as List? ?? [];

      if (savedLanguages.isEmpty) return;

      final saved = savedLanguages.first;

      final pref = languageLevelOptions.firstWhere(
        (e) => e["name"] == saved["language_preference_name"],
        orElse: () => {},
      );

      selectedLanguageLevelName = pref["name"];
      selectedLanguageLevelId = pref["id"];

      if (saved["language_name"] != null) {
        selectedLanguageName = saved["language_name"];
      }
    } catch (e) {
      debugPrint('❌ Error pre-filling language: $e');
    }
  }

  Future<void> _saveBasicInfo({
    required String name,
    required String designation,
    required String countryCode,
    required String description,
  }) async {
    String newCountryName = displayCountryName ?? "";
    String newCountryCode = countryCode;

    try {
      final response = await authUser.callApi(
        method: "GET",
        api: "/country",
        extraQuery: {
          "member_id": userSession.memberId,
          "originatesoft_lang": "en",
        },
      );

      if (response != null && response["status"] == 1) {
        final data = response["response"]?["data"];
        final list = data?["list"] as List?;

        if (list != null) {
          for (var country in list) {
            if (country["country_code"]?.toString() == countryCode) {
              newCountryName = country["country_name"]?.toString() ?? "";
              newCountryCode =
                  country["country_code_short"]?.toString() ?? countryCode;
              break;
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Error fetching country name: $e');
    }

    setState(() {
      if (memberInfo != null) {
        memberInfo!["member_name"] = name;
        memberInfo!["member_heading"] = designation;
        memberInfo!["member_overview"] = description;
        memberInfo!["country_code"] = countryCode;
        memberInfo!["country_code_short"] = newCountryCode;
        memberInfo!["country_name"] = newCountryName;
      }

      displayCountryCode = newCountryCode;
      displayCountryName = newCountryName;
      profileCountryCode = countryCode;
    });

    try {
      final response = await authUser.callApi(
        method: "POST",
        api: "/user/edit_save_profile",
        extraQuery: {"for": "basic", "originatesoft_lang": "en"},
        data: {
          "name": name,
          "heading": designation,
          "country": countryCode,
          "overview": description,
        },
      );

      if (response != null && response["status"] == 1) {
        await fetchProfileDetails();

        if (mounted) {
          // 🔥 Update SharedPreferences to keep local data in sync
          try {
            final prefs = await SharedPreferences.getInstance();
            final memberDataString = prefs.getString('member_data');
            if (memberDataString != null && memberDataString.isNotEmpty) {
              final memberData = jsonDecode(memberDataString);
              if (memberData["status"] == 1 && memberData["response"] != null) {
                final responseData = memberData["response"];

                // Handle both nested and flat structures
                if (responseData.containsKey("data")) {
                  // Employer structure
                  responseData["data"]["profile_name"] = name;
                } else {
                  // Freelancer structure
                  responseData["member_name"] = name;
                  responseData["member_heading"] = designation;
                }

                await prefs.setString('member_data', jsonEncode(memberData));

                // 🔥 Sync separate keys
                await prefs.setString('member_name', name);
                await prefs.setString('name', name);
                if (responseData.containsKey("data")) {
                  await prefs.setString('profile_name', name);
                } else {
                  await prefs.setString('profile_name', name);
                }

                debugPrint('✅ Updated member_data in SharedPreferences');
              }
            }
          } catch (e) {
            debugPrint('❌ Error updating SharedPreferences: $e');
          }

          // 🔥 Clear ShowProfileSheet cache
          ShowProfileSheet.clearCache();

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.green,
              content: Text(
                t(
                  'profile_updated_successfully',
                  fallback: "Profile updated successfully",
                ),
              ),
            ),
          );
        }
      } else {
        await fetchProfileDetails();

        String errorMsg = t(
          'failed_to_update_profile',
          fallback: "Failed to update profile",
        );
        if (response != null && response["response"]?["errors"] != null) {
          final errors = response["response"]["errors"] as List;
          if (errors.isNotEmpty) {
            errorMsg = errors.map((e) => e["message"]).join(", ");
          }
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(errorMsg), backgroundColor: Colors.red),
          );
        }
      }
    } catch (e) {
      debugPrint("Error saving basic info: $e");
      await fetchProfileDetails();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              t('error_updating_profile', fallback: "Error updating profile"),
            ),
          ),
        );
      }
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

    if (isLoading && _isFirstLoad) {
      return PopScope(
        canPop: false,
        onPopInvoked: (didPop) async {
          if (didPop) return;
          _navigateToDashboardAndClearStack();
        },
        child: Scaffold(
          backgroundColor: const Color(0xFFF6F4F1),
          body: const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF64BE43)),
            ),
          ),
        ),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        _navigateToDashboardAndClearStack();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF6F4F1),
        bottomNavigationBar: FutureBuilder<List<BottomNavItem>>(
          future: _navItemsFuture,
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const SizedBox.shrink();
            return AppBottomNavigationBar(
              selectedIndex: selectedIndex,
              items: snapshot.data!,
              onItemSelected: (index) {
                final item = snapshot.data![index];
                if (item.onTap != null) {
                  item.onTap!(context);
                } else if (item.screen != null) {
                  Navigator.of(context).pushAndRemoveUntil(
                    smoothRoute(BaseNavScreen(initialIndex: index)),
                    (route) => false,
                  );
                }
              },
            );
          },
        ),
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: () async {
              await fetchProfileDetails();
              await fetchReviews();
              if (mounted) {
                setState(() {});
              }
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(15, 10, 15, 20),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(0, 0, 0, 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: _navigateToDashboardAndClearStack,
                          child: Container(
                            height: 40,
                            width: 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.arrow_back,
                              size: 22,
                              color: Color(0xFF1F5F1A),
                            ),
                          ),
                        ),
                        Text(
                          t('my_profile', fallback: 'My Profile'),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              smoothRoute(const NotificationScreen()),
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
                                  color: Color(0xFF1F5F1A),
                                ),
                                child: const Icon(
                                  Icons.notifications_none,
                                  color: Colors.white,
                                  size: 22,
                                ),
                              ),
                              Positioned(
                                top: -2,
                                right: -2,
                                child: Container(
                                  height: 14,
                                  width: 14,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF7ED321),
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
                        ),
                      ],
                    ),
                  ),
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
                  _memberOverviewCard(),
                  const SizedBox(height: 15),
                  _segmentedTabs(),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      switchInCurve: Curves.easeIn,
                      switchOutCurve: Curves.easeOut,
                      child: KeyedSubtree(
                        key: ValueKey<int>(_tabController.index),
                        child: _activeTabWidget(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (!isReviewsLoading && reviews.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(5, 0, 5, 0),
                      child: _sectionTitle(
                        t('reviews_ratings', fallback: "Reviews & Ratings"),
                        onTap: () {
                          Navigator.push(context, smoothRoute(const Reviews()));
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
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.transparent,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: Colors.black12),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.star,
                                        color: Colors.orange,
                                        size: 32,
                                      ),
                                      const SizedBox(width: 10),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Text(
                                                (double.tryParse(
                                                          memberInfo?["avg_rating"]
                                                                  ?.toString() ??
                                                              "0",
                                                        ) ??
                                                        0.0)
                                                    .toStringAsFixed(1)
                                                    .replaceAll(
                                                      RegExp(r'\.0$'),
                                                      '',
                                                    ),
                                                style: const TextStyle(
                                                  fontSize: 22,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                t(
                                                  'very_satisfied',
                                                  fallback: "Very Satisfied",
                                                ),
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                  color: Colors.black54,
                                                ),
                                              ),
                                              const SizedBox(width: 4),
                                              const Icon(
                                                Icons.verified,
                                                color: Colors.orange,
                                                size: 16,
                                              ),
                                            ],
                                          ),
                                          Text(
                                            "${t('based_on', fallback: "Based on")} ${memberInfo?["no_of_reviews"] ?? "0"} ${t('reviews', fallback: "reviews")}",
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.black54,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 14),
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
                                    const Divider(color: Color(0xFFEDEDED)),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  const SizedBox(height: 10),
                  if (portfolios.isNotEmpty) ...[
                    _sectionTitle(t('portfolio', fallback: "Portfolio")),
                    const SizedBox(height: 10),
                    _portfolioSlider(),
                  ],
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(Size media) {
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
              child: _pickedProfileImage != null
                  ? Image.file(_pickedProfileImage!, fit: BoxFit.cover)
                  : _profileImageWidget(),
            ),
          ),
        ),
        Positioned(
          right: -2,
          bottom: -1,
          child: GestureDetector(
            onTap: _isUploadingImage ? null : _showProfileImagePicker,
            child: CircleAvatar(
              radius: 14,
              backgroundColor: const Color(0xFF64BE43),
              child: _isUploadingImage
                  ? const SizedBox(
                      width: 0,
                      height: 0,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.primary,
                      ),
                    )
                  : const Icon(Icons.camera_alt, size: 15, color: Colors.white),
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
            const Icon(Icons.person, size: 50, color: Colors.grey),
      );
    }

    return const Icon(Icons.person, size: 50, color: Colors.grey);
  }

  Widget _buildBasicInfo() {
    final rawRating =
        double.tryParse(memberInfo?["avg_rating"]?.toString() ?? "0") ?? 0.0;
    final avgRating = rawRating
        .toStringAsFixed(1)
        .replaceAll(RegExp(r'\.0$'), '');
    final noOfReviews = memberInfo?["no_of_reviews"]?.toString() ?? "0";
    final memberName = memberInfo?["member_name"] ?? "";
    final memberHeading = memberInfo?["member_heading"] ?? "";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                memberName.isNotEmpty
                    ? memberName
                    : t('no_name', fallback: "No Name"),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            GestureDetector(
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (ctx) => Padding(
                    padding: EdgeInsets.only(
                      bottom: MediaQuery.of(ctx).viewInsets.bottom,
                      top: 25,
                    ),
                    child: EditBasicInfoSheet(
                      name: memberName,
                      designation: memberHeading,
                      countryCode: displayCountryCode?.toLowerCase() ?? "",
                      description: memberInfo?["member_overview"] ?? "",
                    ),
                  ),
                ).then((result) {
                  if (result != null && mounted) {
                    _saveBasicInfo(
                      name: result["name"],
                      designation: result["designation"],
                      countryCode: result["countryFullCode"],
                      description: result["description"] ?? "",
                    );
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
          memberHeading.isNotEmpty
              ? memberHeading
              : t('no_designation', fallback: "No Designation"),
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
                color: const Color(0xFFF6F4F1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    "$avgRating ($noOfReviews)",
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
                color: const Color(0xFFF6F4F1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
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
                    displayCountryName ?? t('unknown', fallback: "Unknown"),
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

  Future<void> _saveAboutInfo({
    required String hourlyRate,
    required String availabilityValue,
    required String description,
  }) async {
    try {
      Map<String, dynamic> data = {
        "hourly": hourlyRate,
        "member_overview": description,
      };

      if (availabilityValue.startsWith("offline_until:")) {
        String dateStr = availabilityValue.replaceAll("offline_until:", "");
        if (dateStr.isNotEmpty) {
          try {
            DateTime date = DateTime.parse(dateStr);
            String formattedDate = DateFormat('yyyy-MM-dd').format(date);
            data["is_available"] = "0";
            data["not_available_until"] = formattedDate;
            data["available_per_week"] = "";
            debugPrint(
              '📅 Saving offline until date: $formattedDate, is_available: 0',
            );
          } catch (e) {
            debugPrint('❌ Error parsing date: $e');
            data["is_available"] = "0";
            data["not_available_until"] = dateStr;
            data["available_per_week"] = "";
          }
        } else {
          data["is_available"] = "0";
          data["not_available_until"] = "";
          data["available_per_week"] = "";
        }
      } else {
        data["is_available"] = "1";
        data["available_per_week"] = availabilityValue;
        data["not_available_until"] = "";
        debugPrint(
          '📅 Saving available with per_week: $availabilityValue, is_available: 1',
        );
      }

      final response = await authUser.callApi(
        method: "POST",
        api: "/user/edit_save_profile",
        extraQuery: {
          "for": "hourly_rate",
          "originatesoft_lang": "en",
          "member_id": userSession.memberId,
          "profile_id": userSession.memberId,
        },
        data: data,
      );

      debugPrint('📤 About save response: $response');

      if (response != null && response["status"] == 1) {
        await Future.delayed(const Duration(milliseconds: 500));
        await fetchProfileDetails();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.green,
              content: Text(
                t(
                  'profile_updated_successfully',
                  fallback: "Profile updated successfully",
                ),
              ),
            ),
          );
        }
      } else {
        String errorMsg = t(
          'failed_to_update_profile',
          fallback: "Failed to update profile",
        );
        if (response != null && response["response"]?["errors"] != null) {
          final errors = response["response"]["errors"] as List;
          if (errors.isNotEmpty) {
            errorMsg = errors.map((e) => e["message"]).join(", ");
          }
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(errorMsg), backgroundColor: Colors.red),
          );
        }
      }
    } catch (e) {
      debugPrint("❌ Error saving about info: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              t('error_updating_profile', fallback: "Error updating profile"),
            ),
          ),
        );
      }
    }
  }

  Widget earningsSummaryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(
                    t('total_earnings', fallback: "Total Earnings:  "),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  Text(
                    "\$$totalEarned",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF64BE43),
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () async {
                  String currentAvailability;
                  final perWeekStr =
                      memberInfo?["available_per_week"]?.toString() ??
                      memberInfo?["available per week"]?.toString();
                  final untilStr = memberInfo?["not_available_until"]
                      ?.toString();

                  bool isAvailable =
                      (untilStr == null ||
                      untilStr.isEmpty ||
                      untilStr == "null");

                  debugPrint(
                    '📅 Current availability state: is_available=${memberInfo?["is_available"]}, isAvailable=$isAvailable',
                  );

                  if (!isAvailable) {
                    if (untilStr.isNotEmpty && untilStr != "null") {
                      currentAvailability = "offline_until:$untilStr";
                      debugPrint(
                        '📅 Setting currentAvailability (offline): $currentAvailability',
                      );
                    } else {
                      currentAvailability = "offline_until:";
                      debugPrint(
                        '📅 Setting currentAvailability (offline no date)',
                      );
                    }
                  } else {
                    currentAvailability = perWeekStr ?? "";
                    debugPrint(
                      '📅 Setting currentAvailability (available): $currentAvailability',
                    );
                  }

                  final result = await showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => EditAboutSheet(
                      hourlyRate: hourlyRate,
                      availability: currentAvailability,
                      description: memberInfo?["member_overview"] ?? "",
                    ),
                  );

                  if (result != null && mounted) {
                    debugPrint(
                      '📅 Result from bottom sheet: ${result["availabilityValue"]}',
                    );
                    await _saveAboutInfo(
                      hourlyRate: result["hourlyRate"],
                      availabilityValue: result["availabilityValue"],
                      description: result["description"],
                    );

                    setState(() {
                      hourlyRate = result["hourlyRate"] ?? hourlyRate;
                      availabilityText =
                          result["availabilityDisplay"] ?? availabilityText;

                      // Update memberInfo locally to preserve state without reload
                      if (memberInfo != null) {
                        memberInfo!["member_hourly_rate"] =
                            result["hourlyRate"];
                        memberInfo!["member_overview"] = result["description"];

                        final String availabilityValue =
                            result["availabilityValue"]?.toString() ?? "";
                        if (availabilityValue.startsWith("offline_until:")) {
                          memberInfo!["is_available"] = "0";
                          memberInfo!["not_available_until"] = availabilityValue
                              .replaceAll("offline_until:", "");
                          memberInfo!["available_per_week"] = "";
                        } else {
                          memberInfo!["is_available"] = "1";
                          memberInfo!["not_available_until"] = "";
                          memberInfo!["available_per_week"] = availabilityValue;
                        }
                      }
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
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _circleStat(
                Icons.access_time_outlined,
                "\$ $hourlyRate",
                t('hourly_rate', fallback: "Hourly Rate"),
              ),
              _circleStat(
                Icons.verified_outlined,
                "$successRate%",
                t('success_rate', fallback: "Success Rate"),
              ),
              _circleStat(
                Icons.hourglass_empty_outlined,
                totalHours,
                t('total_hours', fallback: "Total Hours"),
              ),
            ],
          ),
          const SizedBox(height: 18),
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
                  Text(
                    t('jobs_completed', fallback: "Jobs Completed"),
                    style: const TextStyle(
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
          RichText(
            text: TextSpan(
              style: const TextStyle(fontSize: 13, color: Colors.black87),
              children: [
                TextSpan(
                  text: "${t('availability', fallback: "Availability:")}  ",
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
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 1),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.black87),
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
          tabs: [
            Tab(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 5,
                ),
                child: Text(t('education', fallback: 'Education')),
              ),
            ),
            Tab(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 5,
                ),
                child: Text(t('skills', fallback: 'Skills')),
              ),
            ),
            Tab(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 5,
                ),
                child: Text(t('my_experience', fallback: 'Experience')),
              ),
            ),
            Tab(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 5,
                ),
                child: Text(t('languages', fallback: 'Language')),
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
          Text(t('no_education_added', fallback: 'No education added yet')),
          const SizedBox(height: 10),
          _addButton(
            t('add_education', fallback: "+ Add Education"),
            () => _openAddEducation(),
          ),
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
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          edu["education_school"] ?? "",
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Row(
                          children: [
                            const Icon(
                              Icons.book,
                              size: 13,
                              color: Colors.black87,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              edu["education_degree"] ?? "",
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.black54,
                                fontWeight: FontWeight.w600,
                              ),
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
                              "${edu["education_from_year"]} - ${(edu["education_end_year"] == null || edu["education_end_year"].toString().isEmpty) ? t('present', fallback: "Present") : edu["education_end_year"]}",
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.black54,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        if (edu["education_area_of_study"] != null)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "${t('area_of_study:', fallback: "Area of study:")} ",
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Colors.black54,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  "${edu["education_area_of_study"]}",
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.black54,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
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
                  Column(
                    children: [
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
                      GestureDetector(
                        onTap: () {
                          final educationId = edu["education_id"]?.toString();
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
                  ),
                ],
              ),
            ),
          const SizedBox(height: 10),
          _addButton(
            t('add_education', fallback: "+ Add Education"),
            () => _openAddEducation(),
          ),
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
      if (mounted) {
        setState(() {});
      }
    }
  }

  Future<void> _openAddEducation() async {
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddEducationSheet(profileData: profileData!),
    );

    if (result == true) {
      await fetchProfileDetails();
      if (mounted) {
        setState(() {});
      }
    }
  }

  Future<void> _openEditExperienceSheet(Map<String, dynamic> exp) async {
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => EditExperienceSheet(experienceData: exp),
    );

    if (result == true) {
      await fetchProfileDetails();
      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              t(
                'experience_updated_successfully',
                fallback: "Experience updated successfully",
              ),
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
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
      if (mounted) {
        setState(() {});
      }
    }
  }

  Future<void> _openAddSkill() async {
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) =>
          AddSkillSheet(profileData: profileData, existingSkills: skills),
    );

    if (result != null && mounted) {
      setState(() {
        isLoading = true;
      });

      try {
        List<String> existingSkillIds = skills
            .map((skill) {
              return skill["skill_id"]?.toString() ?? "";
            })
            .where((id) => id.isNotEmpty)
            .toList();

        List<String> newSkillIds = List<String>.from(result["skill_ids"]);

        List<String> allSkillIds = [...existingSkillIds, ...newSkillIds];
        allSkillIds = allSkillIds.toSet().toList();

        debugPrint('📤 Existing skill IDs: $existingSkillIds');
        debugPrint('📤 New skill IDs: $newSkillIds');
        debugPrint('📤 All skill IDs to send: $allSkillIds');

        Map<String, dynamic> formData = {"skills": allSkillIds.join(',')};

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
          await Future.delayed(const Duration(milliseconds: 500));
          await fetchProfileDetails();

          if (mounted) {
            setState(() {
              isLoading = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  "${newSkillIds.length} ${t('skills_added_successfully', fallback: "skill(s) added successfully")}",
                ),
                backgroundColor: Colors.green,
              ),
            );
          }
        } else {
          if (mounted) {
            setState(() {
              isLoading = false;
            });

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  response?["message"] ??
                      t(
                        'failed_to_add_skills',
                        fallback: "Failed to add skills",
                      ),
                ),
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
              content: Text(
                "${t('error_adding_skills', fallback: "Error adding skills")}: ${e.toString()}",
              ),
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
      builder: (context) => AddLanguageSheet(profileData: profileData),
    );

    if (result != null && mounted) {
      setState(() {
        isLoading = true;
      });

      try {
        final languageId = result["language_id"];
        final proficiencyId = result["proficiency_id"];

        final response = await authUser.callApi(
          method: "POST",
          api: "/user/save_profile",
          extraQuery: {
            "originatesoft_lang": "en",
            "member_id": userSession.memberId,
            "for": "language",
          },
          data: {"language": languageId, "language_preference": proficiencyId},
        );

        if (response != null && response["status"] == 1) {
          await fetchProfileDetails();

          if (mounted) {
            setState(() {
              isLoading = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  "${result["language"]} ${t('added_successfully', fallback: "added successfully")}",
                ),
                backgroundColor: Colors.green,
              ),
            );
          }
        } else {
          if (mounted) {
            setState(() {
              isLoading = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  t(
                    'failed_to_add_language',
                    fallback: "Failed to add language",
                  ),
                ),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      } catch (e) {
        debugPrint("❌ Error adding language: $e");
        if (mounted) {
          setState(() {
            isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                t('error_adding_language', fallback: "Error adding language"),
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Widget _skillsTab() {
    if (skills.isEmpty) {
      return Column(
        children: [
          const SizedBox(height: 20),
          Text(t('no_skills_added', fallback: 'No skills added yet')),
          const SizedBox(height: 20),
          _addButton(t('add_skill', fallback: "+ Add Skill"), _openAddSkill),
          const SizedBox(height: 20),
        ],
      );
    }

    debugPrint('📊 Displaying ${skills.length} skills');

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        children: [
          const SizedBox(height: 4),
          ...skills.map((skill) => _skillTile(skill)),
          const SizedBox(height: 10),
          _addButton(t('add_skills', fallback: "+ Add Skills"), _openAddSkill),
        ],
      ),
    );
  }

  Widget _experienceTab() {
    if (experiences.isEmpty) {
      return Column(
        children: [
          const SizedBox(height: 20),
          Text(t('no_experience_added', fallback: 'No experience added yet')),
          const SizedBox(height: 10),
          _addButton(
            t('add_experience', fallback: "+ Add Experience"),
            () => _openAddExperience(),
          ),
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
                  Container(
                    height: 35,
                    width: 35,
                    decoration: const BoxDecoration(
                      color: Colors.blue,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.work,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          exp["employment_title"] ?? "",
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        if (exp["employment_company"] != null &&
                            exp["employment_company"]
                                .toString()
                                .trim()
                                .isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.business,
                                  size: 13,
                                  color: Colors.black54,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    exp["employment_company"].toString(),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (_getExperienceRole(exp).isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.badge_outlined,
                                  size: 13,
                                  color: Colors.black54,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    _getExperienceRole(exp),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.black54,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (_formatExperienceDuration(exp).isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 13,
                                  color: Colors.black54,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    _formatExperienceDuration(exp),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 2),
                        if (_getExperienceLocation(exp).isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.location_on_outlined,
                                  size: 13,
                                  color: Colors.black54,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    _getExperienceLocation(exp),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.black54,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (exp["employment_description"] != null &&
                            exp["employment_description"].toString().isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              _truncateDescription(
                                exp["employment_description"].toString(),
                                100,
                              ),
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Column(
                    children: [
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
                      GestureDetector(
                        onTap: () {
                          final employmentId =
                              exp["employment_id"]?.toString() ??
                              exp["id"]?.toString();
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
          _addButton(
            t('add_experience', fallback: "+ Add Experience"),
            () => _openAddExperience(),
          ),
        ],
      ),
    );
  }

  String _getExperienceLocation(Map<String, dynamic> exp) {
    String? city = exp["employment_city"]?.toString();
    if (city == null || city.isEmpty) {
      city = exp["city"]?.toString();
    }
    if (city == null || city.isEmpty) {
      city = exp["member_city"]?.toString();
    }

    String? country = exp["country_name"]?.toString();
    if (country == null || country.isEmpty) {
      country = exp["country"]?.toString();
    }
    if (country == null || country.isEmpty) {
      country = exp["employment_country"]?.toString();
    }

    List<String> locationParts = [];

    if (city != null && city.isNotEmpty && city != "null") {
      locationParts.add(city);
    }

    if (country != null && country.isNotEmpty && country != "null") {
      locationParts.add(country);
    }

    if (locationParts.isNotEmpty) {
      return locationParts.join(', ');
    }

    return "";
  }

  String _getExperienceRole(Map<String, dynamic> exp) {
    final role = exp["employment_role"]?.toString() ?? exp["role"]?.toString();
    if (role != null && role.isNotEmpty) {
      return _mapRoleToText(role);
    }
    return "";
  }

  String _mapRoleToText(String role) {
    const roleMap = {
      "1": "Intern",
      "2": "Individual Contributor",
      "3": "Lead",
      "4": "Manager",
      "5": "Executive",
      "6": "Owner",
    };
    return roleMap[role] ?? role;
  }

  String _truncateDescription(String description, int maxLength) {
    if (description.length <= maxLength) return description;
    return "${description.substring(0, maxLength)}...";
  }

  String _formatExperienceDuration(Map<String, dynamic> exp) {
    final bool currentlyWorking =
        exp["employment_is_working_on"]?.toString() == "1";

    String fromDate = _formatDate(exp["employment_from"]);

    if (fromDate.isEmpty) {
      fromDate = _formatDate(exp["from_date"]) ?? "";
      if (fromDate.isEmpty && exp["employment_from"] != null) {
        try {
          DateTime date = DateTime.parse(exp["employment_from"].toString());
          fromDate = DateFormat('MMM yyyy').format(date);
        } catch (e) {
          fromDate = exp["employment_from"].toString();
        }
      }
    }

    if (currentlyWorking) {
      if (fromDate.isNotEmpty && fromDate != "Invalid date") {
        return "$fromDate - ${t('present', fallback: "Present")}";
      }
      return t('present', fallback: "Present");
    } else {
      String toDate = _formatDate(exp["employment_to"]);

      if (toDate.isEmpty && exp["employment_to"] != null) {
        try {
          DateTime date = DateTime.parse(exp["employment_to"].toString());
          toDate = DateFormat('MMM yyyy').format(date);
        } catch (e) {
          toDate = exp["employment_to"].toString();
        }
      }

      if (fromDate.isEmpty && toDate.isEmpty) {
        return "";
      }

      if (fromDate.isEmpty) {
        return toDate;
      }

      if (toDate.isEmpty) {
        return fromDate;
      }

      return "$fromDate - $toDate";
    }
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null ||
        dateStr.isEmpty ||
        dateStr == "0000-00-00" ||
        dateStr == "null") {
      return "";
    }

    try {
      if (dateStr.contains('/')) {
        final parts = dateStr.split('/');
        if (parts.length >= 2) {
          final month = parts[0];
          String year = parts[1];
          if (year.length == 2) {
            year = '20$year';
          }
          final date = DateTime(int.parse(year), int.parse(month));
          return DateFormat('MMM yyyy').format(date);
        }
      } else {
        DateTime date = DateTime.parse(dateStr);
        return DateFormat('MMM yyyy').format(date);
      }
    } catch (e) {
      debugPrint('Error formatting date: $dateStr, error: $e');
      return dateStr;
    }
    return "";
  }

  void _confirmDeleteExperience(String employmentId, Map<String, dynamic> exp) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(t('delete_experience', fallback: "Delete Experience")),
        content: Text(
          t(
            'confirm_delete_experience',
            fallback: "Are you sure you want to delete this experience?",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t('cancel', fallback: "Cancel")),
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
                    SnackBar(
                      content: Text(
                        t(
                          'experience_deleted_successfully',
                          fallback: "Experience deleted successfully",
                        ),
                      ),
                    ),
                  );
                }
              } else {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        t(
                          'failed_to_delete_experience',
                          fallback: "Failed to delete experience",
                        ),
                      ),
                    ),
                  );
                }
              }
            },
            child: Text(
              t('delete', fallback: "Delete"),
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Future<bool> deleteExperience(String employmentId) async {
    final response = await authUser.callApi(
      method: "POST",
      api: "/user/save_profile",
      extraQuery: {
        "for": "delete_employment",
        "originatesoft_lang": "en",
        "member_id": userSession.memberId,
      },
      data: {"id": employmentId},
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
          Text(t('no_languages_added', fallback: 'No languages added yet')),
          const SizedBox(height: 10),
          _addButton(
            t('add_language', fallback: "+ Add Language"),
            () => _openAddLanguage(),
          ),
        ],
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        children: [
          for (final lang in languages) _languageTile(lang),
          const SizedBox(height: 12),
          _addButton(
            t('add_language', fallback: "+ Add Language"),
            () => _openAddLanguage(),
          ),
        ],
      ),
    );
  }

  String _resolveLanguageName(Map<String, dynamic> lang) {
    final directName = lang["language_name"];
    if (directName != null && directName.toString().trim().isNotEmpty) {
      return directName.toString();
    }

    final langId = lang["language_id"]?.toString();
    if (langId == null || languageOptions.isEmpty) {
      return t('unknown', fallback: "Unknown");
    }

    for (final option in languageOptions) {
      if (option["id"] == langId) {
        return option["name"] ?? t('unknown', fallback: "Unknown");
      }
    }

    return t('unknown', fallback: "Unknown");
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
          RichText(
            text: TextSpan(
              style: const TextStyle(fontSize: 13, color: Colors.black87),
              children: [
                TextSpan(text: text),
                TextSpan(
                  text: t('read_more', fallback: " Read More"),
                  style: const TextStyle(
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
          InkWell(
            onTap: () => _confirmDeleteSkill(skill),
            child: Container(
              padding: const EdgeInsets.all(0),
              child: const Icon(Icons.delete, color: Colors.red, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteSkill(Map<String, dynamic> skill) {
    final skillName = skill["skill_name"] ?? "this skill";

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(t('delete_skill', fallback: "Delete Skill")),
        content: Text(
          t(
            'confirm_delete_skill',
            fallback: "Are you sure you want to delete '$skillName'?",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t('cancel', fallback: "Cancel")),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteSkill(skill);
            },
            child: Text(
              t('delete', fallback: "Delete"),
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteSkill(Map<String, dynamic> skill) async {
    setState(() {
      isLoading = true;
    });

    try {
      String skillIdToDelete = skill["skill_id"]?.toString() ?? "";

      List<String> remainingSkillIds = skills
          .where((s) => s["skill_id"]?.toString() != skillIdToDelete)
          .map((s) => s["skill_id"]?.toString() ?? "")
          .where((id) => id.isNotEmpty)
          .toList();

      debugPrint('📤 Remaining skill IDs after delete: $remainingSkillIds');

      Map<String, dynamic> formData = {"skills": remainingSkillIds.join(',')};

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

      if (response != null && response["status"] == 1) {
        await Future.delayed(const Duration(milliseconds: 500));
        await fetchProfileDetails();

        if (mounted) {
          setState(() {
            isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                "${skill["skill_name"]} ${t('deleted_successfully', fallback: "deleted successfully")}",
              ),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        if (mounted) {
          setState(() {
            isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                t('failed_to_delete_skill', fallback: "Failed to delete skill"),
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint("❌ Error deleting skill: $e");
      if (mounted) {
        setState(() {
          isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              t('error_deleting_skill', fallback: "Error deleting skill"),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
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
          InkWell(
            onTap: () => _confirmDeleteLanguage(lang),
            child: const Icon(Icons.delete, color: Colors.red, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _activeTabWidget() {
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
    final memberName = memberInfo?["member_name"] ?? "";
    final memberHeading = memberInfo?["member_heading"] ?? "";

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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      t('about', fallback: "About"),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: Colors.black87,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (ctx) => Padding(
                            padding: EdgeInsets.only(
                              bottom: MediaQuery.of(ctx).viewInsets.bottom,
                              top: 25,
                            ),
                            child: EditBasicInfoSheet(
                              name: memberName,
                              designation: memberHeading,
                              countryCode:
                                  displayCountryCode?.toLowerCase() ?? "",
                              description: memberInfo?["member_overview"] ?? "",
                            ),
                          ),
                        ).then((result) {
                          if (result != null && mounted) {
                            _saveBasicInfo(
                              name: result["name"],
                              designation: result["designation"],
                              countryCode: result["countryFullCode"],
                              description: result["description"] ?? "",
                            );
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
                const SizedBox(height: 6),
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
            padding: const EdgeInsets.fromLTRB(15, 15, 15, 5),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t('about', fallback: "About"),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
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
                    child: Text(
                      t('close', fallback: "Close"),
                      style: const TextStyle(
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
    if (value == null || value.isEmpty) {
      return t('not_sure', fallback: "Not sure");
    }

    final normalized = value.toLowerCase();
    switch (normalized) {
      case "fulltime":
        return t('more_than_30_hrs', fallback: "More than 30 hrs/week");
      case "parttime":
        return t('less_than_30_hrs', fallback: "Less than 30 hrs/week");
      case "notsure":
        return t('not_sure', fallback: "Not sure");
      default:
        return value;
    }
  }

  Future<bool> deleteEducation(String educationId) async {
    final response = await authUser.callApi(
      method: "POST",
      api: "/user/save_profile",
      extraQuery: {"for": "delete_education"},
      data: {"id": educationId},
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
      data: {"id": memberLanguageId},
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
        Row(
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF33343A),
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
                      Color(0xFF833AB4),
                      Color(0xFFFD1D1D),
                      Color(0xFFFCB045),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  t('new', fallback: "New"),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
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
}

String? _mapAvailablePerWeekToKey(dynamic value) {
  if (value == null) return null;

  switch (value.toString()) {
    case "FullTime":
    case "40":
      return "FullTime";
    case "PartTime":
    case "20":
      return "PartTime";
    case "NotSure":
      return "NotSure";
    default:
      return null;
  }
}
