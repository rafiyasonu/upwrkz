import 'package:flutter/material.dart';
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

  ContractDetails? contract; // ✅ CORRECT TYPE
  bool isLoading = true;
  bool isInitiating = false; // Track initiating state
  String? memberType;

  bool isOwner = false;
  String? projectStatus;

  @override
  void initState() {
    super.initState();
    _loadMemberType();
    _fetchOverview();
  }

  Future<void> _loadMemberType() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      memberType = prefs.getString('member_type');
    });
  }

  Future<void> _fetchOverview() async {
    final response = await _auth.callApi(
      method: "GET",
      api: "/workroom/overview",
      extraQuery: {
        "contract_id": widget.contractId,
      },
    );

    if (response != null && response['status'] == 1) {
      final parsed = WorkroomOverviewResponse.fromJson(response);

      setState(() {
        contract = parsed.data?.contractDetails;

        // ✅ ADD THESE
        isOwner = response['response']['data']['is_owner'] == 1;
        projectStatus = parsed.data?.contractDetails?.projectStatus;

        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }
  Future<void> _closeProject() async {
    try {
      final response = await _auth.callApi(
        method: "POST",
        api: "/workroom/close_project",
        data: {
          "pid": contract?.projectId ?? "",
        },
      );

      if (response != null && response['status'] == 1) {
        final res = response['response']?['data'];

        if (res != null && res['status'] == 1) {
          // ✅ SUCCESS
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(res['message'] ?? "Project closed successfully")),
          );

          // 🔄 Refresh overview (important)
          await _fetchOverview();
        } else {
          // ❌ API failed inside response
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(res?['message'] ?? "Failed to close project")),
          );
        }
      } else {
        // ❌ Main API failed
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response?['message'] ?? "Something went wrong")),
        );
      }
    } catch (e) {
      debugPrint("❌ Close Project Error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error closing project")),
      );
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

  // API to initiate milestone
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

      setState(() {
        isInitiating = false;
      });

      if (response != null && response['status'] == 1) {
        // Show success message
        _showSuccessDialog("Milestone initiated successfully!");

        // Refresh the data
        await _fetchOverview();
      } else {
        _showErrorDialog(
          "Failed to initiate milestone: ${response?['message'] ?? 'Unknown error'}",
        );
      }
    } catch (e) {
      setState(() {
        isInitiating = false;
      });
      _showErrorDialog("Error: ${e.toString()}");
    }
  }

  // Show confirmation modal
  void _showInitiateConfirmation(
      BuildContext context,
      String milestoneId,
      String milestoneTitle,
      ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirm Initiate"),
        content: Text(
          "Are you sure you want to initiate the milestone:\n\"$milestoneTitle\"?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Colors.black)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              _initiateMilestone(milestoneId);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text(
              "Yes, Initiate",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  // Show success dialog
  void _showSuccessDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Success", style: TextStyle(color: Colors.green)),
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

  // Show error dialog
  void _showErrorDialog(String message) {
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

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (contract == null) {
      return const Center(child: Text("Failed to load contract"));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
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
                  backgroundImage: (contract?.contractor.logo != null &&
                      contract!.contractor.logo!.isNotEmpty)
                      ? NetworkImage(contract!.contractor.logo!)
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
                          Row(
                            children: [
                              Text(
                                contract!.contractor.memberName,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),

                          /// MENU BUTTON
                          if (memberType != 'F')
                            GestureDetector(
                              onTapDown: (TapDownDetails details) {
                                _showInvoiceMenu(context, details.globalPosition);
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
                        contract!.contractor.memberHeading,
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
        ),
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
        const SizedBox(height: 12),

        /// CONTRACT ACTIONS SECTION (Modified with conditional logic)

        if (contract!.isContractEnded == "1" && memberType != 'C')
          Container(
            child: FullWidthButton(
              title: "Send Feedback",
                onTap: () async {
                  final result = await Navigator.push(
                    context,
                    smoothRoute(
                      EndContractScreen(contractId: widget.contractId),
                    ),
                  );

                  if (result == true) {
                    _fetchOverview();
                  }
                }
            ),
          )
        else if (contract!.isContractEnded == "0")
          Container(
            child: FullWidthButton(
              title: "End Contract",
                onTap: () async {
                  final result = await Navigator.push(
                    context,
                    smoothRoute(
                      EndContractScreen(contractId: widget.contractId),
                    ),
                  );

                  if (result == true) {
                    _fetchOverview();
                  }
                }
            ),
          ),
        const SizedBox(height: 12),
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
      margin: const EdgeInsets.only(bottom: 15),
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
          SizedBox(height: 8),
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
    // Check if this milestone is disputed
    bool isDisputed = contract!.disputedMilestone.any(
          (disputed) => disputed.contractMilestoneId == milestone.id,
    );

    return GestureDetector(
      onTap: () {
        debugPrint("👉 Milestone tapped: ${milestone.id}");
        Navigator.push(
          context,
          smoothRoute(MilestoneDetailsScreen(
            contract_milestone_id: int.parse(milestone.id),
          )),
        );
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

                  // Make Dispute Button - Condition 1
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

                          if (result == true) {
                            _fetchOverview(); // 🔥 refresh after returning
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

                  // View Dispute Button - Condition 2
                  if (isDisputed) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 32,
                      child: ElevatedButton(
                        onPressed: () {
                          // Check if milestone is disputed and get dispute ID
                          for (var disputed in contract!.disputedMilestone) {
                            if (disputed.contractMilestoneId == milestone.id) {
                              debugPrint(
                                "👁️ View Dispute clicked for milestone ${milestone.id}, Dispute ID: ${disputed.projectContractDisputeId}",
                              );
                              Navigator.push(
                                context,
                                smoothRoute(DisputeDetailsScreen(
                                  disputeId: disputed.contractMilestoneId,
                                  contractId: widget.contractId,
                                  isApproved: milestone.isApproved,
                                )),
                              );
                              return;
                            }
                          }

                          // If no dispute found, show error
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

                  // Initiate Button for non-escrow milestones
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

            /// RIGHT ARROW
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

    if (isOwner &&
        projectStatus != "4" &&
        projectStatus != "6") {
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

        // Provide fallback values for nullable parameters
        final projectIdValue = contract?.projectId ?? '';
        final projectTitleValue = contract?.projectTitle ?? '';
        final memberIdValue = contract?.contractor.memberId ?? '';

        Navigator.push(
          context,
          smoothRoute(
            HireFreelancer(
              projectId: projectIdValue,
              projectTitle: projectTitleValue,
              bidId: memberIdValue,
              memberId: memberIdValue,
            ),
          ),
        );
        break;
    }
  }
}