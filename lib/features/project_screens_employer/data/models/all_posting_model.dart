class AllPostingModel {
  final String id;
  final String title;
  final String postedDate;
  final bool isHourly;
  final bool isFixed;
  final int bids;
  final int hired;
  final int messages;

  AllPostingModel({
    required this.id,
    required this.title,
    required this.postedDate,
    required this.isHourly,
    required this.isFixed,
    required this.bids,
    required this.hired,
    required this.messages,
  });

  factory AllPostingModel.fromJson(Map<String, dynamic> json) {
    return AllPostingModel(
      id: json["project_id"].toString(),
      title: json["project_title"] ?? "",
      postedDate: json["project_posted_date"] ?? "",
      isHourly: json["is_hourly"] == "1",
      isFixed: json["is_fixed"] == "1",
      bids: int.tryParse(json["bids"].toString()) ?? 0,
      hired: int.tryParse(json["hired"].toString()) ?? 0,
      messages: int.tryParse(json["message"].toString()) ?? 0,
    );
  }

  String get type => isHourly ? "Hourly" : "Fixed";
}