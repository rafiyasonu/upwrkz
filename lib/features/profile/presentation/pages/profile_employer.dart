import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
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

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);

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

        profileData = data;
        memberInfo = data["memberInfo"];
        displayCountryCode = memberInfo?["country_code_short"];
        displayCountryName = memberInfo?["country_name"];

        hourlyRate = memberInfo?["member_hourly_rate"]?.toString() ?? "0";

        profileImageUrl = memberInfo?["logo"];

        educations = List<Map<String, dynamic>>.from(
          memberInfo?["education"] ?? [],
        );

        experiences = List<Map<String, dynamic>>.from(
          memberInfo?["employment"] ?? [],
        );

        final apiSkills = memberInfo?["skills"] ?? [];

        if (apiSkills.isNotEmpty) {
          skills = apiSkills.map((skill) {
            String skillName = skill["skill_name"]?.toString() ?? "";
            String skillId = skillNameToIdMap[skillName] ?? "";
            return {"skill_name": skillName, "skill_id": skillId};
          }).toList();
        } else {
          skills = [];
        }

        languages = List<Map<String, dynamic>>.from(
          memberInfo?["language"] ?? [],
        );

        portfolios = List<Map<String, dynamic>>.from(
          memberInfo?["portfolio"] ?? [],
        );
      }
    } catch (e) {
      debugPrint("❌ Error fetching profile: $e");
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
          toolbarTitle: 'Crop Photo',
          toolbarColor: const Color(0xFF64BE43),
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
          profileImageUrl = response["response"]["data"]["attachment"]["logo"];
          _pickedProfileImage = null; // Clear picked image after successful upload
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Profile photo updated successfully")),
          );
        }

        // Refresh profile details to get updated data
        await fetchProfileDetails();
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Failed to update profile photo")),
          );
        }
      }
    } catch (e) {
      debugPrint('❌ Error uploading image: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Error updating profile photo")),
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

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                  : const Icon(
                Icons.camera_alt,
                size: 14,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _profileImageWidget() {
    // Show picked image temporarily while uploading
    if (_pickedProfileImage != null) {
      return Image.file(
        _pickedProfileImage!,
        fit: BoxFit.cover,
      );
    }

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
    final memberName = memberInfo?["member_name"] ?? "";
    final memberHeading = memberInfo?["member_heading"] ?? "";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                memberName.isNotEmpty ? memberName : "No Name",
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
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
                        top: 25
                    ),
                    child: EditBasicInfoSheet(
                      currentName: memberName,
                      currentHeading: memberHeading,
                      onSave: (newName, newHeading) {
                        setState(() {
                          if (memberInfo != null) {
                            memberInfo!["member_name"] = newName;
                            memberInfo!["member_heading"] = newHeading;
                          }
                        });
                        _updateBasicInfo(newName, newHeading);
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
        Text(
          memberHeading.isNotEmpty ? memberHeading : "No Designation",
          style: const TextStyle(
            fontSize: 13,
            color: Colors.black54,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Future<void> _updateBasicInfo(String name, String heading) async {
    try {
      final response = await authUser.callApi(
        method: "POST",
        api: "/user/edit_save_profile",
        extraQuery: {
          "for": "basic",
          "originatesoft_lang": "en",
        },
        data: {
          "name": name,
          "heading": heading,
        },
      );

      if (response != null && response["status"] == 1) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile updated successfully')),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to update profile')),
          );
        }
      }
    } catch (e) {
      debugPrint('Error updating basic info: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating profile: $e')),
        );
      }
    }
  }
}

// EditBasicInfoSheet remains the same
class EditBasicInfoSheet extends StatefulWidget {
  final String currentName;
  final String currentHeading;
  final Function(String, String) onSave;

  const EditBasicInfoSheet({
    Key? key,
    required this.currentName,
    required this.currentHeading,
    required this.onSave,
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
          const Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              'Edit Basic Info',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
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
                        hintText: 'Full Name',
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
                          borderSide: const BorderSide(color: Color(0xFF64BE43)),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        isDense: true,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your name';
                        }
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
                        hintText: 'Designation / Title',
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
                          borderSide: const BorderSide(color: Color(0xFF64BE43)),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        isDense: true,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your designation';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          widget.onSave(
                            _nameController.text.trim(),
                            _headingController.text.trim(),
                          );
                          Navigator.pop(context);
                        }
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
                      child: const Text(
                        'Save Changes',
                        style: TextStyle(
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