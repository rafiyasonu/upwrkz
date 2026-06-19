import 'package:flutter/material.dart';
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

  Widget _activityRow(String title, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontSize: 15)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    ),
  );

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
        borderRadius: BorderRadius.circular(16),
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
        (() {
          final String profileName;
          final String profileHeading;
          final String? profileLogo;

          if (memberType == 'F') {
            // I am a freelancer, show employer (owner)
            profileName = contract!.owner.organizationName;
            profileHeading = contract!.owner.memberName;
            profileLogo = contract!.owner.logo;
          } else {
            // I am an employer, show freelancer (contractor)
            profileName = contract!.contractor.memberName;
            profileHeading = contract!.contractor.memberHeading;
            profileLogo = contract!.contractor.logo;
          }

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// PROFILE IMAGE
                Padding(
                  padding: const EdgeInsets.fromLTRB(15, 15, 0, 0),
                  child: CircleAvatar(
                    radius: 22.5,
                    backgroundColor: Colors.grey[200],
                    backgroundImage:
                        (profileLogo != null && profileLogo.isNotEmpty)
                        ? NetworkImage(profileLogo)
                        : const AssetImage("assets/images/profileimg.png")
                              as ImageProvider,
                  ),
                ),

                const SizedBox(width: 12),

                /// MAIN CONTENT
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// NAME + FLAG + STATUS BADGE
                      Padding(
                        padding: const EdgeInsets.fromLTRB(0, 15, 10, 0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              profileName,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            /// MENU BUTTON
                            if (memberType == 'C')
                              GestureDetector(
                                onTapDown: (TapDownDetails details) {
                                  _showInvoiceMenu(
                                    context,
                                    details.globalPosition,
                                  );
                                },
                                child: const Icon(
                                  Icons.more_vert,
                                  color: Colors.black54,
                                ),
                              ),
                          ],
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.fromLTRB(0, 0, 10, 0),
                        child: Text(
                          profileHeading,
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: 14,
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),
                    ],
                  ),
                ),
              ],
            ),
          );
        })(),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _activityRow("Budget", "\$${contract!.contractAmount}"),
              _activityRow("In Escrow", "\$${contract!.inEscrow ?? 0}"),
              _activityRow(
                "Milestones Paid",
                "\$${contract!.milestonePaid ?? 0}",
              ),
              _activityRow("Not Started", "\$${contract!.notStarted ?? 0}"),
              _activityRow("Remaining", "\$${contract!.balanceRemain}"),
              _activityRow("Total Spent", "\$${contract!.totalBill}"),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (contract!.isContractEnded == "1")
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 6,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsetsGeometry.fromSTEB(15, 15, 15, 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Contract ended on ${contract!.contractEndDate}",
                    style: const TextStyle(
                      fontSize: 16,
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
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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

  Widget buildMilestonesSection(BuildContext context) {
    if (contract == null || contract!.milestones.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          "No milestones available",
          style: TextStyle(color: Colors.black54),
        ),
      );
    }

    return Container(
      padding: const EdgeInsetsGeometry.fromSTEB(12, 12, 12, 18),
      margin: const EdgeInsets.only(top: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Milestones",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const Divider(),
          const SizedBox(height: 8),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: contract!.milestones.length,
            itemBuilder: (context, index) {
              final isLast = index == contract!.milestones.length - 1;

              return Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
                child: _milestoneCard(context, contract!.milestones[index]),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _milestoneCard(BuildContext context, ContractMilestone milestone) {
    bool isDisputed = contract!.disputedMilestone.any(
      (disputed) => disputed.contractMilestoneId == milestone.id,
    );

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
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: milestone.isEscrow
              ? const Color(0xFFEFFCE9)
              : const Color(0xFFFFF3E0),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    milestone.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Row(
                    children: [
                      const Text("Budget: ", style: TextStyle(fontSize: 13)),
                      Text(
                        "\$${milestone.amount}",
                        style: const TextStyle(fontSize: 13),
                      ),
                      const SizedBox(width: 12),
                      const Text("Due: ", style: TextStyle(fontSize: 13)),
                      Text(
                        milestone.dueDate,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ],
                  ),

                  if (milestone.isEscrow &&
                      !milestone.isApproved &&
                      memberType == 'C' &&
                      !isDisputed) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 32,
                      child: OutlinedButton(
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
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.red),
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                        ),
                        child: const Text(
                          "Make Dispute",
                          style: TextStyle(
                            color: Colors.red,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],

                  if (isDisputed) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 32,
                      child: ElevatedButton(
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
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                        ),
                        child: const Text(
                          "View Dispute",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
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
                          : SizedBox(
                              height: 28,
                              child: ElevatedButton(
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
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  backgroundColor: AppColors.primary,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                                child: const Text(
                                  "Initiate",
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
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
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),

            const SizedBox(width: 8),

            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: AppColors.primary,
            ),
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
