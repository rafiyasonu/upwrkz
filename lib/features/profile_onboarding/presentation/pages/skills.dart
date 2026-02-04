import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';

import 'package:upwrkz/core/constants/colors.dart';
import '../../../../Utils/auth_user.dart';
import '../../../../core/widgets/buttons/full_width_button.dart';
import '../../../freelancer_list/data/models/freelancer_filter_model.dart';
import 'add_experience.dart';

class Skills extends StatefulWidget {
  final Map<String, dynamic> profileData;
  const Skills({super.key, required this.profileData,});

  @override
  State<Skills> createState() => _SkillsState();
}

class _SkillsState extends State<Skills> {
  bool isSkillExpanded = false;
  static const int maxCollapsedSkills = 3;
  bool isSuggestedExpanded = false;
  static const int maxCollapsedSuggested = 6; // you can change this

  final TextEditingController skillController = TextEditingController();

  List<Skill> allSkills = [];
  List<Skill> selectedSkills = [];

  bool isLoading = true;
  final AuthUser authUser = AuthUser();

  void skipAndNext() {
    final updatedProfileData = {
      ...widget.profileData,
      "skills": [], // no skills selected
    };

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddExperience(profileData: updatedProfileData),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    fetchSkills();
  }
  Future<void> fetchSkills() async {
    try {
      final apiResult = await authUser.callApi(
        method: "GET",
        api: "/project/postproject_option",
        extraQuery: {
          "member_id": "135",
          "originatesoft_lang": "en",
        },
      );

      // 🔍 Debug types
      debugPrint("🧪 apiResult type = ${apiResult.runtimeType}");

      final Map<String, dynamic> decoded =
      apiResult is String ? jsonDecode(apiResult) : apiResult;

      final Map<String, dynamic> response = decoded['response'];
      final Map<String, dynamic> data = response['data'];

      final List skillsJson = data['all_skills'];

      setState(() {
        allSkills = skillsJson
            .map((e) => Skill.fromJson(e as Map<String, dynamic>))
            .toList();
        isLoading = false;
      });

      debugPrint("✅ Skills loaded: ${allSkills.length}");
    } catch (e, s) {
      debugPrint("❌ Fetch skills error: $e");
      debugPrintStack(stackTrace: s);
      setState(() => isLoading = false);
    }
  }

