class Freelancer {
  final String id;
  final String name;
  final String memberHeading;  // ✅ NEW FIELD
  final String hourlyRate;
  final String country;
  final String countryCode; // ✅ NEW FIELD FOR FLAG
  final String avatar;
  final String logo;  // ✅ NEW FIELD (you already had avatar, adding logo separately)
  final double rating;
  final int successRate;
  final List<String> skills;
  final bool isFav;
  final String memberRegisterDate; // ✅ NEW FIELD

  Freelancer({
    required this.id,
    required this.name,
    required this.memberHeading,  // ✅ NEW
    required this.hourlyRate,
    required this.country,
    required this.countryCode, // ✅ NEW
    required this.avatar,
    required this.logo,  // ✅ NEW
    required this.rating,
    required this.successRate,
    required this.skills,
    required this.isFav,
    required this.memberRegisterDate, // ✅ NEW
  });

  static String _parseCountryCode(Map<String, dynamic> json) {
    final shortCode = json['country_code_short']?.toString().trim();
    if (shortCode != null && shortCode.length == 2) {
      return shortCode;
    }
    final countryCode = json['country_code']?.toString().trim();
    if (countryCode != null && countryCode.length == 2) {
      return countryCode;
    }
    // Fallback to mapping country name
    final countryName = (json['country_name'] ?? '').toString().trim().toLowerCase();
    if (countryName.isEmpty) return '';
    
    final Map<String, String> nameToCode = {
      'india': 'in',
      'united states': 'us',
      'united states of america': 'us',
      'usa': 'us',
      'united kingdom': 'gb',
      'uk': 'gb',
      'great britain': 'gb',
      'bangladesh': 'bd',
      'pakistan': 'pk',
      'canada': 'ca',
      'australia': 'au',
      'germany': 'de',
      'france': 'fr',
      'spain': 'es',
      'italy': 'it',
      'netherlands': 'nl',
      'brazil': 'br',
      'philippines': 'ph',
      'ukraine': 'ua',
      'russia': 'ru',
      'vietnam': 'vn',
      'indonesia': 'id',
      'malaysia': 'my',
      'singapore': 'sg',
      'turkey': 'tr',
      'egypt': 'eg',
      'nepal': 'np',
      'sri lanka': 'lk',
      'nigeria': 'ng',
      'south africa': 'za',
      'kenya': 'ke',
      'united arab emirates': 'ae',
      'uae': 'ae',
      'saudi arabia': 'sa',
    };
    return nameToCode[countryName] ?? '';
  }

  factory Freelancer.fromJson(Map<String, dynamic> json) {
    print("RAW is_fav: ${json['is_fav']}");
    print("PARSED isFav: ${json['is_fav'].toString() == "1"}");

    return Freelancer(
      id: json['member_id']?.toString() ?? '',
      name: json['member_name'] ?? '',
      memberHeading: json['member_heading'] ?? '',  // ✅ ADDED
      hourlyRate: json['member_hourly_rate'] ?? '0',
      country: json['country_name'] ?? '',
      countryCode: _parseCountryCode(json), // ✅ ADDED
      avatar: json['user_logo'] ?? '',
      logo: json['user_logo'] ?? '',  // ✅ ADDED (same as avatar in this case)
      rating: double.tryParse(json['avg_rating']?.toString() ?? '0') ?? 0,
      successRate: int.tryParse(json['success_rate']?.toString() ?? '0') ?? 0,
      isFav: json['is_fav'].toString() == "1",
      skills: (json['user_skill'] as List? ?? [])
          .map((e) => e['skill_name'].toString())
          .toList(),
      memberRegisterDate: json['member_register_date']?.toString() ?? '', // ✅ ADDED
    );
  }
}