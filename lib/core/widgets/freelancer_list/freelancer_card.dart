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
          borderRadius: BorderRadius.circular(12),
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
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.backgroundColor,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min, // prevents full width
                            children: [
                              // ...List.generate(
                              //   (freelancer.rating ?? 0).round(),
                              //       (_) => const Icon(
                              //     Icons.star,
                              //     size: 14,
                              //     color: Colors.amber,
                              //   ),
                              // ),

                              const Icon(
                                Icons.star,
                                size: 14,
                                color: Colors.amber,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '(${freelancer.rating ?? 0})',
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600
                                ),
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
      
                  /// Favorite Icon
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Color(0xFF4C9C2F)),
                    ),
                    child: const Icon(
                      Icons.favorite_border,
                      color: Color(0xFF4C9C2F),
                      size: 20,
                    ),
                  )
      
                ],
              ),
      
              const SizedBox(height: 6),
      
              /// Location & Rate
              Row(
                children: [
                  const Icon(Icons.location_on, size: 14, color: Colors.black38),
                  const SizedBox(width: 2),
                  Text(
                    freelancer.country,
                    style: const TextStyle(color: Colors.black54, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  Text(
                    "\$${freelancer.hourlyRate} / hr",
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [




                  /// Job Success
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Color(0xFFFFC107),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.trending_up,
                          size: 12,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Row(
                        children: [
                          Text(
                            "${freelancer.successRate}%",
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: Color(0xFF64BE43)),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            "Job Success",
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),

                  GestureDetector(
                    onTap: () {
                      showHireFreelancerDialog(context);
                    },
                    child: Container(
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Color(0xFF64BE43),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.fromLTRB(40, 0, 40, 0),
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
        color: Colors.grey.shade100
      ),
      child: Text(text, style: const TextStyle(color: Colors.black54, fontSize: 11, fontWeight: FontWeight.w600)),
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