  Future<void> saveSkillsAndNext() async {
    // ✅ If no skills selected → just move forward
    if (selectedSkills.isEmpty) {
      skipAndNext();
      return;
    }

    // ✅ If skills selected → save them
    final skillIds = selectedSkills.map((e) => e.id).join(',');

    final response = await authUser.callApi(
      method: "POST",
      api: "/user/save_profile",
      data: {
        "skills": skillIds,
      },
      extraQuery: {
        "for": "skills",
      },
    );

    if (response?["status"] == 1) {
      final updatedProfileData = {
        ...widget.profileData,
        "skills": selectedSkills.map((e) => e.id).toList(),
      };

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AddExperience(profileData: updatedProfileData),
        ),
      );
    }
  }

  @override
  void dispose() {
    skillController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          child: isLoading
              ? const Center(child: CircularProgressIndicator(color: AppColors.primary,))
              : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // ⬅ Back Button
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(6, 0, 0, 0),
                        child: Icon(Icons.arrow_back_ios, size: 18, color: Colors.black),
                      ),
                    ),
                  ),

                  // // ➡ Skip Button
                  // GestureDetector(
                  //   onTap: skipAndNext,
                  //   child: const Text(
                  //     "Skip",
                  //     style: TextStyle(
                  //       color: AppColors.primary,
                  //       fontSize: 14,
                  //       fontWeight: FontWeight.w600,
                  //     ),
                  //   ),
                  // ),
                ],
              ),
              const SizedBox(height: 0),
              // Top Step Indicator
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Text(
                              "3",
                              style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Padding(
                            padding: const EdgeInsetsDirectional.fromSTEB(0, 5, 0, 0),
                            child: const Text(
                              "/",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Padding(
                            padding: const EdgeInsetsDirectional.fromSTEB(0, 10, 0, 0),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                color: Colors.blueGrey,
                                shape: BoxShape.circle,
                              ),
                              child: const Text(
                                "4",
                                style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const Center(
                        child: Text(
                          "Add your skills",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                        ),
                      ),

                      const SizedBox(height: 20),

                      /// 🔍 TYPEAHEAD SKILLS
                      TypeAheadField<Skill>(
                        controller: skillController, // ✅ IMPORTANT
                        suggestionsCallback: (pattern) {
                          return allSkills
                              .where((skill) =>
                          skill.name.toLowerCase().contains(pattern.toLowerCase()) &&
                              !selectedSkills.any((s) => s.id == skill.id))
                              .toList();
                        },

                        builder: (context, controller, focusNode) {
                          return TextField(
                            controller: controller, // this is now skillController
                            focusNode: focusNode,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: Colors.white,
                              labelText: "Add skills",
                              floatingLabelBehavior: FloatingLabelBehavior.never,
                              labelStyle: const TextStyle(color: Colors.grey, fontSize: 14),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30),
                                borderSide: const BorderSide(color: Colors.black12, width: 1),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30),
                                borderSide: const BorderSide(color: Colors.black12, width: 1),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30),
                                borderSide: const BorderSide(color: Colors.black12, width: 1),
                              ),
                              contentPadding:
                              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            ),
                          );
                        },

                        itemBuilder: (context, skill) {
                          return Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(skill.name),
                          );
                        },

                        onSelected: (skill) {
                          setState(() {
                            selectedSkills.add(skill);
                          });

                          // ✅ CLEAR SEARCH FIELD AFTER SELECTION
                          skillController.clear();
                        },

                        decorationBuilder: (context, child) {
                          return Material(
                            elevation: 4,
                            borderRadius: BorderRadius.circular(12),
                            color: Colors.white,
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxHeight: 185, // 👈 adjust height here
                                ),
                            child: child,
                              )
                          );
                        },
                      ),

                      const SizedBox(height: 12),

                      _buildSelectedSkills(),


                      const SizedBox(height: 5),

                      /// ⭐ SUGGESTED SKILLS (first 8 from API)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: const Text(
                          "Suggested skills",
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      _buildSuggestedSkills(),

                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),

              /// ➡ NEXT
              Padding(
                padding: const EdgeInsetsGeometry.fromSTEB(0, 20, 0, 0),
                child: FullWidthButton(
                  title: "Next",
                  onTap: saveSkillsAndNext,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectedSkills() {
    if (selectedSkills.isEmpty) return const SizedBox.shrink();

    // Auto-collapse if skills drop below threshold
    if (selectedSkills.length <= maxCollapsedSkills && isSkillExpanded) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() {
          isSkillExpanded = false;
        });
      });
    }

    final skillsToShow = isSkillExpanded
        ? selectedSkills
        : selectedSkills.take(maxCollapsedSkills).toList();

    final remainingCount =
    selectedSkills.length > maxCollapsedSkills
        ? selectedSkills.length - maxCollapsedSkills
        : 0;

    return Align(
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 0,
            children: [
              // Skill chips
              for (var skill in skillsToShow)
                InputChip(
                  label: Text(skill.name),
                  onDeleted: () {
                    setState(() {
                      selectedSkills.remove(skill);
                    });
                  },
                ),

              // +N chip (e.g. +10, +8)
              if (!isSkillExpanded && remainingCount > 0)
                GestureDetector(
                  onTap: () {
                    setState(() {
                      isSkillExpanded = true;
                    });
                  },
                  child: Chip(
                    // backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                      side: const BorderSide(color: Colors.grey),
                    ),
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '+$remainingCount',
                          style: const TextStyle(
                            color: Colors.black87,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),

          // Show Less
          if (isSkillExpanded && remainingCount > 0)
            Padding(
              padding: const EdgeInsets.only(top: 8,bottom: 6),
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    isSkillExpanded = false;
                  });
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Text(
                      'Show Less',
                      style: TextStyle(
                        color: Colors.black87,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.keyboard_arrow_up,
                      size: 18,
                      color: Colors.black54,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSuggestedSkills() {
    final suggestedSkills = allSkills
        .where((s) => !selectedSkills.any((e) => e.id == s.id))
        .toList();

    if (suggestedSkills.isEmpty) return const SizedBox.shrink();

    // Auto-collapse if count drops
    if (suggestedSkills.length <= maxCollapsedSuggested && isSuggestedExpanded) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() {
          isSuggestedExpanded = false;
        });
      });
    }

    final skillsToShow = isSuggestedExpanded
        ? suggestedSkills
        : suggestedSkills.take(maxCollapsedSuggested).toList();

    final remainingCount =
    suggestedSkills.length > maxCollapsedSuggested
        ? suggestedSkills.length - maxCollapsedSuggested
        : 0;

    return Align(
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 0,
            children: [
              // Suggested skill chips
              for (var skill in skillsToShow)
                GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedSkills.add(skill);
                    });
                  },
                  child: Chip(
                    label: Text(skill.name),
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                      side: const BorderSide(color: AppColors.primary),
                    ),
                  ),
                ),

              // +N chip (e.g. +8, +10)
              if (!isSuggestedExpanded && remainingCount > 0)
                GestureDetector(
                  onTap: () {
                    setState(() {
                      isSuggestedExpanded = true;
                    });
                  },
                  child: Chip(
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                      side: const BorderSide(color: AppColors.primary),
                    ),
                    label: Text(
                      '+$remainingCount',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),

          // Show Less
          if (isSuggestedExpanded && remainingCount > 0)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    isSuggestedExpanded = false;
                  });
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Text(
                      'Show Less',
                      style: TextStyle(
                        color: Colors.black87,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.keyboard_arrow_up,
                      size: 18,
                      color: Colors.black54,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

}
