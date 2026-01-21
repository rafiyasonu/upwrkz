import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/features/profile_onboarding/presentation/pages/add_education.dart';
import 'package:upwrkz/features/profile_onboarding/presentation/pages/personal_details.dart';

import '../../../../Utils/auth_user.dart';
import '../../../../core/widgets/buttons/two_action_button.dart';

class Education extends StatefulWidget {
  final Map<String, dynamic> profileData;
  const Education({super.key, required this.profileData});

  @override
  State<Education> createState() => _EducationState();
}

class _EducationState extends State<Education> {
  late List<Map<String, dynamic>> educationList;

  void _confirmDeleteEducation(String educationId, int index) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Education"),
        content: const Text(
          "Are you sure you want to delete this education?",
        ),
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
                  educationList.removeAt(index);

                  // 🔥 KEEP PROFILE DATA IN SYNC
                  widget.profileData['education'] = educationList;
                  widget.profileData['educations'] = educationList; // optional (API-safe)
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Education deleted successfully"),
                  ),
                );
              }
              else {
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

  @override
  void initState() {
    super.initState();

    final edu = widget.profileData["education"];
    educationList = edu == null
        ? []
        : edu is List
        ? List<Map<String, dynamic>>.from(edu)
        : [Map<String, dynamic>.from(edu)];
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
                "Education",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),

              const SizedBox(height: 5),
              Container(height: 1, color: Colors.black12),
              const SizedBox(height: 20),

              /// ===== LIST =====
              Expanded(
                child: ListView.separated(
                  itemCount: educationList.length + 1, // 👈 +1 for buttons
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {

                    /// 👉 LAST ITEM → ACTION BUTTONS
                    if (index == educationList.length) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 20),
                        child: TwoActionButtons(
                          leftText: "+ Add More",
                          rightText: "Continue",
                          onLeftTap: () async {
                            final newEdu = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    AddEducation(profileData: widget.profileData),
                              ),
                            );

                            if (newEdu != null) {
                              setState(() => educationList.add(newEdu));
                            }
                          },
                          onRightTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    PersonalDetails(profileData: widget.profileData),
                              ),
                            );
                          },
                        ),
                      );
                    }

                    /// 👉 NORMAL EDUCATION ITEM
                    return _educationCard(
                      context,
                      educationList[index],
                      index,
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

  /// ===== CARD =====
  Widget _educationCard(
      BuildContext context,
      Map<String, dynamic> edu,
      int index,
      ) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(16),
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
                Text(
                  edu["school"] ?? "",
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  edu["degree"] ?? "",
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black54,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Text(
                        "${edu["from_year"] ?? ""} - "
                            "${(edu["end_year"] == null || edu["end_year"].toString().isEmpty) ? "Present" : edu["end_year"]}",
                        style: const TextStyle(fontSize: 13, color: Colors.black54),
                    ),
                    const SizedBox(width: 15),
                    if (edu["area_of_study"] != null)
                      Row(
                        children: [
                          Text(
                            "Area of study:  " ,
                            style:
                            const TextStyle(fontSize: 13, color: Colors.black54, fontWeight: FontWeight.w600,),
                          ),
                          Text(
                            "${edu["area_of_study"]}",
                            style:
                            const TextStyle(fontSize: 13, color: Colors.black54),
                          ),
                        ],
                      ),
                  ],
                ),
                if (edu["description"] != null &&
                    edu["description"].toString().isNotEmpty)
                  Text(
                    edu["description"],
                    style:
                    const TextStyle(fontSize: 13, color: Colors.black54),
                  ),
              ],
            ),
          ),

          /// ✏️ EDIT
          Column(
            children: [
              GestureDetector(
                onTap: () async {
                  final updatedEdu = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddEducation(
                        profileData: widget.profileData,
                        educationData: educationList[index],
                      ),
                    ),
                  );

                  if (updatedEdu != null) {
                    setState(() {
                      final idx = educationList.indexWhere(
                            (e) => e["id"].toString() == updatedEdu["id"].toString(),
                      );
                      if (idx != -1) {
                        educationList[idx] =
                        Map<String, dynamic>.from(updatedEdu);
                      }
                    });
                  }
                },
                child: const Icon(Icons.edit, size: 18, color: Colors.green),
              ),

              const SizedBox(height: 8),

              GestureDetector(
                onTap: () {
                  final educationId = educationList[index]["id"].toString();
                  _confirmDeleteEducation(educationId, index);
                },
                child: const Icon(Icons.delete, size: 18, color: Colors.red),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Future<bool> deleteEducation(String educationId) async {
  final authUser = AuthUser();

  final response = await authUser.callApi(
    method: "POST",
    api: "/user/save_profile",
    extraQuery: {
      "for": "delete_education",
    },
    data: {
      "id": educationId,
    },
  );

  return response != null &&
      response["status"] == 1 &&
      response["response"]?["data"]?["status"] == 1;
}
