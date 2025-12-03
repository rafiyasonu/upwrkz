class JobModel {
  final String title;
  final String type;
  final String level;
  final String budget;
  final String description;
  final List<String> skills;
  final bool isPaymentVerified;
  final String proposals;
  final String location;
  final String projectType;
  final String price;
  final String postedAgo;

  JobModel({
    required this.title,
    required this.type,
    required this.level,
    required this.budget,
    required this.description,
    required this.skills,
    required this.isPaymentVerified,
    required this.proposals,
    required this.location,
    required this.projectType,
    required this.price,
    required this.postedAgo,
  });
}
