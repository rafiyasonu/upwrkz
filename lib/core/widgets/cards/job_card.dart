import 'package:flutter/material.dart';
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

            Text(
              job.description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14),
            ),

            const SizedBox(height: 14),

            // Skills/Tags section with limit functionality
            _buildTags(job.skills),

            const SizedBox(height: 10),
            const Divider(),
            const SizedBox(height: 8),

            Row(
              children: [
                // Payment verified
                Flexible(
                  flex: 3,
                  child: Row(
                    children: [
                      Icon(
                        job.isPaymentVerified
                            ? Icons.verified
                            : Icons.info_outline,
                        color: Colors.green,
                        size: 20,
                      ),
                      const SizedBox(width: 5),
                      const Flexible(
                        child: Text(
                          "Payment verified",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 10),

                // Proposals
                Flexible(
                  flex: 2,
                  child: Text(
                    "Proposals: ${job.proposals}",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                ),

                const SizedBox(width: 10),

                // Location
                Flexible(
                  flex: 3,
                  child: Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 18,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          job.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                // Project type
                Flexible(
                  flex: 3,
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today,
                          size: 18, color: Colors.grey),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          job.projectType,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 10),

                // Price
                Flexible(
                  flex: 2,
                  child: Text(
                    job.budget,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                ),

                const SizedBox(width: 10),

                // Posted ago
                Flexible(
                  flex: 3,
                  child: Row(
                    children: [
                      const Icon(Icons.access_time_outlined, size: 18),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          job.postedAgo,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}