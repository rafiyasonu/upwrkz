import 'package:flutter/material.dart';
import 'package:upwrkz/Utils/auth_user.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/localization/t.dart';
import 'package:upwrkz/core/widgets/sidebar/sidebar.dart';

class EndContractScreen extends StatefulWidget {
  final String contractId;

  const EndContractScreen({super.key, required this.contractId});

  @override
  State<EndContractScreen> createState() => _EndContractScreenState();
}

class _EndContractScreenState extends State<EndContractScreen> {
  // Rating variables
  double skillsRating = 0.0;
  double qualityRating = 0.0;
  double availabilityRating = 0.0;
  double deadlinesRating = 0.0;
  double communicationRating = 0.0;
  double cooperationRating = 0.0;

  String feedbackText = '';
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool isLoading = false;

  // Add these variables for freelancer data
  Map<String, dynamic>? freelancerData;
  bool isLoadingFreelancer = true;

  @override
  void initState() {
    super.initState();
    // Fetch freelancer data when screen loads
    // _fetchContractData();
  }

  // Future<void> _fetchContractData() async {
  //   setState(() => isLoadingFreelancer = true);
  //
  //   try {
  //     final res = await AuthUser().callApi(
  //       method: "GET",
  //       api: "/contract/details/${widget.contractId}",
  //       requireAuth: true,
  //     );
  //
  //     if (res["status"] == 1 && res["data"] != null) {
  //       setState(() {
  //         freelancerData = res["data"];
  //       });
  //     } else {
  //       // Handle error or show default data
  //       _showErrorSnackbar(res["message"] ?? "Failed to load contract data");
  //     }
  //   } catch (e) {
  //     _showErrorSnackbar("Error loading contract data: $e");
  //   } finally {
  //     if (mounted) {
  //       setState(() => isLoadingFreelancer = false);
  //     }
  //   }
  // }

