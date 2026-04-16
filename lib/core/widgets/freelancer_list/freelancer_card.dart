import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

import '../../../features/freelancer_list/data/models/freelancer_model.dart';
import '../../../features/freelancer_list/services/freelancer_service.dart';
import '../../../features/profile/presentation/pages/profile.dart';
import '../../routes/smooth_route.dart';
import 'hire_freelancer_dialog.dart';

class FreelancerCard extends StatefulWidget {
  final Freelancer freelancer;

  const FreelancerCard({super.key, required this.freelancer});

  @override
  State<FreelancerCard> createState() => _FreelancerCardState();
}

class _FreelancerCardState extends State<FreelancerCard> {
  late bool isFav;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    isFav = widget.freelancer.isFav;
  }

  Future<void> _toggleFavorite() async {
    if (isLoading) return;

    setState(() => isLoading = true);

    final success = await FreelancerService.toggleFavorite(
      memberId: widget.freelancer.id,
      isCurrentlyFav: isFav,
    );

    if (success) {
      setState(() {
        isFav = !isFav;
      });
    }

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    print("Freelancer: ${widget.freelancer.name}, isFav: $isFav");

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        Navigator.push(
          context,
          smoothRoute(
            PublicProfile(
              memberId: widget.freelancer.id,
              profileId: widget.freelancer.id,
            ),
          ),
        );
      },
      child: Card(
        color: Colors.white,
        margin: const EdgeInsets.only(bottom: 15),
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
                    backgroundImage: widget.freelancer.avatar.isNotEmpty
                        ? NetworkImage(widget.freelancer.avatar)
                        : null,
                    child: widget.freelancer.avatar.isEmpty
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
                              widget.freelancer.name,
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
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.star, size: 14, color: Colors.amber),
                              const SizedBox(width: 3),
                              Text(
                                '(${widget.freelancer.rating ?? 0})',
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),

                  /// ❤️ Favorite Icon (UPDATED)
                  GestureDetector(
                    onTap: _toggleFavorite,
                    child: isLoading
                        ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                        : Icon(
                      isFav ? Icons.favorite : Icons.favorite_border,
                      color: isFav ? Colors.red : Colors.green,
                      size: 22,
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
                    widget.freelancer.country,
                    style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                        fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  Text(
                    "\$${widget.freelancer.hourlyRate} / hr",
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              /// Skills
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: widget.freelancer.skills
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

              /// Bottom Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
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
                            "${widget.freelancer.successRate}%",
                            style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                                color: Color(0xFF64BE43)),
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            "Job Success",
                            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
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
        color: Colors.grey.shade100,
      ),
      child: Text(
        text,
        style: const TextStyle(
            color: Colors.black54, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }

  void showHireFreelancerDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => HireFreelancerDialog(
        memberId: widget.freelancer.id,
        memberName: widget.freelancer.name,
        memberHeading: widget.freelancer.memberHeading,
        logo: widget.freelancer.logo,
      ),
    );
  }
}
