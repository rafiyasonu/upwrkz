import 'package:flutter/material.dart';

import '../../../../Utils/auth_user.dart';
import '../../../../core/widgets/bottom_navigation/bottom_navigation bar.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';

class Reviews extends StatefulWidget {
  const Reviews({super.key});

  @override
  State<Reviews> createState() => _ReviewsState();
}
class _ReviewsState extends State<Reviews> {
  int selectedIndex = 0;
  final navItems = buildNavItems();

  List reviews = [];
  bool isLoading = true;

  String formatDate(String raw) {
    if (raw.isEmpty) return "";
    final date = DateTime.tryParse(raw);
    if (date == null) return raw;
    return "${date.day}-${date.month}-${date.year}";
  }


  @override
  void initState() {
    super.initState();
    fetchReviews();
  }

  Future<void> fetchReviews() async {
    try {
      final res = await AuthUser().callApi(
        method: "GET",
        api: "/user/reviews", // ✅ correct endpoint
        data: {
          "page": "1",
        },
      );

      debugPrint("📥 Reviews API Response = $res");

      if (!mounted) return;

      if (res != null && res["status"] == 1) {
        setState(() {
          reviews =
          List<Map<String, dynamic>>.from(res["response"]["data"]["list"]);
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint("❌ Reviews API Error: $e");
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // ------------------ APP BAR ------------------
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(Icons.arrow_back, color: Colors.black),
        ),
        title: const Text(
          "Reviews",
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // ------------------ BODY ------------------
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : reviews.isEmpty
          ? const Center(child: Text("No reviews available"))
          : ListView.separated(
        padding: const EdgeInsets.fromLTRB(15, 20, 15, 30),
        itemCount: reviews.length,
        separatorBuilder: (_, __) => const SizedBox(height: 20),
        itemBuilder: (context, index) {
          final item = reviews[index];

          return _buildReviewItem(
            name: item["member_name"] ?? "",
            date: formatDate(item["review_date"] ?? ""),
            profile: item["logo"] ?? "",
            rating: double.tryParse(
                item["average_review"]?.toString() ?? "0") ??
                0,
            review: item["review_comments"] ?? "",
          );
        },
      ),
      bottomNavigationBar: AppBottomNavigationBar(
        selectedIndex: selectedIndex,
        items: navItems,
        onItemSelected: (index) => setState(() => selectedIndex = index),
      ),
    );
  }

  // ----------------------------
  // ⭐ Review Item Widget
  // ----------------------------
  Widget _buildReviewItem({
    required String name,
    required String date,
    required String profile,
    required double rating,
    required String review,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Avatar
        CircleAvatar(
          radius: 18,
          backgroundImage: profile.isNotEmpty
              ? NetworkImage(profile)
              : null,
          child: profile.isEmpty
              ? const Icon(Icons.person, size: 18)
              : null,
        ),

        const SizedBox(width: 12),

        // Content
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Name + Date
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    date,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 4),

              // ⭐ Star Rating
              _buildStars(rating),

              const SizedBox(height: 4),

              // Review text + Read More
              RichText(
                text: TextSpan(
                  text: review,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 14,
                  ),
                  children: const [
                    TextSpan(
                      text: "Read More",
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ----------------------------
  // ⭐ Star Rating Builder
  // ----------------------------
  Widget _buildStars(double rating) {
    int fullStars = rating.floor();
    bool halfStar = rating - fullStars >= 0.5;

    return Row(
      children: [
        for (int i = 0; i < fullStars; i++)
          const Icon(Icons.star, color: Color(0xffFFD700), size: 18),

        if (halfStar)
          const Icon(Icons.star_half, color: Color(0xffFFD700), size: 18),

        for (int i = 0; i < (5 - fullStars - (halfStar ? 1 : 0)); i++)
          const Icon(Icons.star_border, color: Color(0xffFFD700), size: 18),
      ],
    );
  }

}
