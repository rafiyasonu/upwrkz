import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upwrkz/core/localization/t.dart';
import 'package:upwrkz/core/widgets/bottom_sheets/show_profile_sheet.dart';
import 'package:upwrkz/features/sidebar_menu_screens/presentation/pages/notification.dart';

import '../../../../Utils/auth_user.dart';
import '../../../../core/routes/smooth_route.dart';
import '../../../../core/session/session.dart';
import '../../../bottom_navigation/base_nav_screen.dart';

class ProfileEmployer extends StatefulWidget {
  const ProfileEmployer({Key? key}) : super(key: key);

  @override
  State<ProfileEmployer> createState() => _ProfileEmployerState();
}

class _ProfileEmployerState extends State<ProfileEmployer>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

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

  // Image upload related variables
  File? _pickedProfileImage;
  bool _isUploadingImage = false;
  final ImagePicker _picker = ImagePicker();

  String? organisationName;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _initializeProfile();
      await fetchProfileDetails(); // ✅ IMPORTANT
      if (mounted) setState(() {});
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

      if (mounted) {
        setState(() {
          _isInitialized = true;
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

  Future<void> fetchProfileDetails() async {
    if (!mounted) return;

    try {
      setState(() {
        isLoading = true; // ✅ START LOADING
      });

      if (userSession.memberId == null || userSession.memberId!.isEmpty) {
        debugPrint('❌ Cannot fetch profile: No member ID');
        return;
      }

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
        Navigator.pushReplacementNamed(context, '/login');
        return;
      }

      if (response != null && response["status"] == 1) {
        final data = response["response"]["data"];

        setState(() {
          profileData = data;
          memberInfo = data["memberInfo"];
          organisationName = data["organisation_name"];

          displayCountryCode = memberInfo?["country_code_short"];
          displayCountryName = memberInfo?["country_name"];
          profileImageUrl = memberInfo?["logo"];

          educations = List<Map<String, dynamic>>.from(
            memberInfo?["education"] ?? [],
          );

          experiences = List<Map<String, dynamic>>.from(
            memberInfo?["employment"] ?? [],
          );

          languages = List<Map<String, dynamic>>.from(
            memberInfo?["language"] ?? [],
          );

          portfolios = List<Map<String, dynamic>>.from(
            memberInfo?["portfolio"] ?? [],
          );

          isLoading = false; // ✅ STOP LOADING AFTER DATA
          _isFirstLoad = false;
        });
      } else {
        setState(() {
          isLoading = false;
          _isFirstLoad = false;
        });
      }
    } catch (e) {
      debugPrint("❌ Error fetching profile: $e");
      if (mounted) {
        setState(() {
          isLoading = false;
          _isFirstLoad = false;
        });
      }
    }
  }

  // Image upload methods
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
          toolbarColor: const Color(0xFF64BE43),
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
        api: "/user/edit_save_profile_employer",
        extraQuery: {"for": "logo", "originatesoft_lang": "en"},
        data: {"logo_data": base64},
      );

      if (response != null && response["status"] == 1) {
        setState(() {
          profileImageUrl = response["response"]["data"]["attachment"]["logo"];
          _pickedProfileImage =
              null; // Clear picked image after successful upload
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.green,
              content: Text(
                t(
                  'profile_photo_updated_successfully',
                  fallback: "Profile photo updated successfully",
                ),
              ),
            ),
          );
        }

        // Refresh profile details to get updated data
        await fetchProfileDetails();

        // 🔥 Sync with SharedPreferences
        if (profileImageUrl != null) {
          await _syncSharedPreferences(logo: profileImageUrl);
        }
      } else {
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
    } catch (e) {
      debugPrint('❌ Error uploading image: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              t(
                'error_updating_profile_photo',
                fallback: "Error updating profile photo",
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

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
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
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: () async {
              await fetchProfileDetails();

              if (mounted) {
                setState(() {});
              }
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(15, 10, 15, 20),
              child: Column(
                children: [
                  // Header with Back Button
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
                  // Profile Card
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
                ],
              ),
            ),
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
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
            child: ClipOval(child: _profileImageWidget()),
          ),
        ),
        Positioned(
          right: -2,
          bottom: -1,
          child: GestureDetector(
            onTap: _isUploadingImage ? null : _showProfileImagePicker,
            child: CircleAvatar(
              radius: 12,
              backgroundColor: const Color(0xFF64BE43),
              child: _isUploadingImage
                  ? const SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Icon(Icons.camera_alt, size: 14, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _profileImageWidget() {
    if (_pickedProfileImage != null) {
      return Image.file(_pickedProfileImage!, fit: BoxFit.cover);
    }

    if (profileImageUrl != null &&
        profileImageUrl!.isNotEmpty &&
        !profileImageUrl!.contains("default")) {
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
    final memberName = memberInfo?["member_name"] ?? "";
    final isEmployer = memberInfo?["is_employer"] == "1";

    final memberHeading = memberInfo?["member_heading"] ?? "";
    final organisation = organisationName ?? "";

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
                final isEmployer = memberInfo?["is_employer"] == "1";

                final memberName = memberInfo?["member_name"] ?? "";
                final memberHeading = memberInfo?["member_heading"] ?? "";
                final organisation = organisationName ?? "";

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
                      currentName: memberName,

                      // ✅ Prefill correct value
                      currentHeading: isEmployer ? organisation : memberHeading,

                      isEmployer: isEmployer,

                      onSave: (newName, newValue) {
                        setState(() {
                          memberInfo?["member_name"] = newName;

                          if (isEmployer) {
                            organisationName = newValue;
                          } else {
                            memberInfo?["member_heading"] = newValue;
                          }
                        });

                        _updateBasicInfo(newName, newValue, isEmployer);
                      },
                    ),
                  ),
                );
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

        /// ✅ SHOW ORGANIZATION FOR EMPLOYER
        Text(
          isEmployer
              ? (organisation.isNotEmpty
                    ? organisation
                    : t('no_organization', fallback: "No Organization"))
              : (memberHeading.isNotEmpty
                    ? memberHeading
                    : t('no_designation', fallback: "No Designation")),
          style: const TextStyle(
            fontSize: 13,
            color: Colors.black54,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Future<void> _updateBasicInfo(
    String name,
    String value,
    bool isEmployer,
  ) async {
    try {
      final Map<String, dynamic> body = {"name": name};

      if (isEmployer) {
        body["organization_name"] = value; // ✅ FIXED HERE
      } else {
        body["heading"] = value;
      }

      final response = await authUser.callApi(
        method: "POST",
        api: "/user/edit_save_profile_employer",
        extraQuery: {"for": "basic", "originatesoft_lang": "en"},
        data: body,
      );

      print("Request Body: $body");
      print("Response: $response");

      if (response != null && response["status"] == 1) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.green,
            content: Text(
              t(
                'profile_updated_successfully',
                fallback: 'Profile updated successfully',
              ),
            ),
          ),
        );

        await fetchProfileDetails();

        // 🔥 Sync with SharedPreferences
        await _syncSharedPreferences(
          name: name,
          organization: isEmployer ? value : null,
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              t(
                'failed_to_update_profile',
                fallback: 'Failed to update profile',
              ),
            ),
          ),
        );
      }
    } catch (e) {
      print("Error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t('error_updating_profile', fallback: 'Error updating profile'),
          ),
        ),
      );
    }
  }

  Future<void> _syncSharedPreferences({
    String? name,
    String? organization,
    String? logo,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      if (name != null) {
        await prefs.setString('member_name', name);
        await prefs.setString('name', name); // Sync both keys
      }
      if (organization != null) {
        await prefs.setString('profile_name', organization);
        await prefs.setString('organization_name', organization);
      }
      if (logo != null) {
        await prefs.setString('logo', logo);
      }

      final memberDataString = prefs.getString('member_data');
      if (memberDataString != null && memberDataString.isNotEmpty) {
        final memberData = jsonDecode(memberDataString);
        if (memberData["status"] == 1 && memberData["response"] != null) {
          final response = memberData["response"];

          // Handle both nested and flat structures
          final Map<String, dynamic> data =
              response.containsKey("data") ? response["data"] : response;

          if (name != null) {
            data["member_name"] = name;
            // For Freelancer, it's at response level too in some places
            if (!response.containsKey("data")) {
              response["member_name"] = name;
            }
          }
          if (organization != null) {
            data["profile_name"] = organization;
            data["organisation_name"] = organization;
          }
          if (logo != null) {
            data["logo"] = logo;
            if (!response.containsKey("data")) {
              response["logo"] = logo;
            }
          }

          await prefs.setString('member_data', jsonEncode(memberData));
          debugPrint('✅ Synced profile data to SharedPreferences');
        }
      }

      // 🔥 Update UserSession if possible
      if (name != null) {
        userSession.updateUserInfo(name: name);
      }

      // 🔥 Clear ShowProfileSheet cache to force reload
      ShowProfileSheet.clearCache();

    } catch (e) {
      debugPrint('❌ Error syncing SharedPreferences: $e');
    }
  }
}

