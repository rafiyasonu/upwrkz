import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/features/profile_onboarding/presentation/pages/add_education.dart';

import '../../../../Utils/auth_user.dart';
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
        title: const Text("Delete Experience"),
        content: const Text(
          "Are you sure you want to delete this experience?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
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
                  const SnackBar(
                    content: Text("Experience deleted successfully"),
                  ),
                );
              }
              else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Failed to delete experience"),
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
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const SizedBox(height: 12),

              const Text(
                "Experience",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 5),
              Container(height: 1, color: Colors.black12),
              const SizedBox(height: 20),

              /// ---------- EXPERIENCE LIST ----------
              Expanded(
                child: ListView.separated(
                  itemCount: experiences.length + 1, // 👈 +1 for buttons
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {

                    // 👉 LAST ITEM → ACTION BUTTONS
                    if (index == experiences.length) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 20, bottom: 0),
                        child: TwoActionButtons(
                          leftText: "+ Add More",
                          rightText: "Continue",
                          onLeftTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    AddExperience(profileData: widget.profileData),
                              ),
                            );
                          },
                          onRightTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    AddEducation(profileData: widget.profileData),
                              ),
                            );
                          },
                        ),
                      );
                    }

                    // 👉 NORMAL EXPERIENCE ITEM
                    final exp = experiences[index];
                    final String experienceId = exp['id'].toString();

                    final String title = exp['title'] ?? '';
                    final String company = exp['company'] ?? '';
                    final String city = exp['city'] ?? '';
                    final String country = exp['country'] ?? '';
                    final String location =
                    [city, country].where((e) => e.isNotEmpty).join(', ');

                    final String role = exp['role'] ?? '';
                    final String description = exp['description'] ?? '';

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
                        ? "Present"
                        : "${monthName(toMonth)} ${exp['toyear'] ?? ''}";

                    return _experienceCard(
                      title: title,
                      company: company,
                      duration: "$start - $end",
                      location: location,
                      role: role,
                      description: description,
                      onEdit: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AddExperience(
                              profileData: widget.profileData,
                              experienceData: exp,
                            ),
                          ),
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
  })
 {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(width: 8),

                    // Vertical Divider
                    Container(
                      height: 14, // match text height
                      width: 1,
                      color: Colors.black26,
                    ),

                    const SizedBox(width: 8),

                    Text(
                      company,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black87,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 14, color: Colors.black54),
                    const SizedBox(width: 4),
                    Text(
                      duration,
                      style: const TextStyle(fontSize: 13, color: Colors.black54),
                    ),

                  ],
                ),
                const SizedBox(height: 1),
                Row(
                  children: [
                    if (location.trim().isNotEmpty) ...[
                      Row(
                        children: [
                          const Icon(Icons.location_on, size: 15, color: Colors.black54),
                          const SizedBox(width: 3),
                          Text(
                            location,
                            style: const TextStyle(fontSize: 13, color: Colors.black54),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(width: 10),
                    if (role.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      if (role.isNotEmpty) ...[
                        Flexible(
                          child: Row(
                            children: [
                              const Text(
                                "Role: ",
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black54,
                                ),
                              ),
                              Flexible(
                                child: Text(
                                  role,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.black54,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                    ],
                  ],
                ),

                if (description.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.black54,
                      height: 1.4,
                    ),
                  ),
                ],

              ],
            ),
          ),

          Column(
            children: [
              GestureDetector(
                onTap: onEdit,
                child: const Icon(Icons.edit, size: 18, color: Colors.green),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: onDelete,
                child: const Icon(Icons.delete, size: 18, color: Colors.red),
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