  void _showErrorSnackbar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    }
  }

  // Calculate total score
  double get totalScore {
    return (skillsRating +
            qualityRating +
            availabilityRating +
            deadlinesRating +
            communicationRating +
            cooperationRating) /
        6;
  }

  // Build rating row
  Widget _buildRatingRow(
    String label,
    double rating,
    Function(double) onRatingChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
          ),
          SizedBox(
            height: 30,
            child: ListView.builder(
              shrinkWrap: true,
              scrollDirection: Axis.horizontal,
              itemCount: 5,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      onRatingChanged(index + 1.0);
                    });
                  },
                  child: Icon(
                    index < rating.floor() ? Icons.star : Icons.star_border,
                    color: index < rating.floor()
                        ? Colors.amber
                        : Colors.grey.shade400,
                    size: 28,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Submit feedback function
  Future<void> _submitFeedback() async {
    if (totalScore == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t(
              'please_rate_category',
              fallback: 'Please rate at least one category',
            ),
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final feedbackData = {
        'c_id': widget.contractId,
        'skills': skillsRating.toInt(),
        'quality': qualityRating.toInt(),
        'availability': availabilityRating.toInt(),
        'deadlines': deadlinesRating.toInt(),
        'communication': communicationRating.toInt(),
        'cooperation': cooperationRating.toInt(),
        'comment': feedbackText,
        'pushtarget': '1', // ✅ Enable Push Notification
      };
      final res = await AuthUser().callApi(
        method: "CUSTOM_POST",
        api: "/workroom/end_contact",
        data: feedbackData,
        requireAuth: true,
      );

      print('Feedback response: $res');

      if (!mounted) return;

      if (res["status"] == 1) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              t(
                'feedback_submitted_success',
                fallback: 'Feedback submitted successfully!',
              ),
            ),
            backgroundColor: Colors.green.shade600,
          ),
        );

        // Navigate back after successful submission
        Future.delayed(const Duration(seconds: 1), () {
          if (mounted) {
            Navigator.pop(context, true); // Return success flag
          }
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              res["message"] ??
                  t(
                    'failed_to_submit_feedback',
                    fallback: 'Failed to submit feedback',
                  ),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print('Feedback submission error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(t('error', fallback: 'Error: $e')),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Widget _buildFreelancerInfoCard() {
    if (isLoadingFreelancer) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Row(
          children: [
            CircleAvatar(radius: 30, backgroundColor: Colors.grey),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 120,
                    height: 20,
                    child: LinearProgressIndicator(color: AppColors.primary),
                  ),
                  SizedBox(height: 8),
                  SizedBox(
                    width: 80,
                    height: 16,
                    child: LinearProgressIndicator(color: AppColors.primary),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final freelancerName =
        freelancerData?['freelancer_name'] ??
        t('freelancer', fallback: 'Freelancer');
    final contractTitle =
        freelancerData?['contract_title'] ??
        t('contract', fallback: 'Contract');
    final profileImage =
        freelancerData?['freelancer_profile_image'] ??
        'assets/images/profileimg.png';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Profile Image
          CircleAvatar(
            radius: 30,
            backgroundImage: NetworkImage(profileImage),
            onBackgroundImageError: (exception, stackTrace) {
              // Fallback to asset image if network image fails
            },
            child: Image.asset(
              "assets/images/profileimg.png",
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 16),

          // Freelancer Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  freelancerName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  contractTitle,
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final freelancerName =
        freelancerData?['freelancer_name'] ??
        t('the_freelancer', fallback: 'the freelancer');

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF6F4F1),
      drawer: const Sidebar(),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsetsGeometry.fromSTEB(15, 35, 15, 0),
            child: Row(
              children: [
                /// Back
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: const Icon(
                    Icons.arrow_back,
                    size: 24,
                    color: Colors.black,
                  ),
                ),

                const SizedBox(width: 12),

                /// Title
                Text(
                  t('end_contract', fallback: "End Contract"),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                //
                // const Spacer(),
                //
                // /// Notification icon
                // GestureDetector(
                //   onTap: () {
                //     Navigator.push(
                //       context,
                //       MaterialPageRoute(
                //         builder: (context) => const NotificationScreen(),
                //       ),
                //     );
                //   },
                //   child: Stack(
                //     clipBehavior: Clip.none,
                //     children: [
                //       Container(
                //         height: 38,
                //         width: 38,
                //         decoration: const BoxDecoration(
                //           shape: BoxShape.circle,
                //           color: Color(0xFF1F5F1A),
                //         ),
                //         child: const Icon(
                //           Icons.notifications_none,
                //           color: Colors.white,
                //           size: 22,
                //         ),
                //       ),
                //       Positioned(
                //         top: -2,
                //         right: -2,
                //         child: Container(
                //           height: 13,
                //           width: 13,
                //           decoration: BoxDecoration(
                //             color: const Color(0xFF7ED321),
                //             shape: BoxShape.circle,
                //             border: Border.all(
                //               color: Colors.white,
                //               width: 2,
                //             ),
                //           ),
                //         ),
                //       ),
                //     ],
                //   ),
                // )
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    t('leave_feedback', fallback: "Leave Feedback"),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Ratings Table
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Skills Rating
                        _buildRatingRow(
                          t('skills', fallback: "Skills"),
                          skillsRating,
                          (rating) {
                            setState(() => skillsRating = rating);
                          },
                        ),

                        const Divider(height: 20),

                        // Quality Rating
                        _buildRatingRow(
                          t('quality', fallback: "Quality"),
                          qualityRating,
                          (rating) {
                            setState(() => qualityRating = rating);
                          },
                        ),

                        const Divider(height: 20),

                        // Availability Rating
                        _buildRatingRow(
                          t('availability', fallback: "Availability"),
                          availabilityRating,
                          (rating) {
                            setState(() => availabilityRating = rating);
                          },
                        ),

                        const Divider(height: 20),

                        // Deadlines Rating
                        _buildRatingRow(
                          t('deadlines', fallback: "Deadlines"),
                          deadlinesRating,
                          (rating) {
                            setState(() => deadlinesRating = rating);
                          },
                        ),

                        const Divider(height: 20),

                        // Communication Rating
                        _buildRatingRow(
                          t('communication', fallback: "Communication"),
                          communicationRating,
                          (rating) {
                            setState(() => communicationRating = rating);
                          },
                        ),

                        const Divider(height: 20),

                        // Cooperation Rating
                        _buildRatingRow(
                          t('cooperation', fallback: "Cooperation"),
                          cooperationRating,
                          (rating) {
                            setState(() => cooperationRating = rating);
                          },
                        ),

                        const SizedBox(height: 20),

                        // Total Score
                        Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 16,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                t('total_score', fallback: "Total Score:"),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                              Row(
                                children: [
                                  Text(
                                    totalScore.toStringAsFixed(1),
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.amber,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.star,
                                    color: Colors.amber,
                                    size: 20,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Share Experience Section
                  Text(
                    t('share_experience', fallback: "Share your experience"),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TextField(
                      maxLines: 5,
                      decoration: InputDecoration(
                        hintText: t(
                          'tell_experience',
                          fallback:
                              "Tell us about your experience working with $freelancerName...",
                        ),
                        hintStyle: TextStyle(color: Colors.grey.shade500),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.all(16),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      onChanged: (value) {
                        setState(() => feedbackText = value);
                      },
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : _submitFeedback,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF64BE43),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        elevation: 0,
                      ),
                      child: isLoading
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              t('submit_feedback', fallback: "Submit Feedback"),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
