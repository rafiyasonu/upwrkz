import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upwrkz/features/authentication/presentation/pages/login.dart';
import 'package:upwrkz/features/project_screens_freelancer/presentation/pages/my_proposals.dart';
import '../../../features/profile/presentation/pages/edit_profile.dart';
import '../../../features/profile/presentation/pages/profile_employer.dart';
import '../../../features/project_screens_employer/presentation/pages/all_posting.dart';
import '../../../features/sidebar_menu_screens/presentation/pages/settings.dart';
import '../../routes/smooth_route.dart';
import '../../session/session.dart';
import '../../../Utils/auth_user.dart';

class ShowProfileSheet extends StatefulWidget {
  const ShowProfileSheet({super.key});

  // Static cache lives on the public widget class so it can be cleared externally
  static SidebarProfileModel? _cachedProfile;
  static String? _cachedMemberType;
  static bool _isFetching = false;

  /// Clears the static cache to force a reload the next time the sheet is shown
  static void clearCache() {
    _cachedProfile = null;
    _cachedMemberType = null;
    _isFetching = false;
  }

  @override
  State<ShowProfileSheet> createState() => _ShowProfileSheetState();
}

class _ShowProfileSheetState extends State<ShowProfileSheet> {
  final AuthUser _authUser = AuthUser();
  String? memberType;
  SidebarProfileModel? profile;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfileFromStorage();
  }

  Future<void> _loadProfileFromStorage() async {
    // Return cached data if available
    if (ShowProfileSheet._cachedProfile != null && ShowProfileSheet._cachedMemberType != null) {
      setState(() {
        profile = ShowProfileSheet._cachedProfile;
        memberType = ShowProfileSheet._cachedMemberType;
        isLoading = false;
      });
      return;
    }

    // Prevent multiple simultaneous fetches
    if (ShowProfileSheet._isFetching) return;

    ShowProfileSheet._isFetching = true;

    try {
      final prefs = await SharedPreferences.getInstance();

      // ✅ AUTHORITATIVE: member_type pref is always set correctly on login/register
      final storedMemberType = prefs.getString('member_type'); // 'F' = freelancer, 'E' or 'C' = employer
      final isFreelancerFromPrefs = storedMemberType == 'F';
      final isEmployerStr = isFreelancerFromPrefs ? '0' : '1';

      // ── STEP 1: Build best-effort profile from local storage immediately ──
      String name = '';
      String image = '';
      String designation = isFreelancerFromPrefs ? 'Freelancer' : 'Client';

      final memberDataString = prefs.getString('member_data');
      if (memberDataString != null && memberDataString.isNotEmpty) {
        try {
          final memberData = jsonDecode(memberDataString);
          if (memberData["status"] == 1 && memberData["response"] != null) {
            final responseData = memberData["response"];
            final userData = responseData.containsKey("data")
                ? responseData["data"]
                : responseData;

            name = userData['member_name']?.toString() ?? '';
            image = userData['logo']?.toString() ?? '';

            if (isFreelancerFromPrefs) {
              designation = userData['member_heading']?.toString().isNotEmpty == true
                  ? userData['member_heading'].toString()
                  : 'Freelancer';
            } else {
              designation = userData['profile_name']?.toString().isNotEmpty == true
                  ? userData['profile_name'].toString()
                  : (prefs.getString('organization_name') ?? 'Client');
            }
          }
        } catch (_) {}
      }

      // Fallback to individual pref keys if member_data had no name
      if (name.isEmpty) {
        name = prefs.getString('member_name') ?? '';
      }
      if (image.isEmpty) {
        image = prefs.getString('logo') ?? '';
      }

      // ── STEP 2: Show what we have right away ──
      final immediateProfile = SidebarProfileModel(
        name: name,
        designation: designation,
        image: image,
      );

      userSession.isFreelancer.value = isFreelancerFromPrefs;
      memberType = isEmployerStr;

      if (mounted) {
        setState(() {
          profile = immediateProfile;
          isLoading = false;
        });
      }

      // ── STEP 3: Silently refresh from API if name is still empty ──
      if (name.isEmpty) {
        print('📡 Name missing — fetching profile from API...');
        final apiResponse = await _authUser.callApi(
          method: "GET",
          api: "/user/get_profile",
        );

        if (apiResponse != null && apiResponse["status"] == 1) {
          final responseData = apiResponse["response"];
          final userData = responseData.containsKey("data")
              ? responseData["data"]
              : responseData;

          final apiName = userData['member_name']?.toString() ?? '';
          final apiImage = userData['logo']?.toString() ?? '';
          final apiDesignation = isFreelancerFromPrefs
              ? (userData['member_heading']?.toString().isNotEmpty == true
                  ? userData['member_heading'].toString()
                  : 'Freelancer')
              : (userData['profile_name']?.toString().isNotEmpty == true
                  ? userData['profile_name'].toString()
                  : (prefs.getString('organization_name') ?? 'Client'));

          final refreshedProfile = SidebarProfileModel(
            name: apiName,
            designation: apiDesignation,
            image: apiImage,
          );

          // Cache and update prefs for future opens
          await prefs.setString('member_data', jsonEncode(apiResponse));

          ShowProfileSheet._cachedProfile = refreshedProfile;
          ShowProfileSheet._cachedMemberType = isEmployerStr;

          if (mounted) {
            setState(() {
              profile = refreshedProfile;
            });
          }
          return;
        }
      }

      // Cache the immediate profile
      ShowProfileSheet._cachedProfile = immediateProfile;
      ShowProfileSheet._cachedMemberType = isEmployerStr;

    } catch (e) {
      print('❌ Error loading profile: $e');
      if (mounted) {
        setState(() => isLoading = false);
      }
    } finally {
      ShowProfileSheet._isFetching = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 20, bottom: 30),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          /// USER INFO

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: isLoading
                ? _buildSkeleton()
                : InkWell(
                onTap: () {
                  if (userSession.isFreelancer.value) {
                    Navigator.push(
                      context,
                      smoothRoute(const EditProfile()),
                    );
                  } else {
                    Navigator.push(
                      context,
                      smoothRoute(const ProfileEmployer()),
                    );
                  }
                },
                child: _buildProfileRow()),
          ),

          const SizedBox(height: 18),
          Divider(color: Colors.grey.shade300),
          const SizedBox(height: 6),

          _menuItem(icon: Icons.settings, title: "Settings",
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const Settings(),
                ),
              );
            },
          ),

          _menuItem(
            icon: Icons.description_outlined,
            title: "Projects",
            onTap: () {
              print('🟣 Projects tapped');
              print('🟣 memberType at click: $memberType');

              Navigator.pop(context);

              print('🟣 isFreelancer aat click: ${userSession.isFreelancer.value}');

              final targetPage = userSession.isFreelancer.value
                  ? const MyProposals()
                  : const AllPosting();

              Navigator.push(
                context,
                smoothRoute(targetPage),
              );
            },
          ),

          _menuItem(
            icon: Icons.logout,
            title: "Logout",
            iconColor: Colors.deepOrange,
            onTap: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.remove('member_data');
              await prefs.remove('member_type');
              await prefs.remove('profile_image');

              // Clear cache on logout
              ShowProfileSheet._cachedProfile = null;
              ShowProfileSheet._cachedMemberType = null;

              userSession.isFreelancer.value = false;

              Navigator.pop(context);
              Navigator.of(context).pushAndRemoveUntil(
                smoothRoute(const Login()),
                    (_) => false,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _menuItem({
    required IconData icon,
    required String title,
    Color iconColor = Colors.black,
    void Function()? onTap,
  }) {
    return ListTile(
      leading: Icon(icon, size: 26, color: iconColor),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
      onTap: onTap,
    );
  }

  /// PROFILE UI
  Widget _buildProfileRow() {
    return Row(
      children: [
        CircleAvatar(
          radius: 25,
          backgroundImage: profile?.image.isNotEmpty == true
              ? NetworkImage(profile!.image)
              : const AssetImage("assets/images/profileimg.png")
          as ImageProvider,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                profile?.name ?? "—",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                profile?.designation ?? "—",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// LOADING SKELETON
  Widget _buildSkeleton() {
    return Row(
      children: const [
        CircleAvatar(radius: 25, backgroundColor: Colors.black12),
        SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 14, width: 120,
                child: DecoratedBox(decoration: BoxDecoration(color: Colors.black12))),
            SizedBox(height: 6),
            SizedBox(height: 12, width: 90,
                child: DecoratedBox(decoration: BoxDecoration(color: Colors.black12))),
          ],
        ),
      ],
    );
  }
}

// SidebarProfileModel class (same as before)
class SidebarProfileModel {
  final String name;
  final String designation;
  final String image;

  SidebarProfileModel({
    required this.name,
    required this.designation,
    required this.image,
  });

  factory SidebarProfileModel.fromJson(Map<String, dynamic> json) {
    final memberInfo = json['memberInfo'];

    return SidebarProfileModel(
      name: memberInfo['member_name'] ?? '',
      designation: memberInfo['member_heading'] ?? '',
      image: memberInfo['logo'] ?? '',
    );
  }
}