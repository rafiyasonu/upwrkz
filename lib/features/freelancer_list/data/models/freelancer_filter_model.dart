class FreelancerFilterResponse {
  final List<Skill> allSkills;
  final List<LocationModel> allLocation;
  final int maxHourlyRate;

  FreelancerFilterResponse({
    required this.allSkills,
    required this.allLocation,
    required this.maxHourlyRate,
  });

  factory FreelancerFilterResponse.fromJson(Map<String, dynamic> json) {
    return FreelancerFilterResponse(
      allSkills: (json['all_skills'] as List)
          .map((e) => Skill.fromJson(e))
          .toList(),
      allLocation: (json['all_location'] as List)
          .map((e) => LocationModel.fromJson(e))
          .toList(),
      maxHourlyRate: int.parse(json['max_houry_rate'].toString()),
    );
  }
}
class Skill {
  final String id;
  final String key;
  final String name;

  Skill({
    required this.id,
    required this.key,
    required this.name,
  });

  factory Skill.fromJson(Map<String, dynamic> json) {
    return Skill(
      id: json['skill_id'],
      key: json['skill_key'],
      name: json['skill_name'],
    );
  }
}
class LocationModel {
  final String code;
  final String name;
  final String shortCode;

  LocationModel({
    required this.code,
    required this.name,
    required this.shortCode,
  });

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      code: json['country_code'],
      name: json['country_name'],
      shortCode: json['country_code_short'] ?? '',
    );
  }
}
