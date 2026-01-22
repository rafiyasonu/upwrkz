import 'package:flutter/material.dart';
import '../../../features/job_list/data/models/job_model.dart';
import '../../../features/job_list/presentation/pages/project_details.dart';

class JobCard extends StatelessWidget {
  final JobModel job;

  const JobCard({super.key, required this.job});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => JobDetails(job: job, projectId: '', isHourly: false,), 
          ),
        );
      },

      child: Container(
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.only(bottom: 15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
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

            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: job.skills
                  .map(
                    (skill) => Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 6),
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
              )
                  .toList(),
            ),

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
