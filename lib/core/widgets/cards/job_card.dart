import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import '../../../features/job_list/data/models/job_model.dart';
import '../../../features/job_list/presentation/pages/project_details.dart';
import '../../../features/job_list/services/job_service.dart';
import '../../routes/smooth_route.dart';

class JobCard extends StatelessWidget {
  final JobModel job;
  final bool isExpanded;
  final VoidCallback onExpandToggle;
  final VoidCallback onFavoriteToggle;

  const JobCard({
    super.key,
    required this.job,
    required this.isExpanded,
    required this.onExpandToggle,
    required this.onFavoriteToggle,
  });

  Widget _buildSkills(List<String> skills) {
    if (skills.isEmpty) return const SizedBox.shrink();

    // Show only first 3 skills when not expanded
    final displaySkills = isExpanded ? skills : skills.take(3).toList();
    final hasMoreSkills = skills.length > 3;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            /// Display skills
            for (var skill in displaySkills)
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  skill,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black54),
                ),
              ),

            /// "+X more" button
            if (!isExpanded && hasMoreSkills)
              GestureDetector(
                onTap: onExpandToggle,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '+${skills.length - 3}',
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black54
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.keyboard_arrow_down,
                          size: 12, fontWeight: FontWeight.w600, color: Colors.black54
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),

        /// Show less button
        if (isExpanded && hasMoreSkills)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: GestureDetector(
              onTap: onExpandToggle,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: Colors.grey.shade200,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Show Less',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.keyboard_arrow_up,
                      size: 16,
                      color: Colors.grey.shade700,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          smoothRoute(JobDetails(job: job)),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(13),
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// TOP ROW
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(   // 👈 ADD THIS
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            job.postedAgo,
                            style: TextStyle(
                              color: Colors.black54,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),

                          const SizedBox(width: 8),

                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              job.type,
                              style: const TextStyle(
                                color: Colors.green,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 3),

                      /// TITLE
                      Text(
                        job.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 4),
                /// HEART BUTTON
                GestureDetector(
                  onTap: () async {
                    // ✅ instant UI update
                    onFavoriteToggle();

                    final success = await JobService.toggleFavorite(
                      projectId: job.id,
                        isFav: !job.isFav// 🔥 IMPORTANT FIX
                    );

                    if (!success) {
                      // ❌ rollback if API fails
                      onFavoriteToggle();
                    }
                  },
                  child: Icon(
                    job.isFav ? Icons.favorite : Icons.favorite_border,
                    color: job.isFav ? Colors.red : Colors.green,
                  ),
                )
              ],
            ),

            const SizedBox(height: 2),

            Divider(color: Colors.grey[200],),

            const SizedBox(height: 10),

            /// PRICE + LEVEL
            Row(
              children: [
                const Icon(Icons.account_balance_wallet_outlined, size: 18),

                const SizedBox(width: 6),

                Text(
                  job.budget,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(width: 14),

                const Icon(Icons.star_border, size: 18),

                const SizedBox(width: 4),

                Text(
                  job.level,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            /// DESCRIPTION with Read more feature
            LayoutBuilder(
              builder: (context, constraints) {
                const textStyle = TextStyle(fontSize: 14);

                final textPainter = TextPainter(
                  text: TextSpan(text: job.description, style: textStyle),
                  maxLines: 2,
                  textDirection: TextDirection.ltr,
                )..layout(maxWidth: constraints.maxWidth);

                final isOverflowing = textPainter.didExceedMaxLines;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.description,
                      style: textStyle,
                      maxLines: 2,
                      overflow: isOverflowing ? TextOverflow.ellipsis : TextOverflow.visible,
                    ),

                    if (isOverflowing) ...[
                      const SizedBox(height: 4),
                      GestureDetector(
                        onTap: () {
                          _showDescriptionDialog(context, job.description);
                        },
                        child: const Text(
                          "Read more",
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),

            const SizedBox(height: 14),

            /// SKILLS with expansion
            _buildSkills(job.skills),

            const SizedBox(height: 4),

            Divider(color: Colors.grey[200],),

            const SizedBox(height: 8),

            /// BOTTOM GRID
            Row(
              children: [

                /// LEFT
                Expanded(
                  child: Column(
                    children: [
                      infoItem(
                        icon: Icons.verified,
                        text: "Payment Verified",
                        iconColor: AppColors.primary,
                      ),

                      const SizedBox(height: 10),

                      infoItem(
                        icon: Icons.assignment_outlined,
                        text: "Proposals: ${job.proposals}",
                        iconColor: Colors.green,
                      ),
                    ],
                  ),
                ),

                /// RIGHT
                Expanded(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          if (job.countryCode.isNotEmpty)
                            Container(
                              height: 18,
                              width: 24,
                              decoration: BoxDecoration(
                                color: Colors.green.withOpacity(.15), // ✅ grey background
                                borderRadius: BorderRadius.circular(0),
                              ),
                              alignment: Alignment.center,
                              child: Padding(
                                padding: const EdgeInsets.all(1.5),
                                child: CountryFlag.fromCountryCode(
                                  job.countryCode.toUpperCase(),
                                ),
                              ),
                            ),

                          if (job.countryCode.isNotEmpty)
                            const SizedBox(width: 6),

                          Expanded(
                            child: Text(
                              job.location,
                              style: const TextStyle(fontSize: 14),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      infoItem(
                        icon: Icons.work_outline,
                        text: job.projectType,
                        iconColor: Colors.green,
                      ),
                    ],
                  ),
                )
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget infoItem({
    required IconData icon,
    required String text,
    Color iconColor = Colors.grey,
  }) {
    return Row(
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 14),
          ),
        ),
      ],
    );
  }

  void _showDescriptionDialog(BuildContext context, String description) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          backgroundColor: Colors.white,
          child: SizedBox(
            width: double.infinity,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 15, 12, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header with close button
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          "Job Description",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: AppColors.primary,),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),

                  const SizedBox(height: 1),

                  // Scrollable description
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxHeight: 300,
                    ),
                    child: SingleChildScrollView(
                      child: Text(
                        description,
                        style: const TextStyle(fontSize: 14, height: 1.4),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}