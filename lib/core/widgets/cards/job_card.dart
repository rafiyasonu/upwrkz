import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import '../../../features/job_list/data/models/job_model.dart';
import '../../../features/job_list/presentation/pages/project_details.dart';

class JobCard extends StatelessWidget {
  final JobModel job;
  final bool isExpanded;
  final VoidCallback onExpandToggle;

  const JobCard({
    super.key,
    required this.job,
    required this.isExpanded,
    required this.onExpandToggle
  });

  Widget _buildTags(List<String> skills) {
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
            // Display skills (max 3 when collapsed)
            for (var skill in displaySkills)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.green),
                ),
                child: Text(
                  skill,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13),
                ),
              ),

            // "+X more" button when not expanded and has more skills
            if (!isExpanded && hasMoreSkills)
              GestureDetector(
                onTap: onExpandToggle,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Colors.green),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '+${skills.length - 3}',
                        style: const TextStyle(fontSize: 13, color: Colors.green),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        Icons.keyboard_arrow_down,
                        size: 16,
                        color: Colors.green,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),

        // "Show Less" button when expanded and has more skills
        if (isExpanded && hasMoreSkills)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: GestureDetector(
              onTap: onExpandToggle,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.shade400),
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
          MaterialPageRoute(
            builder: (_) => JobDetails(
              job: job,
              projectId: '',
              isHourly: false,
            ),
          ),
        );
      },

      child: Container(
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.only(bottom: 15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title + Favourite icon
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    job.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(Icons.favorite_border, color: Colors.grey[600], size: 20),
              ],
            ),

            const SizedBox(height: 2),
            const Divider(),
            const SizedBox(height: 10),

            // Job info
            RichText(
              text: TextSpan(
                style: const TextStyle(color: Colors.black87, fontSize: 15),
                children: [
                  TextSpan(
                      text: job.type,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  const TextSpan(text: " • "),
                  TextSpan(
                      text: job.level,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  const TextSpan(text: " • Est. Budget: "),
                  TextSpan(
                      text: job.budget,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            ),

            const SizedBox(height: 10),

            LayoutBuilder(
              builder: (context, constraints) {
                final textStyle = const TextStyle(fontSize: 14);

                final textPainter = TextPainter(
                  text: TextSpan(text: job.description, style: textStyle),
                  maxLines: 2,
                  textDirection: TextDirection.ltr,
                )..layout(maxWidth: constraints.maxWidth);

                final isOverflowing = textPainter.didExceedMaxLines;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Fixed-height 2-line text block
                    Text(
                      job.description,
                      style: textStyle,
                      maxLines: 2,
                      overflow:
                      isOverflowing ? TextOverflow.ellipsis : TextOverflow.visible,
                    ),

                    // Always push "Read more" BELOW text block
                    if (isOverflowing) ...[
                      const SizedBox(height: 4),
                      GestureDetector(
                        onTap: () {
                          _showDescriptionDialog(context, job.description);
                        },
                        child: const Text(
                          "Read more",
                          style: TextStyle(
                            fontSize: 14,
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

            // Skills/Tags section with limit functionality
            _buildTags(job.skills),

            const SizedBox(height: 8),
            const Divider(),
            const SizedBox(height: 6),

        Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// LEFT COLUMN
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      infoItem(
                        icon: Icons.verified,
                        text: "Payment verified",
                        iconColor: Colors.green,
                      ),
                      const SizedBox(height: 10),
                      infoItem(
                        icon: Icons.assignment_outlined,
                        text: "Proposals: ${job.proposals}",
                      ),
                      const SizedBox(height: 10),
                      infoItem(
                        icon: Icons.money,
                        text: job.budget,
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 15),

                /// RIGHT COLUMN
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      infoItem(
                        icon: Icons.calendar_today,
                        text: job.projectType, // One time project
                      ),
                      const SizedBox(height: 10),
                      infoItem(
                        icon: Icons.location_on_outlined,
                        text: job.location,
                      ),
                      const SizedBox(height: 10),
                      infoItem(
                        icon: Icons.access_time_outlined,
                        text: job.postedAgo,
                      ),
                    ],
                  ),
                ),
              ],
            ),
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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 14),
            softWrap: true,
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
              padding: const EdgeInsetsGeometry.fromSTEB(18, 15, 12, 20),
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
                      maxHeight: 300, // 👈 keeps popup small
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