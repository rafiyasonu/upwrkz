import 'package:flutter/material.dart';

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
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsetsGeometry.fromSTEB(15, 20, 15, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildReviewItem(
                name: "Rohit Rane",
                date: "2 Dec 2020, 12:09 PM",
                profile:
                "https://i.pravatar.cc/150?img=32",
                rating: 4.5,
                review:
                "Great experience working with Rafiya. They delivered the project on time...",
              ),

              const SizedBox(height: 20),

              _buildReviewItem(
                name: "Soumya Raj",
                date: "5 Oct 2020, 10:19 PM",
                profile:
                "https://i.pravatar.cc/150?img=47",
                rating: 4.0,
                review:
                "Great experience working with Rafiya. They delivered the project on time...",
              ),

              const SizedBox(height: 20),

              _buildReviewItem(
                name: "Soumya Raj",
                date: "5 Oct 2020, 10:19 PM",
                profile:
                "https://i.pravatar.cc/150?img=18",
                rating: 5.0,
                review:
                "Great experience working with Rafiya. They delivered the project on time...",
              ),
              _buildReviewItem(
                name: "Rohit Rane",
                date: "2 Dec 2020, 12:09 PM",
                profile:
                "https://i.pravatar.cc/150?img=32",
                rating: 4.5,
                review:
                "Great experience working with Rafiya. They delivered the project on time...",
              ),

              const SizedBox(height: 20),

              _buildReviewItem(
                name: "Soumya Raj",
                date: "5 Oct 2020, 10:19 PM",
                profile:
                "https://i.pravatar.cc/150?img=47",
                rating: 4.0,
                review:
                "Great experience working with Rafiya. They delivered the project on time...",
              ),

              const SizedBox(height: 20),

              _buildReviewItem(
                name: "Soumya Raj",
                date: "5 Oct 2020, 10:19 PM",
                profile:
                "https://i.pravatar.cc/150?img=18",
                rating: 5.0,
                review:
                "Great experience working with Rafiya. They delivered the project on time...",
              ),
              _buildReviewItem(
                name: "Rohit Rane",
                date: "2 Dec 2020, 12:09 PM",
                profile:
                "https://i.pravatar.cc/150?img=32",
                rating: 4.5,
                review:
                "Great experience working with Rafiya. They delivered the project on time...",
              ),

              const SizedBox(height: 20),

              _buildReviewItem(
                name: "Soumya Raj",
                date: "5 Oct 2020, 10:19 PM",
                profile:
                "https://i.pravatar.cc/150?img=47",
                rating: 4.0,
                review:
                "Great experience working with Rafiya. They delivered the project on time...",
              ),

              const SizedBox(height: 20),

              _buildReviewItem(
                name: "Soumya Raj",
                date: "5 Oct 2020, 10:19 PM",
                profile:
                "https://i.pravatar.cc/150?img=18",
                rating: 5.0,
                review:
                "Great experience working with Rafiya. They delivered the project on time...",
              ),
            ],
          ),
        ),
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
          backgroundImage: NetworkImage(profile),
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
