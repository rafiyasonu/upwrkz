import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/localization/t.dart';
import 'package:upwrkz/features/introduction/presentation/pages/choose_talent.dart';
import '../../../../core/routes/smooth_route.dart';
import '../../../../core/widgets/buttons/next_button.dart';
import '../../../authentication/presentation/pages/login.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';

class EvaluateBids extends StatelessWidget {
  const EvaluateBids({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsetsGeometry.fromSTEB(15, 0, 15, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Skip Button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context); // ← Go back
                    },
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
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
                          size: 18, // optional: reduce size so it fits nicely
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () async {
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.setBool('onboarding_done', true);
                        Navigator.pushAndRemoveUntil(
                          context,
                          smoothRoute(const Login()),
                              (route) => false,
                        );
                      },
                      child: Text(
                        t('skip', fallback: "Skip"),
                        style: const TextStyle(
                          color: Colors.black87,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 50),

              /// Illustration
              Center(
                child: Image.asset(
                  "assets/images/evaluatebids.png",
                  height: 220,
                ),
              ),

              const SizedBox(height: 40),

              /// Title
              RichText(
                text: TextSpan(
                  text: t('evaluate_the', fallback: "Evaluate The "),
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                  children: [
                    TextSpan(
                      text: t('bids', fallback: "Bids"),
                      style: const TextStyle(
                        color: Color(0xFF5DBB63),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              /// Description
              Text(
                t('evaluate_bids_description', fallback: "Compare the various quotations and settle on one who is the best for your job profile. Get info and milestones touched for credibility."),
                style: const TextStyle(
                  fontSize: 15,
                  color: Colors.black87,
                  height: 1.5,
                ),
              ),

              const Spacer(),

              /// Dots + Next Button Row
              Row(
                children: [
                  Row(
                    children: [
                      _dot(active: true),
                      const SizedBox(width: 6),
                      _dot(active: false),
                      const SizedBox(width: 6),
                      _dot(active: false),
                    ],
                  ),
                  const Spacer(),
                  NextButton(
                    text: t('next', fallback: "Next"),
                    onTap: () {
                      Navigator.push(
                        context,
                        smoothRoute(const ChooseTalent()),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dot({required bool active}) {
    return Container(
      width: active ? 10 : 8,
      height: active ? 10 : 8,
      decoration: BoxDecoration(
        color: active ? Colors.black87 : Colors.grey.shade400,
        shape: BoxShape.circle,
      ),
    );
  }
}