import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:upwrkz/Utils/auth_user.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/widgets/header/header.dart';
import 'package:upwrkz/core/widgets/sidebar/sidebar.dart';
import 'package:upwrkz/features/sidebar_menu_screens/presentation/pages/notification.dart';

class EndContractScreen extends StatefulWidget {
  const EndContractScreen({Key? key}) : super(key: key);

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

  // Calculate total score
  double get totalScore {
    return (skillsRating + 
            qualityRating + 
            availabilityRating + 
            deadlinesRating + 
            communicationRating + 
            cooperationRating) / 6;
  }

  // Build rating row
  Widget _buildRatingRow(String label, double rating, Function(double) onRatingChanged) {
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
                    color: index < rating.floor() ? Colors.amber : Colors.grey.shade400,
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
        const SnackBar(
          content: Text('Please rate at least one category'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => isLoading = true);
    
    try {
      final feedbackData = {
        'skills_rating': skillsRating,
        'quality_rating': qualityRating,
        'availability_rating': availabilityRating,
        'deadlines_rating': deadlinesRating,
        'communication_rating': communicationRating,
        'cooperation_rating': cooperationRating,
        'feedback_text': feedbackText,
        'total_score': totalScore.toStringAsFixed(1),
      };

      final res = await AuthUser().callApi(
        method: "POST",
        api: "/contract/feedback",
        data: feedbackData,
        requireAuth: true
      );

      if (!mounted) return;

      if (res["status"] == 1) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Feedback submitted successfully!'),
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
            content: Text(res["message"] ?? 'Failed to submit feedback'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.backgroundColor,
      drawer: const Sidebar(),
      body: Column(
        children: [
          AppHeader(
            onMenuTap: () {
              _scaffoldKey.currentState!.openDrawer();
            },
            onNotificationTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificationScreen()),
              );
            },
            onLanguageTap: () {
              // Open language selection popup
            },
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  const Text(
                    "Leave Feedback",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  // Freelancer Info Card
                  Container(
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
                        const CircleAvatar(
                          radius: 30,
                          backgroundImage: AssetImage("assets/images/profileimg.png"),
                        ),
                        const SizedBox(width: 16),
                        
                        // Freelancer Details
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Darlene Robertson",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Contract Title",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 25),
                  
                  // Public Feedback Section
                  const Text(
                    "Public Feedback",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "This feedback will be shared publicly on their profile after they have left feedback to you",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  
                  const SizedBox(height: 25),
                  
                  // Give Feedback Section
                  const Text(
                    "Give feedback to Darlene",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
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
                        _buildRatingRow("Skills", skillsRating, (rating) {
                          setState(() => skillsRating = rating);
                        }),
                        
                        const Divider(height: 20),
                        
                        // Quality Rating
                        _buildRatingRow("Quality", qualityRating, (rating) {
                          setState(() => qualityRating = rating);
                        }),
                        
                        const Divider(height: 20),
                        
                        // Availability Rating
                        _buildRatingRow("Availability", availabilityRating, (rating) {
                          setState(() => availabilityRating = rating);
                        }),
                        
                        const Divider(height: 20),
                        
                        // Deadlines Rating
                        _buildRatingRow("Deadlines", deadlinesRating, (rating) {
                          setState(() => deadlinesRating = rating);
                        }),
                        
                        const Divider(height: 20),
                        
                        // Communication Rating
                        _buildRatingRow("Communication", communicationRating, (rating) {
                          setState(() => communicationRating = rating);
                        }),
                        
                        const Divider(height: 20),
                        
                        // Cooperation Rating
                        _buildRatingRow("Cooperation", cooperationRating, (rating) {
                          setState(() => cooperationRating = rating);
                        }),
                        
                        const SizedBox(height: 20),
                        
                        // Total Score
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Total Score:",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                              Text(
                                totalScore.toStringAsFixed(1),
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.amber,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 25),
                  
                  // Share Experience Section
                  const Text(
                    "Share your experience",
                    style: TextStyle(
                      fontSize: 20,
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
                        hintText: "Tell us about your experience working with Darlene...",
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
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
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
                          : const Text(
                              "Submit Feedback",
                              style: TextStyle(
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