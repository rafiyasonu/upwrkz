import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/features/profile/edit_profile.dart';
import 'package:upwrkz/features/profile/profile.dart';

import '../../core/widgets/bottom_navigation/bottom_navigation bar.dart';
import '../../core/widgets/bottom_sheets/add_education_sheet.dart';
import '../../core/widgets/bottom_sheets/add_experience_sheet.dart';
import '../../core/widgets/bottom_sheets/edit_about_sheet.dart';
import '../../core/widgets/bottom_sheets/edit_basic_info_sheet.dart';
import '../../core/widgets/bottom_sheets/edit_education_sheet.dart';
import '../../core/widgets/bottom_sheets/edit_experience_sheet.dart';
import '../../core/widgets/buttons/full_width_button.dart';
import '../../core/widgets/bottom_navigation/nav_item.dart';

class EditProfile extends StatefulWidget {
  const EditProfile({Key? key}) : super(key: key);

  @override
  State<EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfile>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final String imagePath =
      'assets/images/profileimg.png'; // <-- uploaded file path

  int selectedIndex = 0; // Profile tab active by default
  final navItems = buildNavItems();

  final List<Map<String, String>> portfolios = [
    {
      "title": "Digital Marketing for Vendors",
      "subtitle": "Social Media Marketing",
      'imageUrl': 'assets/images/portfolio1.png',
    },
    {
      "title": "Full Website Branding",
      "subtitle": "UI/UX + SEO",
      'imageUrl': 'assets/images/portfolio2.png',
    },
    {
      "title": "Mobile App Redesign",
      "subtitle": "Flutter + Material UI",
      'imageUrl': 'assets/images/portfolio3.png',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging == false) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(0, 0, 0, 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.pop(context); // ← Go back
                      },
                      child: Container(
                        width: 30,
                        height: 30,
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
                        child: Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            6,
                            0,
                            0,
                            0,
                          ),
                          child: Icon(
                            Icons.arrow_back_ios,
                            size: 20, // optional: reduce size so it fits nicely
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                    const Text(
                      'Edit Profile',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Icon(
                          Icons.notifications,
                          color: AppColors.primary,
                          size: 26,
                        ),

                        // Notification Badge
                        Positioned(
                          right: 1,
                          top: 1,
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 0,
                    vertical: 0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 6),
                      // Avatar and basic info
                      Row(
                        children: [
                          _buildAvatar(media),
                          const SizedBox(width: 12),
                          Expanded(child: _buildBasicInfo()),
                        ],
                      ),

                      const SizedBox(height: 12),
                      // Bio card
                      _infoCard(
                        child: Stack(
                          children: [
                            Padding(
                              padding: const EdgeInsetsDirectional.fromSTEB(
                                14,
                                14,
                                12,
                                14,
                              ),
                              child: RichText(
                                text: const TextSpan(
                                  text:
                                      "Hi, I am Mobile App Developer with total experience of 3 years. I build apps using Flutter and... ",
                                  style: TextStyle(
                                    color: Colors.black87,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: "Read more",
                                      style: TextStyle(
                                        color: Color(0xFF5DBB63),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            /// EDIT BUTTON POSITIONED HERE
                            Positioned(
                              top: 14,
                              right: 14,
                              child: GestureDetector(
                                onTap: () async {
                                  final result = await showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    backgroundColor: Colors.transparent,
                                    builder: (context) => const EditAboutSheet(),
                                  );

                                  if (result != null) {
                                    // Update UI or save result to state
                                    print("Updated About Result: $result");
                                  }
                                },
                                child: const Icon(
                                  Icons.edit,
                                  size: 18,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),

                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Stats slider row
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _statCard(
                              'Hourly Rate',
                              '\$ 5.00',
                              Icons.access_time_filled,
                              Color(0xFF64BE43),
                            ),
                            const SizedBox(width: 10),
                            _statCard(
                              'Total hour',
                              '312.52',
                              Icons.hourglass_bottom,
                              Color(0xFF02A9E5),
                            ),
                            const SizedBox(width: 10),
                            _statCard(
                              'Earned',
                              '\$ 5738.00',
                              Icons.account_balance_wallet_outlined,
                              Color(0xFFFFA91D),
                            ),
                            const SizedBox(width: 10),
                            _statCard(
                              'Jobs',
                              '60',
                              Icons.work,
                              Color(0xFF00DD84),
                            ),
                            const SizedBox(width: 10),
                            _statCard(
                              'Availability',
                              '30hr/week',
                              Icons.hourglass_empty,
                              Color(0xFFF25C5E),
                            ),
                            const SizedBox(width: 10),
                            _statCard(
                              'Success Rate',
                              '\$ 83%',
                              Icons.bar_chart,
                              Color(0xFF4AE3DB),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 15),

                      // Tab selector
                      _segmentedTabs(),

                      AnimatedSize(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          switchInCurve: Curves.easeIn,
                          switchOutCurve: Curves.easeOut,
                          child: KeyedSubtree(
                            // ensure proper identity so AnimatedSwitcher animates on index change
                            key: ValueKey<int>(_tabController.index),
                            child: _activeTabWidget(),
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),
                      // Reviews Card
                      _infoCard(
                        child: Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            15,
                            15,
                            15,
                            5,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Reviews',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const Divider(color: Color(0xFF818181)),
                              const SizedBox(height: 10),
                              _reviewItem(
                                'Rohit Rane',
                                DateTime(2020, 12, 2, 12, 9),
                                4,
                                'Great experience working with Rafiya. They delivered the project on time...',
                              ),
                              const SizedBox(height: 4),
                              const Divider(color: Color(0xFFEDEDED)),
                              const SizedBox(height: 2),
                              _reviewItem(
                                'Soumya Raj',
                                DateTime(2020, 10, 5, 22, 19),
                                4,
                                'Great experience working with Rafiya. They delivered the project on time...',
                              ),
                              Align(
                                alignment: Alignment.center,
                                child: TextButton(
                                  onPressed: () {},
                                  child: const Text('See all reviews →'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Portfolio
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Portfolio',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Text(
                            'See All',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _portfolioSlider(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      // Bottom navigation with centered action button
      bottomNavigationBar: AppBottomNavigationBar(
        selectedIndex: selectedIndex,
        items: navItems,
        onItemSelected: (index) {
          setState(() => selectedIndex = index);
        },
      ),
    );
  }

  Widget _buildAvatar(Size media) {
    return Stack(
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
          ),
          child: ClipOval(child: _profileImageWidget()),
        ),
        // Online indicator
        Positioned(
          right: 6,
          bottom: 6,
          child: Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _profileImageWidget() {
    return Image.asset(imagePath, fit: BoxFit.cover);
  }

  Widget _buildBasicInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Rafiya Sheikh',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),

            const SizedBox(width: 8),

            GestureDetector(
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled:
                      true, // <-- important for full height + keyboard
                  backgroundColor: Colors.transparent,
                  builder: (ctx) => Padding(
                    padding: EdgeInsets.only(
                      bottom: MediaQuery.of(ctx).viewInsets.bottom,
                    ),
                    child:
                        const EditBasicInfoSheet(), // <-- Your custom bottom sheet widget
                  ),
                ).then((result) {
                  if (result != null) {
                    print("Updated Data: $result");

                    // OPTIONAL: Update UI after closing bottom sheet
                    // setState(() {
                    //   name = result['name'];
                    // });
                  }
                });
              },
              child: Icon(Icons.edit, color: AppColors.primary, size: 18),
            ),
          ],
        ),

        const Text(
          'Mobile App Developer',
          style: TextStyle(
            fontSize: 14,
            color: Colors.black45,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: const [
            Text('🇮🇳', style: TextStyle(fontSize: 16)),
            SizedBox(width: 6),
            Text(
              'India',
              style: TextStyle(fontSize: 13, color: Colors.black54),
            ),
            SizedBox(width: 12),
            Icon(Icons.star, color: Colors.amber, size: 18),
            SizedBox(width: 6),
            Text(
              '4.8, 239 reviews',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ],
    );
  }

  Widget _infoCard({required Widget child}) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: child,
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Container(
      width: 110, // optional: keeps slider consistent
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, size: 22, color: color),
          const SizedBox(height: 6),
          Text(
            title,
            style: const TextStyle(fontSize: 12, color: Colors.black87),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _segmentedTabs() {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: TabBar(
          controller: _tabController,
          isScrollable: true,
          dividerColor: Colors.transparent,
          tabAlignment: TabAlignment.start,
          labelPadding: EdgeInsets.zero,
          indicator: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(10),
          ),
          labelColor: Colors.white,
          unselectedLabelColor: Colors.black87,
          tabs: const [
            Tab(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                child: Text('Education'),
              ),
            ),
            Tab(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                child: Text('Skills'),
              ),
            ),
            Tab(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                child: Text('Experience'),
              ),
            ),
            Tab(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                child: Text('Language'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _educationTab() {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: _infoCard(
        child: Padding(
          padding: const EdgeInsets.all(14.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Ranchi University, Ranchi',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),

                  /// EDIT BUTTON
                  GestureDetector(
                    onTap: () {
                      _openEditEducationSheet();
                    },
                    child: const Icon(
                      Icons.edit,
                      color: AppColors.primary,
                      size: 18,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),
              Row(
                children: const [
                  Icon(
                    Icons.school_outlined,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  SizedBox(width: 8),
                  Expanded(child: Text('Master of Computer Application')),
                ],
              ),

              const SizedBox(height: 8),
              Row(
                children: const [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  SizedBox(width: 8),
                  Text('DEC 2020 - Aug 2022'),
                ],
              ),

              const SizedBox(height: 12),

              GestureDetector(
                onTap: () async {
                  final result = await showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => const AddEducationSheet(),
                  );

                  if (result != null) {
                    print("New Education Added: $result");
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: AppColors.primary, width: 1.5),
                  ),
                  child: const Text(
                    "+ Add More",
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  void _openEditEducationSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const EditEducationSheet(),
    );
  }




  Widget _skillsTab() {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        children: [
          // Background gradient container
          Container(
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: Colors.white,
            ),
            child: Column(
              children: [
                _skillTile("Node js", "Beginner"),
                const SizedBox(height: 12),
                _skillTile("Ionic5", "Beginner"),
                const SizedBox(height: 12),
                _skillTile("HTML", "Advanced"),
                const SizedBox(height: 22),

                // + Add Skill Button
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: AppColors.primary, width: 1.5),
                    color: Colors.white.withOpacity(0.6),
                  ),
                  child: const Center(
                    child: Text(
                      "+Add Skill",
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _experienceTab() {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: _infoCard(
        child: Padding(
          padding: const EdgeInsets.all(18.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title and edit button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Mobile App Developer',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),

                  GestureDetector(
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) => const EditExperienceSheet(),
                      );
                    },
                    child: const Icon(Icons.edit, size: 20, color: AppColors.primary),
                  ),
                ],
              ),


              const SizedBox(height: 12),

              // Company & Employment Type
              _experienceRow(
                Icons.work_outline,
                'Originatesoft Pvt. Ltd. - Full Time',
              ),

              const SizedBox(height: 10),

              // Location & Work Mode
              _experienceRow(
                Icons.location_on_outlined,
                'Kolkata, India - On-site',
              ),

              const SizedBox(height: 10),

              // Duration
              _experienceRow(
                Icons.calendar_today_outlined,
                'Nov 2024 - Present - 1 year',
              ),

              const SizedBox(height: 18),

              // Add More Button
          GestureDetector(
            onTap: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => const AddExperienceSheet(), // <-- Your new popup
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: AppColors.primary, width: 1.5),
              ),
              child: const Text(
                "+Add More",
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          ],
          ),
        ),
      ),
    );
  }

  // Widget _languageTab() {
  //   // Sample dynamic data
  //   List<Map<String, String>> languages = [
  //     {"name": "English", "level": "Conversational"},
  //     {"name": "Hindi", "level": "Fluent"},
  //     {"name": "Bengali", "level": "Beginner"},
  //   ];
  //
  //   return Padding(
  //     padding: const EdgeInsets.only(top: 12),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         // Language list cards
  //         ...languages.map(
  //               (lang) => Padding(
  //             padding: const EdgeInsets.symmetric(vertical: 6),
  //             child: Container(
  //               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  //               decoration: BoxDecoration(
  //                 color: Colors.white,
  //                 borderRadius: BorderRadius.circular(16),
  //                 boxShadow: [
  //                   BoxShadow(
  //                     color: Colors.grey.withOpacity(0.15),
  //                     spreadRadius: 1,
  //                     blurRadius: 6,
  //                     offset: const Offset(0, 2),
  //                   ),
  //                 ],
  //               ),
  //               child: Row(
  //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                 children: [
  //                   RichText(
  //                     text: TextSpan(
  //                       text: lang["name"]!,
  //                       style: const TextStyle(
  //                         fontWeight: FontWeight.w600,
  //                         fontSize: 17,
  //                         color: Colors.black,
  //                       ),
  //                       children: [
  //                         TextSpan(
  //                           text: " - ${lang["level"]}",
  //                           style: const TextStyle(
  //                             fontWeight: FontWeight.w400,
  //                             fontSize: 15,
  //                             color: Colors.black54,
  //                           ),
  //                         ),
  //                       ],
  //                     ),
  //                   ),
  //
  //                   // Delete icon
  //                   GestureDetector(
  //                     onTap: () {
  //                       // Delete action
  //                     },
  //                     child: Container(
  //                       width: 30,
  //                       height: 30,
  //                       decoration: BoxDecoration(
  //                         color: Colors.red.withOpacity(0.12),
  //                         shape: BoxShape.circle,
  //                       ),
  //                       child: const Icon(
  //                         Icons.delete_outline,
  //                         color: Colors.red,
  //                         size: 20,
  //                       ),
  //                     ),
  //                   )
  //                 ],
  //               ),
  //             ),
  //           ),
  //         ),
  //
  //         const SizedBox(height: 12),
  //
  //         // Add Language button
  //         Center(
  //           child: GestureDetector(
  //             onTap: () {},
  //             child: Container(
  //               padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
  //               decoration: BoxDecoration(
  //                 borderRadius: BorderRadius.circular(26),
  //                 border: Border.all(color: AppColors.primary, width: 1.5),
  //               ),
  //               child: const Text(
  //                 "+Add Language",
  //                 style: TextStyle(
  //                   color: AppColors.primary,
  //                   fontWeight: FontWeight.w600,
  //                   fontSize: 16,
  //                 ),
  //               ),
  //             ),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _languageTab() {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        children: [
          // Background gradient container
          Container(
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: Colors.white,
            ),
            child: Column(
              children: [
                _skillTile("English", "Conversational"),
                const SizedBox(height: 12),
                _skillTile("Hindi", "Fluent"),
                const SizedBox(height: 12),
                _skillTile("Bengali", "Beginner"),
                const SizedBox(height: 22),

                // + Add Skill Button
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: AppColors.primary, width: 1.5),
                    color: Colors.white.withOpacity(0.6),
                  ),
                  child: const Center(
                    child: Text(
                      "+Add Language",
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _skillChip(String label) {
    return Chip(
      label: Text(label),
      backgroundColor: Colors.grey.shade100,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    );
  }

  Widget _reviewItem(String name, DateTime datetime, int rating, String text) {
    final dateStr = DateFormat('d MMM yyyy, h:mm a').format(datetime);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: Colors.grey.shade300,
          child: const Icon(Icons.person, size: 16),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    dateStr,
                    style: const TextStyle(color: Colors.black45, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: List.generate(
                  5,
                  (i) => Icon(
                    i < rating ? Icons.star : Icons.star_border,
                    size: 16,
                    color: Colors.amber,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(text, style: const TextStyle(fontSize: 13)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _portfolioCard({
    required String title,
    required String subtitle,
    required String imageUrl,
  }) {
    return Container(
      height: 160,
      width: 300,
      margin: const EdgeInsets.only(right: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        image: DecorationImage(image: AssetImage(imageUrl), fit: BoxFit.cover),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: LinearGradient(
            colors: [Colors.black.withOpacity(0.45), Colors.transparent],
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _portfolioSlider() {
    return SizedBox(
      height: 180,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: portfolios.length,
        separatorBuilder: (_, __) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          final item = portfolios[index];
          return _portfolioCard(
            title: item['title']!,
            subtitle: item['subtitle']!,
            imageUrl: item['imageUrl']!, // <-- now asset path
          );
        },
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return BottomAppBar(
      shape: const CircularNotchedRectangle(),
      notchMargin: 8,
      elevation: 10,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                _bottomNavItem(Icons.home, 'Home', true),
                const SizedBox(width: 6),
                _bottomNavItem(Icons.chat_bubble_outline, 'Chats', false),
              ],
            ),
            Row(
              children: [
                _bottomNavItem(Icons.dashboard_outlined, 'Dashboard', false),
                const SizedBox(width: 6),
                _bottomNavItem(Icons.work_outline, 'Jobs', false),
                const SizedBox(width: 6),
                _bottomNavItem(Icons.person, 'Profile', false),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _bottomNavItem(IconData icon, String label, bool active) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 22,
            color: active ? AppColors.primary : Colors.black54,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: active ? AppColors.primary : Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _wrapTab(Widget child) {
    return KeyedSubtree(key: ValueKey(child.hashCode), child: child);
  }

  Widget _skillTile(String title, String level) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                const TextSpan(
                  text: "  -  ",
                  style: TextStyle(fontSize: 15, color: Colors.grey),
                ),
                TextSpan(
                  text: level,
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          Icon(Icons.delete, color: Color(0xFFFF6A38), size: 22),
        ],
      ),
    );
  }

  Widget _experienceRow(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  Widget _activeTabWidget() {
    // return only the currently active tab widget — this ensures
    // the layout measures to the active tab's height only.
    switch (_tabController.index) {
      case 0:
        return _educationTab();
      case 1:
        return _skillsTab();
      case 2:
        return _experienceTab();
      case 3:
        return _languageTab();
      default:
        return _educationTab();
    }
  }
}
