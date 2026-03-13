import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';

import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/features/profile_onboarding/presentation/pages/experience.dart';
import '../../../../Utils/auth_user.dart';
import '../../../../core/widgets/buttons/full_width_button.dart';
import '../../../freelancer_list/data/models/freelancer_filter_model.dart';
import 'add_experience.dart';

class Skills extends StatefulWidget {
  final Map<String, dynamic> profileData;
  const Skills({super.key, required this.profileData});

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
        builder: (_) => Experience(profileData: updatedProfileData),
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
        extraQuery: {"member_id": "135", "originatesoft_lang": "en"},
      );

      // 🔍 Debug types
      debugPrint("🧪 apiResult type = ${apiResult.runtimeType}");

      final Map<String, dynamic> decoded = apiResult is String
          ? jsonDecode(apiResult)
          : apiResult;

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
      data: {"skills": skillIds},
      extraQuery: {"for": "skills"},
    );

    if (response?["status"] == 1) {
      final updatedProfileData = {
        ...widget.profileData,
        "skills": selectedSkills.map((e) => e.id).toList(),
      };

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => Experience(profileData: updatedProfileData),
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
      backgroundColor: Color(0xFFF6F4F1),
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          child: isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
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
                          "Skills",
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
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
                                      "03",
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
                                    widthFactor: 0.51, // progress value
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

                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            /// 🔍 TYPEAHEAD SKILLS
                            TypeAheadField<Skill>(
                              controller: skillController, // ✅ IMPORTANT
                              suggestionsCallback: (pattern) {
                                return allSkills
                                    .where(
                                      (skill) =>
                                          skill.name.toLowerCase().contains(
                                            pattern.toLowerCase(),
                                          ) &&
                                          !selectedSkills.any(
                                            (s) => s.id == skill.id,
                                          ),
                                    )
                                    .toList();
                              },

                              builder: (context, controller, focusNode) {
                                return TextField(
                                  controller:
                                      controller, // this is now skillController
                                  focusNode: focusNode,
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: Colors.transparent,
                                    labelText: "Add skills",
                                    floatingLabelBehavior:
                                        FloatingLabelBehavior.never,
                                    labelStyle: const TextStyle(
                                      color: Colors.black54,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(13),
                                      borderSide: const BorderSide(
                                        color: Colors.black12,
                                        width: 1,
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(13),
                                      borderSide: const BorderSide(
                                        color: Colors.black12,
                                        width: 1,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(13),
                                      borderSide: const BorderSide(
                                        color: Colors.black12,
                                        width: 1,
                                      ),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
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
                                  ),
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
                        title: "Continue",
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

    final remainingCount = selectedSkills.length > maxCollapsedSkills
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
                  backgroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                    side: const BorderSide(color: Colors.transparent),
                  ),
                  label: Text(skill.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12, // slightly smaller text
                    ),
                  ),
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
                    backgroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                      side: const BorderSide(color: Colors.transparent),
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
              padding: const EdgeInsets.only(top: 8, bottom: 6),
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
    if (suggestedSkills.length <= maxCollapsedSuggested &&
        isSuggestedExpanded) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() {
          isSuggestedExpanded = false;
        });
      });
    }

    final skillsToShow = isSuggestedExpanded
        ? suggestedSkills
        : suggestedSkills.take(maxCollapsedSuggested).toList();

    final remainingCount = suggestedSkills.length > maxCollapsedSuggested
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
                    label: Text(
                      skill.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12, // slightly smaller text
                      ),
                    ),
                    backgroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                      side: const BorderSide(color: Colors.transparent),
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
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                      side: const BorderSide(color: Colors.transparent),
                    ),
                    label: Text(
                      '+$remainingCount',
                      style: const TextStyle(fontWeight: FontWeight.w600),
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
