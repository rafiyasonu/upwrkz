import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/features/profile_onboarding/presentation/pages/add_education.dart';
import 'package:upwrkz/features/profile_onboarding/presentation/pages/personal_details.dart';

import '../../../../Utils/auth_user.dart';
import '../../../../core/widgets/buttons/full_width_button.dart';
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

                  const Text(
                    "Education",
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),

                  const Spacer(),

                  TextButton(
                    style: TextButton.styleFrom(
                      overlayColor: Colors.transparent, // removes splash shadow
                      splashFactory: NoSplash.splashFactory, // optional: removes ripple completely
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              PersonalDetails(profileData: widget.profileData),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.black12),
                      ),
                      child: const Text(
                        "Skip",
                        style: TextStyle(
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
                                "05",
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
                              widthFactor: 0.85, // progress value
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

              /// ADD EDUCATION FIELD
              GestureDetector(
                onTap: () async {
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
                child: Container(
                  width: double.infinity,
                  padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.add, color: Colors.black54),
                      SizedBox(width: 10),
                      Text(
                        "Add Education",
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.black54,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 15),

              /// LIST
              Expanded(
                child: ListView.separated(
                  itemCount: educationList.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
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
        bottomNavigationBar:  Padding(
          padding: const EdgeInsets.fromLTRB(15, 0, 15, 20),
          child: FullWidthButton(
            title: "Continue",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PersonalDetails(
                    profileData: widget.profileData,
                  ),
                ),
              );
            },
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

                Text(
                  edu["school"] ?? "",
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                Text(
                  edu["degree"] ?? "",
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  "${edu["from_year"] ?? ""} - ${(edu["end_year"] == null || edu["end_year"].toString().isEmpty) ? "Present" : edu["end_year"]}",
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black54,
                  ),
                ),

                if (edu["area_of_study"] != null)
                  Row(
                    children: [
                      Text(
                        "Area of study:",
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black54,
                          fontWeight: FontWeight.w600
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "${edu["area_of_study"]}",
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),

                if (edu["description"] != null &&
                    edu["description"].toString().isNotEmpty)
                  Text(
                    edu["description"],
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
                            (e) =>
                        e["id"].toString() ==
                            updatedEdu["id"].toString(),
                      );
                      if (idx != -1) {
                        educationList[idx] =
                        Map<String, dynamic>.from(updatedEdu);
                      }
                    });
                  }
                },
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

              const SizedBox(height: 10),

              /// DELETE
              GestureDetector(
                onTap: () {
                  final educationId = educationList[index]["id"].toString();
                  _confirmDeleteEducation(educationId, index);
                },
                child: const Icon(Icons.delete, size: 18, color: Colors.red),
              ),
            ],
          )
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
