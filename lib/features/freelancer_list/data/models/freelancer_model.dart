class Freelancer {
  final String id;
  final String name;
  final String memberHeading;  // ✅ NEW FIELD
  final String hourlyRate;
  final String country;
  final String avatar;
  final String logo;  // ✅ NEW FIELD (you already had avatar, adding logo separately)
  final double rating;
  final int successRate;
  final List<String> skills;
  final bool isFav;

  Freelancer({
    required this.id,
    required this.name,
    required this.memberHeading,  // ✅ NEW
    required this.hourlyRate,
    required this.country,
    required this.avatar,
    required this.logo,  // ✅ NEW
    required this.rating,
    required this.successRate,
    required this.skills,
    required this.isFav,
  });

  factory Freelancer.fromJson(Map<String, dynamic> json) {
    print("RAW is_fav: ${json['is_fav']}");
    print("PARSED isFav: ${json['is_fav'].toString() == "1"}");

    return Freelancer(
      id: json['member_id']?.toString() ?? '',
      name: json['member_name'] ?? '',
      memberHeading: json['member_heading'] ?? '',  // ✅ ADDED
      hourlyRate: json['member_hourly_rate'] ?? '0',
      country: json['country_name'] ?? '',
      avatar: json['user_logo'] ?? '',
      logo: json['user_logo'] ?? '',  // ✅ ADDED (same as avatar in this case)
      rating: double.tryParse(json['avg_rating']?.toString() ?? '0') ?? 0,
      successRate: int.tryParse(json['success_rate']?.toString() ?? '0') ?? 0,
      isFav: json['is_fav'].toString() == "1",
      skills: (json['user_skill'] as List? ?? [])
          .map((e) => e['skill_name'].toString())
          .toList(),
    );
  }
}