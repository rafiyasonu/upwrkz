class ProjectCategory {
  final String id; // category_id ✅ (USED IN API)
  final String name; // category_name ✅ (USED IN UI)
  final List<ProjectSubCategory> subCategories;

  ProjectCategory({
    required this.id,
    required this.name,
    required this.subCategories,
  });

  factory ProjectCategory.fromJson(Map<String, dynamic> json) {
    return ProjectCategory(
      id: json['category_id'].toString(),
      name: json['category_name'],
      subCategories: (json['subcategory'] as List)
          .map((e) => ProjectSubCategory.fromJson(e))
          .toList(),
    );
  }
}

class ProjectSubCategory {
  final String id;   // category_subchild_id ✅ (USED IN API)
  final String name; // category_subchild_name ✅ (USED IN UI)

  ProjectSubCategory({
    required this.id,
    required this.name,
  });

  factory ProjectSubCategory.fromJson(Map<String, dynamic> json) {
    return ProjectSubCategory(
      id: json['category_subchild_id'].toString(),
      name: json['category_subchild_name'],
    );
  }
}
