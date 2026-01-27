import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

import '../../../features/freelancer_list/data/models/freelancer_model.dart';
import '../../../features/profile/presentation/pages/profile.dart';
import 'hire_freelancer_dialog.dart';

class FreelancerCard extends StatelessWidget {
  final Freelancer freelancer;
  const FreelancerCard({super.key, required this.freelancer});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PublicProfile(
              memberId: freelancer.id,
              profileId: freelancer.id,  // ✅ required
            ),
          ),
        );
      },
      child: Card(
        color: Colors.white,
        margin: const EdgeInsets.only(bottom: 15),
        // elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Top Row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.grey.shade200,
                    backgroundImage: freelancer.avatar.isNotEmpty
                        ? NetworkImage(freelancer.avatar)
                        : null,
                    child: freelancer.avatar.isEmpty
                        ? const Icon(Icons.person, size: 18, color: Colors.grey)
                        : null,
                  ),
                  const SizedBox(width: 10),
      
                  /// Name + Rating
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              freelancer.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(Icons.verified, color: Colors.green, size: 16),
                          ],
                        ),
                        const SizedBox(height: 1),
                        Row(
                          children: List.generate(
                            freelancer.rating.round(),
                                (_) => const Icon(Icons.star, size: 14, color: Colors.amber),
                          ),
                        ),
                      ],
                    ),
                  ),
      
                  /// Favorite Icon
                  Icon(
                    freelancer.isFav ? Icons.favorite : Icons.favorite_border,
                    color: AppColors.primary,
                  ),
      
                ],
              ),
      
              const SizedBox(height: 10),
      
              /// Location & Rate
              Row(
                children: [
                  const Icon(Icons.location_on, size: 14, color: Colors.black26),
                  const SizedBox(width: 2),
                  Text(
                    freelancer.country,
                    style: const TextStyle(color: Colors.black38, fontSize: 12),
                  ),
                  const Spacer(),
                  Text(
                    "\$${freelancer.hourlyRate} / hr",
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
      
                ],
              ),
      
              const SizedBox(height: 10),
      
              /// Skills
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: freelancer.skills
                      .take(5)
                      .map(
                        (skill) => Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: _skillChip(skill),
                    ),
                  )
                      .toList(),
                ),
              ),

              const SizedBox(height: 15),
      
              /// Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () {
                      showHireFreelancerDialog(context);
                    },
                    child: Container(
                      height: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.fromLTRB(15, 0, 15, 0),
                        child: Text(
                          "Hire Freelancer",
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 15),

                  /// Job Success
                  Row(
                    children: [
                      const Icon(Icons.trending_up, color: Colors.green, size: 15),
                      const SizedBox(width: 5),
                      Text(
                        "Job Success: ${freelancer.successRate}%",
                        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),

            ],
          ),
        ),
      ),
    );
  }

  Widget _skillChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: Colors.green),
      ),
      child: Text(text, style: const TextStyle(color: Colors.green, fontSize: 11)),
    );
  }

  void showHireFreelancerDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => HireFreelancerDialog(memberId: freelancer.id,),
    );
  }


}
