import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/localization/t.dart';
import 'package:upwrkz/features/job_list/presentation/pages/project_details.dart';
import '../../../../Utils/auth_user.dart';
import '../../../../core/routes/smooth_route.dart';
import '../../../job_list/data/models/job_model.dart';
import 'notification.dart';

class FavoriteJobModel {
  final String id;
  final String title;
  final String description;
  final String budget;
  final String postedAgo;
  final String category;
  final String experienceLevel;
  final String projectType;

  FavoriteJobModel({
    required this.id,
    required this.title,
    required this.description,
    required this.budget,
    required this.postedAgo,
    required this.category,
    required this.experienceLevel,
    required this.projectType,
  });

  factory FavoriteJobModel.fromJson(Map<String, dynamic> json) {
    return FavoriteJobModel(
      id: json['project_id']?.toString() ?? '',
      title: json['project_title'] ?? t('no_title', fallback: 'No Title'),
      description: json['project_short_info'] ?? '',
      budget: _getBudget(json),
      postedAgo: _formatDate(json['project_posted_date']),
      category: json['category_name'] ?? '',
      experienceLevel: json['experience_level_name'] ?? '',
      projectType: json['project_type_name'] ?? '',
    );
  }

  /// 🔥 Budget Logic (handles hourly + fixed)
  static String _getBudget(Map<String, dynamic> json) {
    if (json['is_fixed'] == "1" && json['budget'] != null) {
      return "\$${json['budget']}";
    } else if (json['is_hourly'] == "1") {
      return t('hourly', fallback: "Hourly");
    }
    return "N/A";
  }

  static String _formatDate(String? date) {
    if (date == null || date.isEmpty) return '';

    final posted = DateTime.tryParse(date);
    if (posted == null) return '';

    final now = DateTime.now();

    if (posted.isAfter(now)) return t('posted_just_now', fallback: "Posted just now");

    final diff = now.difference(posted);

    if (diff.inSeconds < 60) {
      return t('posted_just_now', fallback: "Posted just now");
    }

    if (diff.inMinutes < 60) {
      return t('posted_minutes_ago', fallback: "Posted ${diff.inMinutes} min ago");
    }

    if (diff.inHours < 24) {
      return t('posted_hours_ago', fallback: "Posted ${diff.inHours} hr ago");
    }

    if (diff.inDays < 30) {
      return t('posted_days_ago', fallback: "Posted ${diff.inDays} day${diff.inDays > 1 ? 's' : ''} ago");
    }

    /// ✅ Accurate month calculation
    int months = (now.year - posted.year) * 12 + (now.month - posted.month);

    // Adjust if current day is less than posted day
    if (now.day < posted.day) {
      months--;
    }

    if (months < 12) {
      return t('posted_months_ago', fallback: "Posted $months month${months > 1 ? 's' : ''} ago");
    }

    /// ✅ Accurate year calculation
    int years = now.year - posted.year;

    // Adjust if current date hasn't reached posted date this year
    if (now.month < posted.month ||
        (now.month == posted.month && now.day < posted.day)) {
      years--;
    }

    return t('posted_years_ago', fallback: "Posted $years year${years > 1 ? 's' : ''} ago");
  }

  JobModel toJobModel() {
    return JobModel(
      id: id,
      title: title,
      description: description,
      type: projectType, // simple mapping
      level: experienceLevel,
      budget: budget,
      projectType: projectType,
      location: "",
      countryCode: "",
      proposals: 0,
      postedAgo: postedAgo,
      isPaymentVerified: true,
      price: budget,
      skills: const [],
      isFav: false,
    );
  }

}

class FavoriteJobs extends StatefulWidget {
  const FavoriteJobs({super.key});

  @override
  State<FavoriteJobs> createState() => _FavoriteJobsState();
}

class _FavoriteJobsState extends State<FavoriteJobs> {
  final AuthUser _authUser = AuthUser();

  List<FavoriteJobModel> jobs = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchJobs();
  }

  Future<void> fetchJobs() async {
    setState(() => isLoading = true);

    final response = await _authUser.callApi(
      method: "GET",
      api: "/user/favorite_project",
      extraQuery: {
        "page": "1",
      },
    );

    if (response != null && response['status'] == 1) {
      final list = response['response']?['data']?['list'] ?? [];

      jobs = (list as List)
          .map((e) => FavoriteJobModel.fromJson(e))
          .toList();
    }

    setState(() => isLoading = false);
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F4F1),
      body: SafeArea(
        child: Column(
          children: [
            /// HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 20, 15, 20),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    t('my_favorite_jobs', fallback: "My Favorite Jobs"),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        smoothRoute(const NotificationScreen()),
                      );
                    },
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          height: 40,
                          width: 40,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFF1F5F1A), // dark green background
                          ),
                          child: const Icon(
                            Icons.notifications_none,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),

                        /// Notification Dot
                        Positioned(
                          top: -2,
                          right: -2,
                          child: Container(
                            height: 14,
                            width: 14,
                            decoration: BoxDecoration(
                              color: const Color(0xFF7ED321), // light green
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),

            /// LIST
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                  : jobs.isEmpty
                  ? Center(child: Text(t('no_favorite_jobs_found', fallback: "No favorite jobs found")))
                  : RefreshIndicator(
                onRefresh: fetchJobs,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  itemCount: jobs.length,
                  separatorBuilder: (_, __) =>
                  const SizedBox(height: 15),
                  itemBuilder: (context, index) {
                    return FavoriteJobCard(job: jobs[index]);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FavoriteJobCard extends StatelessWidget {
  final FavoriteJobModel job;

  const FavoriteJobCard({super.key, required this.job});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          smoothRoute(
            JobDetails(
              job: job.toJobModel(),
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(15),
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
            /// Posted Time
            Text(
              job.postedAgo,
              style: const TextStyle(
                color: Colors.black54,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 8),

            /// Title
            Text(
              job.title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 2),

            /// Category
            Text(
              job.category,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black54,
              ),
            ),

            const SizedBox(height: 8),

            /// Budget + Experience
            Row(
              children: [
                const Icon(Icons.account_balance_wallet_outlined,
                    size: 18, color: Colors.green),
                const SizedBox(width: 6),
                Text(
                  job.budget,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 10),

                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Text(
                    job.experienceLevel,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.orange,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            /// Description
            Text(
              job.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black87,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}