import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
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

  String _formatJoinedDate(String dateStr) {
    if (dateStr.isEmpty) return '';
    try {
      final parsedDate = DateTime.parse(dateStr);
      return "Joined on ${DateFormat('d MMMM yyyy').format(parsedDate)}";
    } catch (e) {
      return "Joined on $dateStr";
    }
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
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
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
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFF1F3F5), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Top Row (Avatar, Name, Rating, Fav Icon)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: const Color(0xFFF3F4F6),
                  backgroundImage: widget.freelancer.avatar.isNotEmpty
                      ? NetworkImage(widget.freelancer.avatar)
                      : null,
                  child: widget.freelancer.avatar.isEmpty
                      ? const Icon(
                          Icons.person_rounded,
                          size: 20,
                          color: Color(0xFF9CA3AF),
                        )
                      : null,
                ),
                const SizedBox(width: 12),

                /// Name & Rating Rating Badge
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              widget.freelancer.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                                color: Color(0xFF111827),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.verified_user_rounded,
                            color: Color(0xFF10B981),
                            size: 16,
                          ),
                        ],
                      ),
                      if (widget.freelancer.memberHeading.isNotEmpty ||
                          widget.freelancer.country.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            if (widget.freelancer.memberHeading.isNotEmpty)
                              Flexible(
                                child: Text(
                                  widget.freelancer.memberHeading,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF6B7280),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            const SizedBox(width: 6),
                            if (widget.freelancer.country.isNotEmpty)
                              if (widget.freelancer.countryCode.isNotEmpty)
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(2),
                                  child: SizedBox(
                                    width: 18,
                                    height: 12,
                                    child: CountryFlag.fromCountryCode(
                                      widget.freelancer.countryCode
                                          .toUpperCase(),
                                    ),
                                  ),
                                )
                              else
                                Text(
                                  widget.freelancer.country,
                                  style: const TextStyle(
                                    color: Color(0xFF6B7280),
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),

                /// ❤️ Favorite Icon
                GestureDetector(
                  onTap: _toggleFavorite,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isFav
                          ? const Color(0xFFFEE2E2)
                          : const Color(0xFFF3F4F6),
                      shape: BoxShape.circle,
                    ),
                    child: isLoading
                        ? const SizedBox(
                            height: 16,
                            width: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            isFav
                                ? Icons.favorite
                                : Icons.favorite_border_rounded,
                            color: isFav
                                ? const Color(0xFFEF4444)
                                : const Color(0xFF6B7280),
                            size: 16,
                          ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: const Color.fromARGB(255, 250, 235, 174),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        size: 14,
                        color: Color(0xFFF59E0B),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '${widget.freelancer.rating ?? 0.0}',
                        style: const TextStyle(
                          color: Color(0xFFB45309),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F3FF),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFE9D5FF)),
                  ),
                  child: Text(
                    "\$${widget.freelancer.hourlyRate} / hr",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                      color: Color(0xFF6D28D9),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFD1FAE5)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.trending_up_rounded,
                        size: 14,
                        color: Color(0xFF047857),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "${widget.freelancer.successRate}% Success",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                          color: Color(0xFF047857),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),
            const Divider(height: 1, color: Color(0xFFF3F4F6)),
            const SizedBox(height: 10),

            /// Skills List
            if (widget.freelancer.skills.isNotEmpty) ...[
              const Text(
                "Skilled on",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF374151),
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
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
              const SizedBox(height: 12),
            ],

            const Divider(height: 1, color: Color(0xFFF3F4F6)),
            const SizedBox(height: 12),

            /// Bottom Action Row (Joined Date & Hire Button)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (widget.freelancer.memberRegisterDate.isNotEmpty)
                  Text(
                    _formatJoinedDate(widget.freelancer.memberRegisterDate),
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color.fromARGB(255, 58, 62, 69),
                      fontWeight: FontWeight.w600,
                    ),
                  )
                else
                  const SizedBox.shrink(),
                GestureDetector(
                  onTap: () {
                    showHireFreelancerDialog(context);
                  },
                  child: Container(
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        "Hire Talent",
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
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
    );
  }

  Widget _skillChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: const Color(0xFFF3F4F6),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFF4B5563),
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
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
