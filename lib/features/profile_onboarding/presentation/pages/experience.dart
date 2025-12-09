import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/features/profile_onboarding/presentation/pages/add_education.dart';

import '../../../../core/widgets/buttons/two_action_button.dart';
import 'add_experience.dart';

class Experience extends StatelessWidget {
  const Experience({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const SizedBox(height: 12),

              // ---------- TITLE ----------
              const Text(
                "Experience",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),

              const SizedBox(height: 5),

              // Line divider
              Container(
                height: 1,
                width: double.infinity,
                color: Colors.black12,
              ),

              const SizedBox(height: 20),

              // -------- Experience Card --------
              Container(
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
                padding: const EdgeInsets.all(10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Company Logo
                    Padding(
                      padding: const EdgeInsetsGeometry.fromSTEB(0, 3, 0, 0),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(40),
                        child: Image.asset(
                          "assets/images/originate.png",
                          width: 42,
                          height: 42,
                        ),
                      ),
                    ),

                    const SizedBox(width: 8),

                    // Info Text
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            "Mobile App Developer",
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 1),
                          Text(
                            "Originate Soft Pvt Ltd - Full time",
                            style: TextStyle(fontSize: 13, color: Colors.black54, fontWeight: FontWeight.w600),
                          ),
                          SizedBox(height: 5),
                          Text(
                            "Nov 2025 - Present - 5 days",
                            style: TextStyle(fontSize: 13, color: Colors.black54, fontWeight: FontWeight.w500),
                          ),
                          SizedBox(height: 1),
                          Text(
                            "Kolkata, West Bengal - On-site",
                            style: TextStyle(fontSize: 13, color: Colors.black54, fontWeight: FontWeight.w500),
                          ),
                          SizedBox(height: 2),
                        ],
                      ),
                    ),

                    // Edit Icon
                    GestureDetector(
                      onTap: () {},
                      child: const Icon(Icons.edit, size: 18, color: Colors.green),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // ---------- Action Buttons ----------
              TwoActionButtons(
                leftText: "+ Add More",
                rightText: "Continue",
                onLeftTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AddExperience(),
                      settings: const RouteSettings(name: '/add_experience'),
                    ),
                  );
                },
                onRightTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AddEducation(),
                      settings: const RouteSettings(name: '/add_education'),
                    ),
                  );
                },
              ),

            ],
          ),
        ),
      ),
    );
  }
}
