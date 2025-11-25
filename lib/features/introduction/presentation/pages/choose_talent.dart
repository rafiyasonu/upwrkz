import 'package:flutter/material.dart';
import 'package:upwrkz/features/authentication/presentation/pages/login.dart';
import 'package:upwrkz/features/introduction/presentation/pages/evaluate_bids.dart';

import '../../../../core/widgets/buttons/next_button.dart';

class ChooseTalent extends StatelessWidget {
  const ChooseTalent({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              /// Skip Button
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const Login(),
                      ),
                    );
                  },
                  child: const Text(
                    "Skip",
                    style: TextStyle(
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
                child: Image.asset(
                  "assets/images/choosetalent.png",
                  height: 220,
                ),
              ),

              const SizedBox(height: 40),

              /// Title
              RichText(
                text: const TextSpan(
                  text: "Choose The ",
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                  children: [
                    TextSpan(
                      text: "Talent",
                      style: TextStyle(
                        color: Color(0xFF5DBB63),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              /// Description
              const Text(
                "Hire the most efficient candidate; get the job done on project or hourly basis. Once it’s over, make secure & hassle-free payments.",
                style: TextStyle(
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
                    text: "Get Started",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const Login(),
                        ),
                      );
                    },
                  )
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