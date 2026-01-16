class ProjectOptionStore {
  static Map<String, dynamic>? raw;

  static Map<String, dynamic> get duration =>
      raw?["all_projectDuration"] ?? {};

  static Map<String, dynamic> get durationTime =>
      raw?["all_projectDurationTime"] ?? {};

  static List<dynamic> get experienceLevels =>
      raw?["all_projectExperienceLevel"] ?? [];
}
