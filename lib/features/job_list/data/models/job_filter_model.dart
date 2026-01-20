class JobFilterResponse {
  final List<Category> categories;
  final List<SimpleOption> jobTypes;
  final List<SimpleOption> hourlyTypes;
  final List<ExperienceLevel> experienceLevels;

  JobFilterResponse({
    required this.categories,
    required this.jobTypes,
    required this.hourlyTypes,
    required this.experienceLevels,
  });

  factory JobFilterResponse.fromJson(Map<String, dynamic> json) {
    return JobFilterResponse(
      categories: (json["category"] as List? ?? [])
          .map((e) => Category.fromJson(e))
          .toList(),

      jobTypes: (json["job_type"] as List? ?? [])
          .map((e) => SimpleOption.fromJson(e))
          .toList(),

      hourlyTypes: (json["is_hourly"] as List? ?? [])
          .map((e) => SimpleOption.fromJson(e))
          .toList(),

      experienceLevels: (json["experience_level"] as List? ?? [])
          .map((e) => ExperienceLevel.fromJson(e))
          .toList(),
    );
  }
}

/* ===================== CATEGORY ===================== */

class Category {
  final String id;
  final String name;
  final List<SubCategory> subCategories;

  Category({
    required this.id,
    required this.name,
    required this.subCategories,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json["category_id"].toString(),
      name: json["category_name"] ?? "",
      subCategories: (json["sub_category"] as List? ?? [])
          .map((e) => SubCategory.fromJson(e))
          .toList(),
    );
  }
}

/* ===================== SUB CATEGORY ===================== */

class SubCategory {
  final String id;
  final String name;

  SubCategory({
    required this.id,
    required this.name,
  });

  factory SubCategory.fromJson(Map<String, dynamic> json) {
    return SubCategory(
      id: json["category_subchild_id"].toString(),
      name: json["category_subchild_name"] ?? "",
    );
  }
}

/* ===================== SIMPLE OPTION ===================== */

class SimpleOption {
  final String name;
  final String value;

  SimpleOption({
    required this.name,
    required this.value,
  });

  factory SimpleOption.fromJson(Map<String, dynamic> json) {
    return SimpleOption(
      name: json["name"] ?? "",
      value: json["value"].toString(),
    );
  }
}

/* ===================== EXPERIENCE LEVEL ===================== */

class ExperienceLevel {
  final String id;
  final String name;

  ExperienceLevel({
    required this.id,
    required this.name,
  });

  factory ExperienceLevel.fromJson(Map<String, dynamic> json) {
    return ExperienceLevel(
      id: json["experience_level_id"].toString(),
      name: json["experience_level_name"] ?? "",
    );
  }
}