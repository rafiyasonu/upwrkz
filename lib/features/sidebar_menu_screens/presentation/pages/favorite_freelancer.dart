import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/localization/t.dart';
import 'package:upwrkz/features/profile/presentation/pages/profile.dart';
import '../../../../Utils/auth_user.dart';
import '../../../../core/routes/smooth_route.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';

class Freelancer {
  final String id;
  final String name;
  final String avatar;
  final double rating;
  final String country;
  final int hourlyRate;

  Freelancer({
    required this.id,
    required this.name,
    required this.avatar,
    required this.rating,
    required this.country,
    required this.hourlyRate,
  });

  factory Freelancer.fromJson(Map<String, dynamic> json) {
    return Freelancer(
      id: json['member_id']?.toString() ?? '',
      name: json['member_name'] ?? t('unknown', fallback: 'Unknown'),
      avatar: json['user_logo'] ?? '',
      rating: double.tryParse(json['avg_rating']?.toString() ?? '0') ?? 0,
      country: json['country_name'] ?? t('unknown', fallback: 'Unknown'),
      hourlyRate:
      int.tryParse(json['member_hourly_rate']?.toString() ?? '0') ?? 0,
    );
  }
}

class FavoriteFreelancer extends StatefulWidget {
  const FavoriteFreelancer({super.key});

  @override
  State<FavoriteFreelancer> createState() => _FavoriteFreelancerState();
}

class _FavoriteFreelancerState extends State<FavoriteFreelancer> {
  final AuthUser _authUser = AuthUser();

  List<Freelancer> freelancers = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchFreelancers();
  }

  Future<void> fetchFreelancers() async {
    setState(() => isLoading = true);

    final response = await _authUser.callApi(
      method: "GET",
      api: "/user/favorite_freelancer",
      extraQuery: {
        "page": "1",
      },
    );

    if (response != null && response['status'] == 1) {
      final list = response['response']?['data']?['list'] ?? [];

      freelancers = (list as List)
          .map((e) => Freelancer.fromJson(e))
          .toList();
    }

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F4F1),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(15, 0, 15, 15),
          child: Column(
            children: [
              /// HEADER
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    t('my_favorite_freelancers', fallback: "My Favorite Freelancers"),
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

              const SizedBox(height: 20),

              /// BODY
              Expanded(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                    : freelancers.isEmpty
                    ? Center(child: Text(t('no_favorites_found', fallback: "No favorites found")))
                    : RefreshIndicator(
                  onRefresh: fetchFreelancers,
                  child: ListView.builder(
                    itemCount: freelancers.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding:
                        const EdgeInsets.only(bottom: 15),
                        child: FreelancerCard(
                          freelancer: freelancers[index],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Freelancer Card Widget
class FreelancerCard extends StatelessWidget {
  final Freelancer freelancer;

  const FreelancerCard({super.key, required this.freelancer});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        Navigator.push(
          context,
          smoothRoute(PublicProfile( memberId: freelancer.id,
            profileId: freelancer.id,)),
        );
      },
      child: Card(
        color: Colors.white,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// TOP ROW
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.grey.shade200,
                    backgroundImage: freelancer.avatar.isNotEmpty
                        ? NetworkImage(freelancer.avatar)
                        : null,
                    child: freelancer.avatar.isEmpty
                        ? const Icon(Icons.person)
                        : null,
                  ),
                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          freelancer.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),

                        /// Rating
                        Row(
                          children: [
                            const Icon(Icons.star,
                                size: 14, color: Colors.amber),
                            const SizedBox(width: 4),
                            Text(
                              freelancer.rating.toString(),
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              /// LOCATION + RATE
              Row(
                children: [
                  const Icon(Icons.location_on,
                      size: 14, color: Colors.black38),
                  const SizedBox(width: 4),
                  Text(freelancer.country),
                  const Spacer(),
                  Text(
                    "\$${freelancer.hourlyRate}/hr",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}