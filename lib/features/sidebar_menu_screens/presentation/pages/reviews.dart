import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/localization/t.dart';

import '../../../../Utils/auth_user.dart';
import '../../../../Utils/date_formatter.dart';
import '../../../../Utils/sidebar_state.dart';
import '../../../../core/session/session.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';

class Reviews extends StatefulWidget {
  final String? memberId; // Add optional memberId parameter

  const Reviews({super.key, this.memberId}); // Update constructor

  @override
  State<Reviews> createState() => _ReviewsState();
}

class _ReviewsState extends State<Reviews> {
  int selectedIndex = 0;
  final navItems = buildNavItems();

  List reviews = [];
  bool isLoading = true;
  bool isLoadingMore = false;
  bool hasMorePages = true;
  int currentPage = 1;

  final ScrollController _scrollController = ScrollController();

  bool _isTextOverflow(
    String text,
    TextStyle style,
    double maxWidth, {
    int maxLines = 2,
  }) {
    final textPainter = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: maxLines,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: maxWidth);

    return textPainter.didExceedMaxLines;
  }

  @override
  void initState() {
    super.initState();
    fetchReviews();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      loadMoreReviews();
    }
  }

  Future<void> loadMoreReviews() async {
    if (isLoadingMore || !hasMorePages) return;

    setState(() {
      isLoadingMore = true;
    });

    await fetchReviews(page: currentPage + 1);
  }

  Future<void> fetchReviews({int? page}) async {
    try {
      final pageToLoad = page ?? currentPage;

      // Use widget.memberId if provided, otherwise use current user's memberId
      final targetMemberId = widget.memberId ?? userSession.memberId;

      final res = await AuthUser().callApi(
        method: "GET",
        api: "/user/reviews",
        extraQuery: {
          // Add extraQuery instead of data for GET requests
          "member_id": targetMemberId,
          "originatesoft_lang": "en",
          "page": pageToLoad.toString(),
        },
      );

      debugPrint("📥 Reviews API Response for page $pageToLoad = $res");

      if (!mounted) return;

      if (res != null && res["status"] == 1) {
        final list = res["response"]?["data"]?["list"] ?? [];

        // Extract pagination info - adjust based on your API response structure
        final totalPages =
            res["response"]?["data"]?["total_pages"] ??
            res["response"]?["total_pages"] ??
            res["response"]?["data"]?["last_page"] ??
            0;

        final currentPageFromResponse =
            res["response"]?["data"]?["current_page"] ??
            res["response"]?["current_page"] ??
            pageToLoad;

        setState(() {
          if (page == null || page == 1) {
            // First load or refresh
            reviews = List<Map<String, dynamic>>.from(list);
            currentPage = 1;
          } else {
            // Load more - append new reviews
            reviews.addAll(List<Map<String, dynamic>>.from(list));
            currentPage = page;
          }

          // Check if there are more pages
          if (totalPages > 0) {
            hasMorePages = currentPage < totalPages;
          } else {
            // If total_pages not provided, check if we got fewer items than expected
            // Assuming 10 items per page (adjust based on your API)
            hasMorePages = list.length >= 10;
          }

          isLoading = false;
          isLoadingMore = false;
        });

        // ⭐ update sidebar badge (only if viewing own reviews)
        if (widget.memberId == null ||
            widget.memberId == userSession.memberId) {
          // Count only reviews where the user is the reviewer? Adjust logic as needed
          reviewCount.value = reviews.length;
        }
      } else {
        setState(() {
          isLoading = false;
          isLoadingMore = false;
        });
      }
    } catch (e) {
      debugPrint("❌ Reviews API Error: $e");
      if (mounted) {
        setState(() {
          isLoading = false;
          isLoadingMore = false;
        });
      }
    }
  }

  Future<void> _refreshReviews() async {
    setState(() {
      currentPage = 1;
      hasMorePages = true;
      isLoading = true;
    });
    await fetchReviews(page: 1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // ------------------ APP BAR ------------------
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(Icons.arrow_back, color: Colors.black),
        ),
        title: Text(
          t('reviews', fallback: "Reviews"),
          style: const TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // ------------------ BODY ------------------
      body: RefreshIndicator(
        onRefresh: _refreshReviews,
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              )
            : reviews.isEmpty
            ? Center(
                child: Text(
                  t('no_reviews_available', fallback: "No reviews available"),
                ),
              )
            : ListView.separated(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(15, 20, 15, 30),
                itemCount: reviews.length + (hasMorePages ? 1 : 0),
                separatorBuilder: (_, __) => const SizedBox(height: 20),
                itemBuilder: (context, index) {
                  // Show loading indicator at the bottom
                  if (index == reviews.length) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: isLoadingMore
                            ? const SizedBox(
                                height: 24,
                                width: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.primary,
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                    );
                  }

                  final item = reviews[index];

                  return _buildReviewItem(
                    name: item["member_name"] ?? "",
                    date: DateFormatter.formatDateTime(
                      item["review_date"] ?? "",
                    ),
                    profile: item["logo"] ?? "",
                    rating:
                        double.tryParse(
                          item["average_review"]?.toString() ?? "0",
                        ) ??
                        0,
                    review: item["review_comments"] ?? "",
                  );
                },
              ),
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
          backgroundImage: profile.isNotEmpty ? NetworkImage(profile) : null,
          child: profile.isEmpty ? const Icon(Icons.person, size: 18) : null,
        ),

        const SizedBox(width: 10),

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
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    date,
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                ],
              ),

              const SizedBox(height: 2),

              // ⭐ Star Rating
              _buildStars(rating),

              const SizedBox(height: 5),

              // Review text + Read More
              LayoutBuilder(
                builder: (context, constraints) {
                  final textStyle = const TextStyle(
                    color: Colors.black87,
                    fontSize: 14,
                  );

                  final isOverflow = _isTextOverflow(
                    review,
                    textStyle,
                    constraints.maxWidth,
                  );

                  return GestureDetector(
                    onTap: isOverflow
                        ? () => _showFullReviewDialog(review)
                        : null,
                    child: RichText(
                      text: TextSpan(
                        text: review,
                        style: textStyle,
                        children: isOverflow
                            ? [
                                TextSpan(
                                  text: t('read_more', fallback: "  Read More"),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.blue,
                                  ),
                                ),
                              ]
                            : [],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Show full review in dialog when "Read More" is tapped
  void _showFullReviewDialog(String review) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t('full_review', fallback: "Full Review")),
        content: Text(review),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t('close', fallback: "Close")),
          ),
        ],
      ),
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
          const Icon(Icons.star, color: Color(0xffFFD700), size: 14),

        if (halfStar)
          const Icon(Icons.star_half, color: Color(0xffFFD700), size: 14),

        for (int i = 0; i < (5 - fullStars - (halfStar ? 1 : 0)); i++)
          const Icon(Icons.star_border, color: Color(0xffFFD700), size: 14),
      ],
    );
  }
}
