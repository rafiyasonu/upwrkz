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
      id: json['skill_id'].toString(),
      key: json['skill_key'],
      name: json['skill_name'],
    );
  }
}