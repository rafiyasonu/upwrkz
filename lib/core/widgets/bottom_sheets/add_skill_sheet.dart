import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import '../../../../Utils/auth_user.dart';
import '../../../../core/session/session.dart';
import '../../constants/colors.dart';
import '../buttons/full_width_button.dart';

class AddSkillSheet extends StatefulWidget {
  final Map<String, dynamic>? profileData;
  final List<dynamic>? existingSkills; // Add this parameter

  const AddSkillSheet({
    Key? key,
    this.profileData,
    this.existingSkills, // Add this
  }) : super(key: key);

  @override
  State<AddSkillSheet> createState() => _AddSkillSheetState();
}

class _AddSkillSheetState extends State<AddSkillSheet> {
  // Track selected skill IDs for multiple selection
  final List<String> selectedSkillIds = [];
  final List<Map<String, String>> selectedSkills = [];

  // For UI display
  final List<String> selectedSkillNames = [];

  List<Map<String, String>> skillOptions = [];

  bool isLoading = true;
  bool isSkillExpanded = false;
  static const int maxCollapsedSkills = 3;

  final TextEditingController skillController = TextEditingController();

  final AuthUser authUser = AuthUser();

  // Get IDs of existing skills to exclude them from suggestions
  Set<String> get _existingSkillIds {
    Set<String> existingIds = {};
    if (widget.existingSkills != null) {
      existingIds = widget.existingSkills!
          .map((skill) => skill["skill_id"]?.toString() ?? "")
          .where((id) => id.isNotEmpty)
          .toSet();
    }
    return existingIds;
  }

  @override
  void initState() {
    super.initState();
    _loadSkillOptions();
  }

  @override
  void dispose() {
    skillController.dispose();
    super.dispose();
  }

  Future<void> _loadSkillOptions() async {
    // If profileData is passed from parent, use it
    if (widget.profileData != null &&
        widget.profileData!.containsKey('options') &&
        widget.profileData!['options'] != null) {

      final options = widget.profileData!['options'];

      // Load skills
      if (options['all_skills'] != null) {
        final skills = (options['all_skills'] as List)
            .map<Map<String, String>>((e) => {
          "id": e["skill_id"].toString(),
          "name": e["skill_name"].toString(),
        })
            .toList();

        // Sort skills alphabetically
        skills.sort((a, b) => a["name"]!.compareTo(b["name"]!));

        setState(() {
          skillOptions = skills;
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
      return;
    }

    // Otherwise fetch from API
    try {
      final memberId = userSession.memberId;
      final response = await authUser.callApi(
        method: "GET",
        api: "/user/details",
        extraQuery: {
          "member_id": memberId,
          "profile_id": memberId,
          "originatesoft_lang": "en",
        },
      );

      if (response != null && response["status"] == 1) {
        final options = response["response"]["options"];

        // Load skills
        final skills = (options["all_skills"] as List)
            .map<Map<String, String>>((e) => {
          "id": e["skill_id"].toString(),
          "name": e["skill_name"].toString(),
        })
            .toList();

        // Sort skills alphabetically
        skills.sort((a, b) => a["name"]!.compareTo(b["name"]!));

        setState(() {
          skillOptions = skills;
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint("❌ Error loading skills: $e");
      setState(() => isLoading = false);
    }
  }

  List<Map<String, String>> get _suggestedSkills {
    // Exclude both already selected skills AND existing skills from the profile
    return skillOptions
        .where((skill) =>
    !selectedSkillIds.contains(skill["id"]) &&
        !_existingSkillIds.contains(skill["id"]))
        .toList();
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
                  label: Text(
                    skill["name"]!,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  onDeleted: () {
                    setState(() {
                      selectedSkills.remove(skill);
                      selectedSkillIds.remove(skill["id"]);
                      selectedSkillNames.remove(skill["name"]);
                    });
                  },
                ),

              // +N chip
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
    final suggestedSkills = _suggestedSkills;

    if (suggestedSkills.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 16, bottom: 10),
          child: Text(
            "Suggested skills",
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 0,
          children: suggestedSkills.take(8).map((skill) {
            return GestureDetector(
              onTap: () {
                setState(() {
                  selectedSkills.add(skill);
                  selectedSkillIds.add(skill["id"]!);
                  selectedSkillNames.add(skill["name"]!);
                });
              },
              child: Chip(
                label: Text(
                  skill["name"]!,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                backgroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                  side: const BorderSide(color: Colors.transparent),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: const BoxDecoration(
          color: Color(0xFFF6F4F1),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ---------- HEADER ----------
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: const Text(
                'Add Skill',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),

            const SizedBox(height: 20),

            // ----------- FORM ----------
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isLoading)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: CircularProgressIndicator(
                            color: Colors.green,
                          ),
                        ),
                      )
                    else if (skillOptions.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Text('No skills available'),
                        ),
                      )
                    else
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              /// 🔍 TYPEAHEAD SKILLS
                              TypeAheadField<Map<String, String>>(
                                controller: skillController,
                                suggestionsCallback: (pattern) {
                                  // Exclude both selected skills AND existing skills from the profile
                                  return skillOptions
                                      .where(
                                        (skill) =>
                                    skill["name"]!
                                        .toLowerCase()
                                        .contains(pattern.toLowerCase()) &&
                                        !selectedSkillIds.contains(skill["id"]) &&
                                        !_existingSkillIds.contains(skill["id"]),
                                  )
                                      .toList();
                                },

                                builder: (context, controller, focusNode) {
                                  return TextField(
                                    controller: controller,
                                    focusNode: focusNode,
                                    decoration: InputDecoration(
                                      filled: true,
                                      fillColor: Colors.transparent,
                                      hintText: "Add skills",
                                      hintStyle: const TextStyle(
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
                                        vertical: 13,
                                      ),
                                    ),
                                  );
                                },

                                itemBuilder: (context, skill) {
                                  return Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Text(skill["name"]!),
                                  );
                                },

                                onSelected: (skill) {
                                  setState(() {
                                    selectedSkills.add(skill);
                                    selectedSkillIds.add(skill["id"]!);
                                    selectedSkillNames.add(skill["name"]!);
                                  });

                                  // Clear search field after selection
                                  skillController.clear();
                                },

                                decorationBuilder: (context, child) {
                                  return Material(
                                    elevation: 4,
                                    borderRadius: BorderRadius.circular(12),
                                    color: Colors.white,
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxHeight: 185,
                                      ),
                                      child: child,
                                    ),
                                  );
                                },
                              ),

                              const SizedBox(height: 12),

                              // Selected Skills Chips
                              _buildSelectedSkills(),

                              // Suggested Skills
                              _buildSuggestedSkills(),
                            ],
                          ),
                        ),
                      ),

                    const SizedBox(height: 16),

                    FullWidthButton(
                      title: "Add Skills",
                      onTap: isLoading || skillOptions.isEmpty || selectedSkillIds.isEmpty
                          ? null
                          : () {
                        Navigator.pop(context, {
                          "skill_ids": selectedSkillIds,
                          "skills": selectedSkillNames,
                          "skills_data": selectedSkills,
                        });
                      },
                    ),

                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}