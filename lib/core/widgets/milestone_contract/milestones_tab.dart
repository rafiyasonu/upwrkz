import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../localization/t.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/features/Resolution/dispute_details.dart';
import 'package:upwrkz/features/dashboard/presentation/pages/make_dispute.dart';
import 'package:upwrkz/features/dashboard/presentation/pages/milestone_details.dart';

import '../../../Utils/auth_user.dart';
import '../../../features/contract/data/models/overview_model.dart';
import '../../../features/dashboard/presentation/pages/end_contract_screen.dart';
import '../../../features/freelancer_list/presentation/pages/hire_freelancer.dart';
import '../../routes/smooth_route.dart';
import '../buttons/full_width_button.dart';

class MilestonesTab extends StatefulWidget {
  final String contractId;

  const MilestonesTab({super.key, required this.contractId});

  @override
  State<MilestonesTab> createState() => _MilestonesTabState();
}

class _MilestonesTabState extends State<MilestonesTab> {
  final AuthUser _auth = AuthUser();

  ContractDetails? contract;
  bool isLoading = true;
  bool isInitiating = false;
  String? memberType;

  bool isOwner = false;
  ReviewItem? reviewByMe;
  ReviewItem? reviewToMe;
  String? projectStatus;

  @override
  void initState() {
    super.initState();
    _loadMemberType();
    _fetchOverview();
  }

