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

    final displaySkills = isExpanded ? skills : skills.take(3).toList();
    final hasMoreSkills = skills.length > 3;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 10,
          children: [
            for (var skill in displaySkills)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  skill,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF4B5563),
                  ),
                ),
              ),
            if (!isExpanded && hasMoreSkills)
              GestureDetector(
                onTap: onExpandToggle,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '+${skills.length - 3} more',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF4B5563),
                        ),
                      ),
                      const SizedBox(width: 0),
                      const Icon(
                        Icons.keyboard_arrow_down,
                        size: 15,
                        color: Color(0xFF4B5563),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        if (isExpanded && hasMoreSkills)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: GestureDetector(
              onTap: onExpandToggle,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: const Color(0xFFF3F4F6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Show Less',
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF4B5563),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.keyboard_arrow_up,
                      size: 12,
                      color: Color(0xFFC2410C),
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
        Navigator.push(context, smoothRoute(JobDetails(job: job)));
      },
      child: Container(
        padding: const EdgeInsets.all(15),
        margin: const EdgeInsets.only(bottom: 15),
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
            /// TOP ROW (Posted Ago & Job Type & Favorite Icon)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    if (job.postedAgo.isNotEmpty)
                      Text(
                        job.postedAgo,
                        style: const TextStyle(
                          color: Colors.black26,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    if (job.postedAgo.isNotEmpty &&
                        job.type.isNotEmpty &&
                        job.type.toLowerCase() != "not sure") ...[
                      const SizedBox(width: 8),
                      Container(
                        height: 4,
                        width: 4,
                        decoration: const BoxDecoration(
                          color: Color(0xFFD1D5DB),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    if (job.type.isNotEmpty &&
                        job.type.toLowerCase() != "not sure")
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: job.type == "Hourly"
                              ? const Color(0xFFF0FDF4)
                              : const Color(0xFFFDE6BF),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: job.type == "Hourly"
                                ? const Color(0xFFDCFCE7)
                                : const Color(0xFFFFE0B2),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          job.type,
                          style: TextStyle(
                            color: job.type == "Hourly"
                                ? AppColors.primary
                                : const Color(0xFFFFA91D),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
                GestureDetector(
                  onTap: () async {
                    onFavoriteToggle();
                    final success = await JobService.toggleFavorite(
                      projectId: job.id,
                      isFav: !job.isFav,
                    );
                    if (!success) {
                      onFavoriteToggle();
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: job.isFav
                          ? const Color(0xFFFEE2E2)
                          : const Color(0xFFF3F4F6),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      job.isFav
                          ? Icons.favorite
                          : Icons.favorite_border_rounded,
                      size: 16,
                      color: job.isFav
                          ? const Color(0xFFEF4444)
                          : const Color(0xFF6B7280),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            /// TITLE
            Text(
              job.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: Color(0xFF111827),
                height: 1.35,
              ),
            ),

            const SizedBox(height: 8),

            /// BUDGET, EXPERIENCE LEVEL, PROPOSALS & PROJECT TYPE PILLS
            Builder(
              builder: (context) {
                final showBudget =
                    job.budget.isNotEmpty &&
                    job.budget.toLowerCase() != "not specified";
                final showLevel = job.level.isNotEmpty;
                final showProjectType =
                    job.projectType.isNotEmpty &&
                    job.projectType.toLowerCase() != "not sure";

                final pills = <Widget>[
                  if (showBudget)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F3FF),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFE9D5FF)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.payments_outlined,
                            size: 14,
                            color: Color(0xFF6D28D9),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            job.budget,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: Color(0xFF6D28D9),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (showProjectType)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFD1FAE5)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.work_outline_rounded,
                            size: 14,
                            color: Color(0xFF047857),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            job.projectType,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: Color(0xFF047857),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (showLevel)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFDBEAFE)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.trending_up_rounded,
                            size: 14,
                            color: Color(0xFF1E40AF),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            job.level,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: Color(0xFF1E40AF),
                            ),
                          ),
                        ],
                      ),
                    ),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7ED),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFFFEDD5)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.insert_drive_file_outlined,
                          size: 14,
                          color: Color(0xFFC2410C),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          "${job.proposals} Proposals",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: Color(0xFFC2410C),
                          ),
                        ),
                      ],
                    ),
                  ),
                ];

                if (pills.isEmpty) return const SizedBox.shrink();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        children: List.generate(pills.length * 2 - 1, (index) {
                          if (index.isOdd) return const SizedBox(width: 8);
                          return pills[index ~/ 2];
                        }),
                      ),
                    ),
                    const SizedBox(height: 15),
                  ],
                );
              },
            ),

            /// CONDITIONAL DESCRIPTION & SKILLS SECTION
            if (job.description.isNotEmpty || job.skills.isNotEmpty) ...[
              const Divider(height: 1, color: Color(0xFFF3F4F6)),
              const SizedBox(height: 8),
              if (job.description.isNotEmpty) ...[
                LayoutBuilder(
                  builder: (context, constraints) {
                    const textStyle = TextStyle(
                      fontSize: 13,
                      color: Color.fromARGB(255, 60, 68, 78),
                      height: 1.5,
                    );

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
                          overflow: isOverflowing
                              ? TextOverflow.ellipsis
                              : TextOverflow.visible,
                        ),
                        if (isOverflowing) ...[
                          const SizedBox(height: 4),
                          GestureDetector(
                            onTap: () {
                              _showDescriptionDialog(context, job.description);
                            },
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  "Read more",
                                  style: TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                SizedBox(width: 2),
                                Icon(
                                  Icons.keyboard_arrow_right,
                                  size: 14,
                                  color: AppColors.primary,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    );
                  },
                ),
                if (job.skills.isNotEmpty) const SizedBox(height: 8),
              ],
              if (job.skills.isNotEmpty) _buildSkills(job.skills),
              const SizedBox(height: 10),
            ],

            /// BOTTOM INFO ROW
            if (job.isPaymentVerified || job.location.isNotEmpty) ...[
              const Divider(height: 1, color: Color(0xFFF3F4F6)),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (job.isPaymentVerified)
                    Expanded(
                      child: infoItem(
                        icon: Icons.verified_user_rounded,
                        text: "Payment Verified",
                        iconColor: const Color(0xFF10B981),
                      ),
                    ),
                  if (job.isPaymentVerified && job.location.isNotEmpty)
                    const SizedBox(width: 16),
                  if (job.location.isNotEmpty)
                    Expanded(
                      child: Row(
                        children: [
                          if (job.countryCode.isNotEmpty)
                            Container(
                              height: 12,
                              width: 16,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(2),
                              ),
                              alignment: Alignment.center,
                              child: CountryFlag.fromCountryCode(
                                job.countryCode.toUpperCase(),
                              ),
                            ),
                          if (job.countryCode.isNotEmpty)
                            const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              job.location,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF6B7280),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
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
        Icon(icon, size: 14, color: iconColor),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF6B7280),
              fontWeight: FontWeight.w600,
            ),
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
            borderRadius: BorderRadius.circular(16),
          ),
          backgroundColor: Colors.white,
          child: SizedBox(
            width: double.infinity,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 16, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          "Job Description",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF111827),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          color: AppColors.primary,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const Divider(color: Color(0xFFF3F4F6), height: 16),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 300),
                    child: SingleChildScrollView(
                      child: Text(
                        description,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: Color(0xFF374151),
                        ),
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
