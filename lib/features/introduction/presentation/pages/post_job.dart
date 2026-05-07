import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upwrkz/features/authentication/presentation/pages/login.dart';
import 'package:upwrkz/features/introduction/presentation/pages/evaluate_bids.dart';
import 'package:upwrkz/core/localization/t.dart';

import '../../../../core/routes/smooth_route.dart';
import '../../../../core/widgets/buttons/next_button.dart';

class PostJob extends StatelessWidget {
  const PostJob({super.key});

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
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(

                  onPressed: () async {
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setBool('onboarding_done', true);
                    Navigator.pushAndRemoveUntil(
                      context,
                      smoothRoute(const Login()),
                          (route) => false, // removes all previous routes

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

              const SizedBox(height: 50),

              /// Illustration
              Center(
                child: Image.asset("assets/images/postjob.png", height: 220),
              ),

              const SizedBox(height: 40),

              /// Title
              RichText(
                text: TextSpan(
                  text: t('post_a', fallback: "Post a "),
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                  children: [
                    TextSpan(
                      text: t('jobs', fallback: "Job!"),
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
                t('post_job_description', fallback: "Create a job post and start receiving bids almost instantly. Browse through the pool of freelancer ideal for your role."),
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
                        smoothRoute(const EvaluateBids()),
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