// EditBasicInfoSheet remains the same
class EditBasicInfoSheet extends StatefulWidget {
  final String currentName;
  final String currentHeading;
  final Function(String, String) onSave;
  final bool isEmployer;

  const EditBasicInfoSheet({
    Key? key,
    required this.currentName,
    required this.currentHeading,
    required this.onSave,
    required this.isEmployer,
  }) : super(key: key);

  @override
  State<EditBasicInfoSheet> createState() => _EditBasicInfoSheetState();
}

class _EditBasicInfoSheetState extends State<EditBasicInfoSheet> {
  late TextEditingController _nameController;
  late TextEditingController _headingController;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentName);
    _headingController = TextEditingController(text: widget.currentHeading);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _headingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12),
            height: 4,
            width: 40,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              t('edit_basic_info', fallback: 'Edit Basic Info'),
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  SizedBox(
                    height: 50,
                    child: TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        hintText: t('full_name', fallback: 'Full Name'),
                        hintStyle: TextStyle(color: Colors.grey[400]),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFF64BE43),
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        isDense: true,
                      ),
                      validator: (value) {
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 50,
                    child: TextFormField(
                      controller: _headingController,
                      decoration: InputDecoration(
                        hintText: widget.isEmployer
                            ? t(
                                'organization_name',
                                fallback: 'Organization Name',
                              )
                            : t(
                                'designation_title',
                                fallback: 'Designation / Title',
                              ),
                        hintStyle: TextStyle(color: Colors.grey[400]),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFF64BE43),
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        isDense: true,
                      ),
                      validator: (value) {
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        final name = _nameController.text.trim();
                        final value = _headingController.text.trim();

                        if (name.isEmpty && value.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                t(
                                  'nothing_to_update',
                                  fallback: "Nothing to update",
                                ),
                              ),
                            ),
                          );
                          return;
                        }

                        widget.onSave(name, value);
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF64BE43),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        t('save_changes', fallback: 'Save Changes'),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
