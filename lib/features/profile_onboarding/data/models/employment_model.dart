class Employment {
  final String id;
  final String company;
  final String title;
  final String city;
  final String country;
  final String from;
  final String? to;
  final bool isCurrent;
  final String description;

  Employment.fromJson(Map<String, dynamic> json)
      : id = json["employment_id"],
        company = json["employment_company"],
        title = json["employment_title"],
        city = json["employment_city"],
        country = json["country_name"] ?? "",
        from = json["employment_from"],
        to = json["employment_to"],
        isCurrent = json["employment_is_working_on"] == "1",
        description = json["employment_description"] ?? "";
}