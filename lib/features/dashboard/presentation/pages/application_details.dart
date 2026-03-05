import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

class ApplicationDetailsScreen extends StatefulWidget {
  final bool? isHourly; // true for hourly, false for fixed, null to determine from data
  final String? projectId;
  final Map<String, dynamic>? applicationData;

  const ApplicationDetailsScreen({
    Key? key,
    this.isHourly,
    this.projectId,
    this.applicationData,
  }) : super(key: key);

  @override
  State<ApplicationDetailsScreen> createState() => _ApplicationDetailsScreenState();
}

class _ApplicationDetailsScreenState extends State<ApplicationDetailsScreen> {
  bool isLoading = false;
  late bool isHourlyProject;

  // Mock data - in real app, this would come from API
  final Map<String, dynamic> mockData = {
    "freelancer": {
      "name": "Asharam Pakhira New",
      "role": "Net Programmer",
      "rating": 4.4,
      "location": "Hong Kong",
      "jobSource": "50%",
      "profileImage": null,
    },
    "about": "Inexcute LLP -USA based IT Company with development center located in Ahmedabad-India. We mainly focus on Mobile/Web application development. We deliver beautiful, full-function mobile applications for enterprises of all sizes, in a fraction of the time, it takes to build conventional mobile apps.",
    "coverLetter": "Ghiff", // First screen
    "coverLetter2": "luytrs", // Second screen
    "attachments": [
      {"name": "Screenshot_20260119-132428", "type": "PNG"},
      {"name": "Wallet", "type": "PING"},
    ],
    "milestone": {
      "title": "Ujkyhf",
      "amount": 987.00,
      "dueDate": "2026-03-19",
      "totalBids": 987.00,
    },
    "questions": [
      {"question": "SADASD?", "answer": "High"},
      {"question": "sdsd?", "answer": "uiy"},
    ],
    "workHistory": [
      {
        "title": "PHP DEVELOPER",
        "rating": 5.00,
        "date": "Jul 24, 2022",
        "feedback": "ok",
      },
      {
        "title": "Project 1",
        "rating": 0.67,
        "date": "Mar 22, 2022",
        "feedback": "میز", // Arabic text
      },
      {
        "title": "Content writer - food category",
        "rating": 5.00,
        "date": "Feb 09, 2022",
        "feedback": "Very good freelancer!",
      },
      {
        "title": "Blog Post Mini Storage",
        "rating": 4.67,
        "date": "Feb 09, 2022",
        "feedback": "Good Job! Hope to work with you again in the future.",
      },
    ],
    "portfolio": [
      {
        "title": "Dubizzleclassified",
        "description": "FShop - Advanced Responsive OpenCart Support Ready",
        "date": "Jan 31, 2021",
        "type": "Web & Mobile Design",
      },
      {
        "title": "Giggery i Sverige",
        "description": "Web Development",
        "date": "Jan 01, 2019",
        "type": "Web Development",
      },
      {
        "title": "FShop - Advanced Responsive OpenCart",
        "description": "3 Months Support Ready",
        "date": null,
        "type": null,
      },
    ],
    "employmentHistory": [
      {
        "company": "Originatesoft",
        "location": "kolkata, India",
        "period": "Aug 2016 - Present",
        "role": "Developer",
        "description": "Working",
      },
      {
        "company": "Originate Soft",
        "location": "Kolkata, India",
        "period": "Mar 2015 - Nov 2020",
        "role": "Developer",
        "description": "This is a demo summarysdafdfds sdf asdf 'fsdfasdf",
      },
      {
        "company": "originatesoft",
        "location": "Kolkata, India",
        "period": "Jan 2019 - Feb 2020",
        "role": "app developer",
        "description": "working",
      },
    ],
    "education": [
      {
        "degree": "mca, computer",
        "institution": "ranchi university",
        "period": "2020 - 2022",
        "description": "computer science",
        "location": "India",
      },
      {
        "degree": "Test, IND",
        "institution": "Demo",
        "period": "2012 - 2013",
        "description": "This is a demo summarysdafdfds sdf asdf 'fsdfasdf",
        "location": "India",
      },
      {
        "degree": "10TH, Secondary Education",
        "institution": "P.N.H.S.",
        "period": "2005 - 2005",
        "description": null,
        "location": "India",
      },
    ],
  };

  @override
  void initState() {
    super.initState();
    // Determine if hourly or fixed project
    // In real app, this would come from API or widget.isHourly
    isHourlyProject = widget.isHourly ?? true; // Default to hourly for demo
  }

  @override
  Widget build(BuildContext context) {
    final freelancer = mockData["freelancer"];

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Column(
        children: [

          /// 🔹 GREEN HEADER
          Container(
            padding: const EdgeInsets.only(
              top: 45,
              left: 16,
              right: 16,
              bottom: 20,
            ),
            decoration: const BoxDecoration(
              color: AppColors.primary,
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                const Text(
                  "Application Details",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),

          /// 🔹 CURVED BODY
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0xFFF6F4F1),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(25),
                  topRight: Radius.circular(25),
                ),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),
                    /// 🔹 FREELANCER CARD
                    _modernFreelancerCard(freelancer),

                    const SizedBox(height: 15),

                    _modernSection(
                      title: "Cover Letter",
                      child: Text(
                        isHourlyProject
                            ? mockData["coverLetter"]
                            : mockData["coverLetter2"],
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                    ),

                    if (isHourlyProject) ...[
                      const SizedBox(height: 16),
                      _modernMilestoneCard(),
                    ],

                    const SizedBox(height: 16),
                    _modernQuestions(),

                    const SizedBox(height: 16),
                    _modernAttachments(),

                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _modernFreelancerCard(Map<String, dynamic> freelancer) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: Colors.grey.shade200,
            child: const Icon(Icons.person, size: 32, color: Colors.grey),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  freelancer["name"],
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      freelancer["role"],
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _infoChip(
                      Icons.star,
                      "${freelancer["rating"]}",
                      Colors.orange,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _modernSection({
    required String title,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _modernMilestoneCard() {
    final milestone = mockData["milestone"];

    return _modernSection(
      title: "Milestone",
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                milestone["title"],
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                "\$${milestone["amount"]}",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
              const SizedBox(width: 6),
              Text(
                milestone["dueDate"],
                style: const TextStyle(fontSize: 13),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _modernQuestions() {
    final questions = mockData["questions"];

    return _modernSection(
      title: "Questions",
      child: Column(
        children: questions.map<Widget>((q) {
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  q["question"],
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(q["answer"]),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _modernAttachments() {
    final attachments = mockData["attachments"];

    return _modernSection(
      title: "Attachments",
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: attachments.map<Widget>((att) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.08),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              att["name"],
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _infoChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionButton({
    required String title,
    required Color color,
    required Color textColor,
  }) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Center(
        child: Text(
          title,
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

}