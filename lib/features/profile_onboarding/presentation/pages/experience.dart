import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/localization/t.dart';
import 'package:upwrkz/features/profile_onboarding/presentation/pages/add_education.dart';
import 'package:upwrkz/features/profile_onboarding/presentation/pages/education.dart';

import '../../../../Utils/auth_user.dart';
import '../../../../core/routes/smooth_route.dart';
import '../../../../core/widgets/buttons/full_width_button.dart';
import '../../../../core/widgets/buttons/two_action_button.dart';
import 'add_experience.dart';

class Experience extends StatefulWidget {
  final Map<String, dynamic> profileData;
  const Experience({super.key, required this.profileData});

  @override
  State<Experience> createState() => _ExperienceState();
}
class _ExperienceState extends State<Experience> {

  late List experiences;

  void _confirmDelete(String experienceId, int index) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(t('delete_experience', fallback: "Delete Experience")),
        content: Text(
          t('confirm_delete_experience', fallback: "Are you sure you want to delete this experience?"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t('cancel', fallback: "Cancel")),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);

              final success = await deleteExperience(experienceId);

              if (success) {
                setState(() {
                  experiences.removeAt(index);
                  widget.profileData['experience'] = experiences;
                  widget.profileData['experiences'] = experiences;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(t('experience_deleted_successfully', fallback: "Experience deleted successfully")),
                  ),
                );
              }
              else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(t('failed_to_delete_experience', fallback: "Failed to delete experience")),
                  ),
                );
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

  @override
  void initState() {
    super.initState();

    final raw =
        widget.profileData['experience'] ??
            widget.profileData['experiences'];

    experiences = raw is List
        ? List.from(raw)
        : raw is Map
        ? [raw]
        : [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Color(0xFFF6F4F1),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 2),
            child: Column(
              children: [
                /// TOP BAR
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => Navigator.pop(context),
                    ),

                    const SizedBox(width: 0),

                    Text(
                      t('experience', fallback: "Experience"),
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                      ),
                    ),

                    const Spacer(),

                    TextButton(
                      style: TextButton.styleFrom(
                        overlayColor: Colors.transparent,
                        splashFactory: NoSplash.splashFactory,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          smoothRoute(Education(
                            profileData: widget.profileData,
                          ),),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.black12),
                        ),
                        child: Text(
                          t('skip', fallback: "Skip"),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF64BE43),
                          ),
                        ),
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 25),

                /// STEP INDICATOR
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          /// 01 CIRCLE
                          Container(
                            height: 28,
                            width: 28,
                            decoration: const BoxDecoration(
                              color: Color(0xFF4C9C2F),
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: Padding(
                                padding: EdgeInsets.all(2),
                                child: Text(
                                  "04",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(width: 8),

                          const Text(
                            "/",
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF4C9C2F),
                            ),
                          ),

                          const SizedBox(width: 8),

                          /// 04 CIRCLE
                          Container(
                            height: 28,
                            width: 28,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Color(0xFF4C9C2F),
                                width: 1.5,
                              ),
                            ),
                            child: const Center(
                              child: Padding(
                                padding: EdgeInsets.all(2),
                                child: Text(
                                  "06",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF4C9C2F),
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      /// PROGRESS BAR
                      ClipRRect(
                        borderRadius: BorderRadius.circular(30),
                        child: SizedBox(
                          height: 5,
                          child: Stack(
                            children: [
                              /// Background
                              Container(
                                width: double.infinity,
                                color: Colors.grey.shade300,
                              ),

                              /// Gradient Progress
                              FractionallySizedBox(
                                widthFactor: 0.68, // progress value
                                child: Container(
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Color(0xFF255812),
                                        Color(0xFF4FBE27),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 35),

                /// ADD EXPERIENCE FIELD
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                        context,
                        smoothRoute(AddExperience(profileData: widget.profileData),)
                    );
                  },
                  child: Container(
                    height: 50,
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.add, size: 20),
                        const SizedBox(width: 10),
                        Text(
                          t('add_experience', fallback: "Add Experience"),
                          style: const TextStyle(
                            fontSize: 15,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                /// EXPERIENCE LIST
                Expanded(
                  child: ListView.separated(
                    itemCount: experiences.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {

                      final exp = experiences[index];
                      final String experienceId = exp['id'].toString();

                      final String title = exp['title'] ?? '';
                      final String company = exp['company'] ?? '';
                      final String city = exp['city'] ?? '';
                      final String country = exp['country'] ?? '';
                      final String location =
                      [city, country].where((e) => e.isNotEmpty).join(', ');

                      final bool currentlyWorking =
                          exp['employment_is_working_on'] == 1 ||
                              exp['employment_is_working_on'] == "1" ||
                              exp['employment_is_working_on'] == true;

                      final int? fromMonth =
                      int.tryParse(exp['frommonth']?.toString() ?? '');
                      final int? toMonth =
                      int.tryParse(exp['tomonth']?.toString() ?? '');

                      final String start =
                          "${monthName(fromMonth)} ${exp['fromyear'] ?? ''}";
                      final String end = currentlyWorking
                          ? t('present', fallback: "Present")
                          : "${monthName(toMonth)} ${exp['toyear'] ?? ''}";

                      return _experienceCard(
                        title: title,
                        company: company,
                        duration: "$start - $end",
                        location: location,
                        role: exp['role'] ?? '',
                        description: exp['description'] ?? '',
                        onEdit: () {
                          Navigator.push(
                              context,
                              smoothRoute(AddExperience(
                                profileData: widget.profileData,
                                experienceData: exp,
                              ),)
                          );
                        },
                        onDelete: () => _confirmDelete(experienceId, index),
                      );
                    },
                  ),
                ),


              ],
            ),
          ),

        ),
        /// CONTINUE BUTTON
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.fromLTRB(15, 0, 15, 20),
          child: SizedBox(
            width: double.infinity,
            child: FullWidthButton(
              title: t('continue', fallback: "Continue"),
              onTap: () {
                Navigator.push(
                  context,
                  smoothRoute(Education(profileData: widget.profileData)),
                );
              },
            ),
          ),
        )
    );
  }

  Widget _experienceCard({
    required String title,
    required String company,
    required String duration,
    required String location,
    required String role,
    required String description,
    required VoidCallback onEdit,
    required VoidCallback onDelete,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          /// COMPANY LOGO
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

                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 2),

                Text(
                  "$company${role.isNotEmpty ? ' | $role' : ''}",
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  duration,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),

                const SizedBox(height: 2),

                Text(
                  "$location",
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),

                if (description.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.black45,
                      height: 1.3,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),

          /// ACTION ICONS
          Column(
            children: [

              /// EDIT
              GestureDetector(
                onTap: onEdit,
                child: Container(
                  height: 30,
                  width: 30,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9), // light green background
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(
                    Icons.edit,
                    size: 16,
                    color: Color(0xFF64BE43), // green icon
                  ),
                ),
              ),

              const SizedBox(height: 8),

              /// DELETE
              GestureDetector(
                onTap: onDelete,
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
    );
  }

}
String monthName(int? month) {
  const months = [
    '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];
  if (month == null || month < 1 || month > 12) return '';
  return months[month];
}

Future<bool> deleteExperience(String experienceId) async {
  final authUser = AuthUser();

  final response = await authUser.callApi(
    method: "POST",
    api: "/user/save_profile",
    extraQuery: {
      "for": "delete_employment",
    },
    data: {
      "id": experienceId,
    },
  );

  return response != null &&
      response["status"] == 1 &&
      response["response"]?["data"]?["status"] == 1;
}