  Future<void> _loadMemberType() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        memberType = prefs.getString('member_type');
      });
    }
  }

  Future<void> _fetchOverview() async {
    final response = await _auth.callApi(
      method: "GET",
      api: "/workroom/overview",
      extraQuery: {"contract_id": widget.contractId},
    );

    if (response != null && response['status'] == 1) {
      final parsed = WorkroomOverviewResponse.fromJson(response);

      if (mounted) {
        setState(() {
          contract = parsed.data?.contractDetails;
          isOwner = parsed.data?.isOwner == 1;
          reviewByMe = parsed.data?.reviews?.reviewByMe;
          reviewToMe = parsed.data?.reviews?.reviewToMe;
          projectStatus = parsed.data?.contractDetails?.projectStatus;
          isLoading = false;
        });
      }
    } else {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> _closeProject() async {
    try {
      final response = await _auth.callApi(
        method: "POST",
        api: "/workroom/close_project",
        data: {"pid": contract?.projectId ?? ""},
      );

      if (!mounted) return;

      if (response != null && response['status'] == 1) {
        final res = response['response']?['data'];

        if (res != null && res['status'] == 1) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(res['message'] ?? "Project closed successfully"),
            ),
          );
          await _fetchOverview();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(res?['message'] ?? "Failed to close project"),
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response?['message'] ?? "Something went wrong"),
          ),
        );
      }
    } catch (e) {
      debugPrint("❌ Close Project Error: $e");
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Error closing project")));
      }
    }
  }

  Future<void> _confirmCloseProject() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Close Project"),
        content: const Text("Are you sure you want to close this project?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Yes, Close"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _closeProject();
    }
  }

  Future<void> _initiateMilestone(String milestoneId) async {
    setState(() {
      isInitiating = true;
    });

    try {
      final response = await _auth.callApi(
        method: "CUSTOM_POST",
        api: "/workroom/workstart",
        data: {"mid": milestoneId},
        requireAuth: true,
      );

      if (!mounted) return;

      setState(() {
        isInitiating = false;
      });

      if (response != null && response['status'] == 1) {
        _showSuccessDialog("Milestone initiated successfully!");
        await _fetchOverview();
      } else {
        _showErrorDialog(
          "Failed to initiate milestone: ${response?['message'] ?? 'Unknown error'}",
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isInitiating = false;
        });
      }
      _showErrorDialog("Error: ${e.toString()}");
    }
  }

  void _showInitiateConfirmation(
    BuildContext context,
    String milestoneId,
    String milestoneTitle,
  ) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.0),
        ),
        elevation: 8,
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon Container
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFDBEAFE)),
                ),
                child: const Icon(
                  Icons.play_circle_outline,
                  color: AppColors.primary,
                  size: 32,
                ),
              ),
              const SizedBox(height: 18),

              // Title
              Text(
                t('confirm_initiate', fallback: "Confirm Initiate"),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 10),

              // Subtitle/Message
              Text(
                "${t('are_you_sure_you_want_to_initiate_the_milestone', fallback: "Are you sure you want to initiate the milestone")}:\n\"$milestoneTitle\"?",
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textColor,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),

              // Actions
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: BorderSide(color: Colors.grey.shade300),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        t('cancel', fallback: "Cancel"),
                        style: const TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _initiateMilestone(milestoneId);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        t('yes_initiate', fallback: "Yes, Initiate"),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSuccessDialog(String message) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          t('success', fallback: "Success"),
          style: const TextStyle(color: Colors.green),
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t('ok', fallback: "OK")),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String message) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Error", style: TextStyle(color: Colors.red)),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  String _formatCurrency(dynamic value) {
    if (value == null) return "0.00";
    final amount = double.tryParse(value.toString()) ?? 0.0;
    return amount.toStringAsFixed(2);
  }

  Widget _buildBudgetCol({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
    required Color bgColor,
    bool showBorder = true,
  }) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          border: showBorder
              ? Border(right: BorderSide(color: Colors.grey[200]!, width: 1))
              : null,
        ),
        child: Column(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: bgColor,
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[600],
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C3E50),
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _reviewCard({
    required String title,
    required String rating,
    required String comment,
  }) {
    double starRating = double.tryParse(rating) ?? 0.0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              Row(
                children: [
                  const Icon(Icons.star, color: Colors.orange, size: 18),
                  const SizedBox(width: 4),
                  Text(
                    starRating.toStringAsFixed(1),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            comment,
            style: const TextStyle(color: Colors.black87, fontSize: 14),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Center(
        child: Padding(
          padding: const EdgeInsetsGeometry.fromSTEB(0, 20, 0, 0),
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (contract == null) {
      return const Center(child: Text("Failed to load contract"));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// PROFILE CARD
        (() {
          final String profileName;
          final String profileRole; // "Client" or "Freelancer"
          final String? profileLogo;
          final String avgRatingStr;

          if (memberType == 'F') {
            // I am a freelancer, show employer (owner)
            profileName = contract!.owner.organizationName.isNotEmpty
                ? contract!.owner.organizationName
                : contract!.owner.memberName;
            profileRole = "Client";
            profileLogo = contract!.owner.logo;
            avgRatingStr = contract!.owner.statistics?.avgRating ?? "0.0";
          } else {
            // I am an employer, show freelancer (contractor)
            profileName = contract!.contractor.memberName;
            profileRole = "Freelancer";
            profileLogo = contract!.contractor.logo;
            avgRatingStr = contract!.contractor.avgRating;
          }

          final double avgRating = double.tryParse(avgRatingStr) ?? 0.0;
          final String ratingDisplay = avgRating > 0
              ? avgRating.toStringAsFixed(1)
              : "0.0";

          final String statusText;
          final Color statusBg;
          final Color statusTextColor;
          final bool showChevron;

          if (contract!.isContractEnded == "1") {
            statusText = "Completed";
            statusBg = const Color(0xFFE0F7FA);
            statusTextColor = const Color(0xFF00838F);
            showChevron = false;
          } else if (contract!.isPause == "1") {
            statusText = "Paused";
            statusBg = const Color(0xFFFFF3E0);
            statusTextColor = const Color(0xFFEF6C00);
            showChevron = (memberType == 'C');
          } else {
            statusText = "In Progress";
            statusBg = const Color(0xFFE8F5E9);
            statusTextColor = const Color(0xFF2E7D32);
            showChevron = (memberType == 'C');
          }

          // Calculate completion percentage
          double progressPercent = 0.0;
          if (contract!.isContractEnded == "1") {
            progressPercent = 1.0;
          } else {
            if (contract!.milestones.isNotEmpty) {
              double totalAmount = 0.0;
              double approvedAmount = 0.0;
              for (var m in contract!.milestones) {
                double amt = double.tryParse(m.amount) ?? 0.0;
                totalAmount += amt;
                if (m.isApproved) {
                  approvedAmount += amt;
                }
              }
              if (totalAmount > 0) {
                progressPercent = approvedAmount / totalAmount;
              }
            }
          }
          final int progressDisplay = (progressPercent * 100).toInt();

          // Calculate days left
          String daysLeftText = "";
          if (contract!.isContractEnded == "1") {
            daysLeftText = "Ended";
          } else {
            DateTime? endDate;
            if (contract!.contractEndDate != null &&
                contract!.contractEndDate.toString().isNotEmpty) {
              endDate = DateTime.tryParse(contract!.contractEndDate.toString());
            }
            if (endDate == null && contract!.milestones.isNotEmpty) {
              for (var m in contract!.milestones) {
                DateTime? mDate = DateTime.tryParse(m.dueDate);
                if (mDate != null) {
                  if (endDate == null || mDate.isAfter(endDate)) {
                    endDate = mDate;
                  }
                }
              }
            }
            if (endDate != null) {
              final difference = endDate.difference(DateTime.now()).inDays;
              if (difference > 0) {
                daysLeftText = "$difference Days Left";
              } else if (difference == 0) {
                daysLeftText = "Ends Today";
              } else {
                daysLeftText = "${difference.abs()} Days Overdue";
              }
            } else {
              daysLeftText = "No Deadline";
            }
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: 15, top: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: Avatar, Details, Status Pill
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Avatar with online status dot
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: (profileLogo != null && profileLogo.isNotEmpty)
                              ? Colors.grey[200]
                              : const Color(0xFFE8F5E9),
                          backgroundImage: (profileLogo != null && profileLogo.isNotEmpty)
                              ? NetworkImage(profileLogo)
                              : null,
                          child: (profileLogo != null && profileLogo.isNotEmpty)
                              ? null
                              : Text(
                                  _getInitials(profileName),
                                  style: const TextStyle(
                                    color: Color(0xFF2E7D32),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: -1,
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: const Color(0xFF2E7D32),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 12),
                    // Details (Role, Name, Rating badge)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profileRole,
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  profileName,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF2C3E50),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8F5E9),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.star,
                                      color: Color(0xFF2E7D32),
                                      size: 12,
                                    ),
                                    const SizedBox(width: 2),
                                    Text(
                                      ratingDisplay,
                                      style: const TextStyle(
                                        color: Color(0xFF2E7D32),
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Status badge (clickable if client)
                    GestureDetector(
                      onTapDown: showChevron
                          ? (details) {
                              _showInvoiceMenu(context, details.globalPosition);
                            }
                          : null,
                      child: Container(
                        decoration: BoxDecoration(
                          color: statusBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              statusText,
                              style: TextStyle(
                                color: statusTextColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (showChevron) ...[
                              const SizedBox(width: 4),
                              Icon(
                                Icons.keyboard_arrow_down,
                                color: statusTextColor,
                                size: 16,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Bottom row: completion % + progress bar + days left
                Row(
                  children: [
                    // Completion percent column
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "$progressDisplay%",
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1B5E20),
                          ),
                        ),
                        const Text(
                          "Complete",
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 10),
                    // Linear progress indicator
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(5),
                        child: LinearProgressIndicator(
                          value: progressPercent,
                          backgroundColor: Colors.grey[200],
                          color: const Color(0xFF2E7D32),
                          minHeight: 7,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Remaining days indicator
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          color: Colors.grey[600],
                          size: 13,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          daysLeftText,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          );
        })(),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 6,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t('budget_summary', fallback: 'Budget Summary'),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E50),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  _buildBudgetCol(
                    label: t('budget', fallback: 'Budget'),
                    value: "\$${_formatCurrency(contract!.contractAmount)}",
                    icon: Icons.wallet_outlined,
                    color: const Color(0xFF2E7D32),
                    bgColor: const Color(0xFFE8F5E9),
                  ),
                  _buildBudgetCol(
                    label: t('total_spent', fallback: 'Total Spent'),
                    value: "\$${_formatCurrency(contract!.totalBill)}",
                    icon: Icons.account_balance_wallet_outlined,
                    color: const Color(0xFF7B1FA2),
                    bgColor: const Color(0xFFF3E5F5),
                  ),
                  _buildBudgetCol(
                    label: t('in_escrow', fallback: 'In Escrow'),
                    value: "\$${_formatCurrency(contract!.inEscrow)}",
                    icon: Icons.shield_outlined,
                    color: const Color(0xFF1565C0),
                    bgColor: const Color(0xFFE3F2FD),
                    showBorder: false,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(height: 1, thickness: 1),
              const SizedBox(height: 16),
              Row(
                children: [
                  _buildBudgetCol(
                    label: t('amount_paid', fallback: 'Amount Paid'),
                    value: "\$${_formatCurrency(contract!.milestonePaid)}",
                    icon: Icons.monetization_on_outlined,
                    color: Colors.teal,
                    bgColor: const Color(0xFFE0F2F1),
                  ),
                  _buildBudgetCol(
                    label: t('remaining', fallback: 'Remaining'),
                    value: "\$${_formatCurrency(contract!.balanceRemain)}",
                    icon: Icons.wallet_giftcard_outlined,
                    color: const Color(0xFFE65100),
                    bgColor: const Color(0xFFFFF3E0),
                  ),
                  _buildBudgetCol(
                    label: t('not_started', fallback: 'Not Started'),
                    value: "\$${_formatCurrency(contract!.notStarted)}",
                    icon: Icons.hourglass_empty_outlined,
                    color: Colors.grey,
                    bgColor: const Color(0xFFEEEEEE),
                    showBorder: false,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),
        if (contract!.isContractEnded == "1")
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 6,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsetsGeometry.fromSTEB(12, 12, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Contract ended on ${contract!.contractEndDate}",
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.green,
                    ),
                  ),
                  if (memberType == 'C' && isOwner && reviewToMe == null)
                    Text(
                      "Freelancer not send feedback yet",
                      style: const TextStyle(
                        color: Colors.orange,
                        fontSize: 14,
                      ),
                    ),
                ],
              ),
            ),
          ),
        if (reviewByMe != null && reviewToMe != null) ...[
          const SizedBox(height: 0),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Text(
              t('reviews', fallback: 'Reviews'),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 8),
          _reviewCard(
            title: t('your_review', fallback: 'Your Review'),
            rating: reviewByMe!.rating,
            comment: reviewByMe!.review,
          ),
          const SizedBox(height: 12),
          _reviewCard(
            title: memberType == 'F'
                ? t('employer_review', fallback: "Employer's Review")
                : t('freelancer_review', fallback: "Freelancer's Review"),
            rating: reviewToMe!.rating,
            comment: reviewToMe!.review,
          ),
          const SizedBox(height: 10),
        ],

        /// END CONTRACT SECTION
        if (contract!.isContractEnded == "1" &&
            memberType == 'F' &&
            reviewByMe == null)
          Container(
            child: FullWidthButton(
              title: t('send_feedback', fallback: 'Send Feedback'),
              onTap: () async {
                final result = await Navigator.push(
                  context,
                  smoothRoute(EndContractScreen(contractId: widget.contractId)),
                );

                if (result == true && mounted) {
                  _fetchOverview();
                }
              },
            ),
          )
        else if (contract!.isContractEnded == "0" && memberType == 'C')
          Container(
            child: FullWidthButton(
              title: t('end_contract', fallback: 'End Contract'),
              onTap: () async {
                final result = await Navigator.push(
                  context,
                  smoothRoute(EndContractScreen(contractId: widget.contractId)),
                );

                if (result == true && mounted) {
                  _fetchOverview();
                }
              },
            ),
          ),

        buildMilestonesSection(context),
      ],
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return "";
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('d MMM yyyy').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  String _getInitials(String name) {
    if (name.isEmpty) return "?";
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }
    if (parts[0].length >= 2) {
      return parts[0].substring(0, 2).toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }

  Widget buildMilestonesSection(BuildContext context) {
    if (contract == null || contract!.milestones.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        margin: const EdgeInsets.only(top: 15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFEEEEEE), width: 1),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFFF5F7F8),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.assignment_outlined,
                color: Colors.grey,
                size: 40,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              "No Milestones Available",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C3E50),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "There are no milestones set up for this contract yet. Active milestones will appear here.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.grey, height: 1.4),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 10),
        const Text(
          "Milestones",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2C3E50),
          ),
        ),
        const SizedBox(height: 10),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: contract!.milestones.length,
          itemBuilder: (context, index) {
            final isLast = index == contract!.milestones.length - 1;

            return Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
              child: _milestoneCard(
                context,
                contract!.milestones[index],
                index,
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _milestoneCard(
    BuildContext context,
    ContractMilestone milestone,
    int index,
  ) {
    bool isDisputed = contract!.disputedMilestone.any(
      (disputed) => disputed.contractMilestoneId == milestone.id,
    );

    String displayTitle = milestone.title;
    if (!RegExp(r'^\d+\.').hasMatch(displayTitle)) {
      displayTitle = "${index + 1}. $displayTitle";
    }

    final bool isApproved = milestone.isApproved;
    final bool isEscrow = milestone.isEscrow;

    final Color cardBgColor;
    final Color cardBorderColor;
    final Widget statusCircleWidget;
    final String statusText;
    final String labelText;
    final Color statusColor;
    final Color badgeBgColor;

    if (isApproved) {
      cardBgColor = const Color(0xFFF4FBF2);
      cardBorderColor = const Color(0xFFE2F4DF);
      statusColor = const Color(0xFF2E7D32);
      badgeBgColor = const Color(0xFFE2F4DF);
      statusText = "Completed";
      labelText = "Paid";
      statusCircleWidget = Container(
        width: 24,
        height: 24,
        decoration: const BoxDecoration(
          color: Color(0xFFC8E6C9),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.check, color: Color(0xFF2E7D32), size: 17),
      );
    } else if (isEscrow) {
      cardBgColor = const Color(0xFFFFFBF4);
      cardBorderColor = const Color(0xFFFDECD2);
      statusColor = const Color(0xFFEF6C00);
      badgeBgColor = const Color(0xFFFFF3E0);
      statusText = "In Progress";
      labelText = "In Escrow";
      statusCircleWidget = SizedBox(
        width: 26,
        height: 26,
        child: Stack(
          alignment: Alignment.center,
          children: [
            const SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(
                value: 0.6,
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.orange),
                backgroundColor: Color(0xFFFFE0B2), // light orange background
              ),
            ),
            Container(
              width: 21,
              height: 21,
              decoration: const BoxDecoration(
                color: Color.fromARGB(255, 253, 239, 217),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  t('60%', fallback: '60%'),
                  style: const TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    } else {
      cardBgColor = Colors.white;
      cardBorderColor = const Color(0xFFEEEEEE);
      statusColor = const Color(0xFF607D8B);
      badgeBgColor = const Color(0xFFECEFF1);
      statusText = "Pending";
      labelText = "In Escrow";
      statusCircleWidget = SizedBox(
        width: 24,
        height: 24,
        child: CustomPaint(
          painter: DashedCirclePainter(
            color: Colors.grey.shade400,
            strokeWidth: 1.5,
            dashes: 12,
            gapSize: 3,
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: () async {
        debugPrint("👉 Milestone tapped: ${milestone.id}");
        await Navigator.push(
          context,
          smoothRoute(
            MilestoneDetailsScreen(
              contract_milestone_id: int.parse(milestone.id),
            ),
          ),
        );
        if (mounted) {
          _fetchOverview();
        }
      },
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: cardBgColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: cardBorderColor, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                statusCircleWidget,
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              displayTitle,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF2C3E50),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: badgeBgColor,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              statusText,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: statusColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 1),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Text(
                                "Budget: \$${_formatCurrency(milestone.amount)}",
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey[600],
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                "•",
                                style: TextStyle(
                                  fontSize: 15,
                                  color: Colors.grey[400],
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                "Due: ${_formatDate(milestone.dueDate)}",
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey[600],
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            labelText,
                            style: TextStyle(
                              fontSize: 10,
                              color: statusColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 14,
                  color: Colors.grey[400],
                ),
              ],
            ),
            if (milestone.isEscrow &&
                !milestone.isApproved &&
                memberType == 'C' &&
                !isDisputed) ...[
              const SizedBox(height: 8),
              TextButton(
                onPressed: () async {
                  debugPrint(
                    "🚨 Make Dispute clicked for milestone ${milestone.id}",
                  );
                  final result = await Navigator.push(
                    context,
                    smoothRoute(
                      MakeDispute(
                        milestoneId: milestone.id,
                        contractId: widget.contractId,
                      ),
                    ),
                  );

                  if (result == true && mounted) {
                    _fetchOverview();
                  }
                },
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  "Make Dispute",
                  style: TextStyle(
                    color: Color(0xFFDC2626),
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    decoration: TextDecoration.underline,
                    decorationColor: Color(0xFFDC2626),
                  ),
                ),
              ),
            ],
            if (isDisputed) ...[
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  for (var disputed in contract!.disputedMilestone) {
                    if (disputed.contractMilestoneId == milestone.id) {
                      debugPrint(
                        "👁️ View Dispute clicked for milestone ${milestone.id}, Dispute ID: ${disputed.projectContractDisputeId}",
                      );
                      Navigator.push(
                        context,
                        smoothRoute(
                          DisputeDetailsScreen(
                            disputeId: disputed.contractMilestoneId,
                            contractId: widget.contractId,
                            isApproved: milestone.isApproved,
                          ),
                        ),
                      );
                      return;
                    }
                  }

                  debugPrint(
                    "⚠️ No dispute found for milestone ${milestone.id}",
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        "No dispute details found for this milestone",
                      ),
                      backgroundColor: Colors.red,
                    ),
                  );
                },
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  "View Dispute",
                  style: TextStyle(
                    color: Color(0xFF2563EB),
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    decoration: TextDecoration.underline,
                    decorationColor: Color(0xFF2563EB),
                  ),
                ),
              ),
            ],
            if (!milestone.isEscrow) ...[
              const SizedBox(height: 8),
              if (memberType == 'C') ...[
                isInitiating
                    ? const SizedBox(
                        height: 28,
                        child: Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      )
                    : TextButton(
                        onPressed: () {
                          debugPrint(
                            "▶️ Initiate pressed for milestone ${milestone.id}",
                          );
                          _showInitiateConfirmation(
                            context,
                            milestone.id,
                            milestone.title,
                          );
                        },
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          "Initiate",
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                            decorationColor: AppColors.primary,
                          ),
                        ),
                      ),
              ] else ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    "Not Started",
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  void _showInvoiceMenu(BuildContext context, Offset position) async {
    List<PopupMenuEntry<String>> menuItems = [];

    if (isOwner && projectStatus != "4" && projectStatus != "6") {
      menuItems.add(
        const PopupMenuItem<String>(
          value: "close",
          child: Row(
            children: [
              Icon(Icons.close, size: 20, color: Colors.black54),
              SizedBox(width: 6),
              Text(
                "Close Project",
                style: TextStyle(
                  color: Colors.black54,
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      );
    }

    menuItems.add(
      const PopupMenuItem<String>(
        value: "new",
        child: Row(
          children: [
            Icon(Icons.add, size: 20, color: Colors.black54),
            SizedBox(width: 6),
            Text(
              "New Contract",
              style: TextStyle(
                color: Colors.black54,
                fontWeight: FontWeight.w500,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );

    final selected = await showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx,
        position.dy,
        position.dx,
        position.dy,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      color: Colors.white,
      items: menuItems,
    );

    if (selected == null) return;

    switch (selected) {
      case "close":
        _confirmCloseProject();
        break;

      case "new":
        debugPrint("New Contract");

        // ✅ FIXED: Use actual values from contract
        final projectIdValue = contract?.projectId ?? '';
        final projectTitleValue = contract?.projectTitle ?? '';
        final memberIdValue = contract?.contractor.memberId ?? '';

        // ✅ FIXED: Use the actual values from contract instead of undefined variables
        final memberNameValue = contract?.contractor.memberName ?? '';
        final memberHeadingValue = contract?.contractor.memberHeading ?? '';
        final logoValue = contract?.contractor.logo ?? '';

        if (mounted) {
          Navigator.push(
            context,
            smoothRoute(
              HireFreelancer(
                projectId: projectIdValue,
                projectTitle: projectTitleValue,
                bidId: memberIdValue,
                memberId: memberIdValue,
                memberName: memberNameValue, // ✅ FIXED
                memberHeading: memberHeadingValue, // ✅ FIXED
                logo: logoValue, // ✅ FIXED
              ),
            ),
          );
        }
        break;
    }
  }
}

class DashedCirclePainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final int dashes;
  final double gapSize;

  DashedCirclePainter({
    this.color = Colors.grey,
    this.strokeWidth = 1.5,
    this.dashes = 16,
    this.gapSize = 3,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double radius = size.width / 2;
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final double circumference = 2 * 3.141592653589793 * radius;
    final double dashLength = (circumference / dashes) - gapSize;
    final double dashAngle = (dashLength / radius);
    final double gapAngle = (gapSize / radius);

    double currentAngle = 0.0;
    for (int i = 0; i < dashes; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: Offset(radius, radius), radius: radius),
        currentAngle,
        dashAngle,
        false,
        paint,
      );
      currentAngle += dashAngle + gapAngle;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
