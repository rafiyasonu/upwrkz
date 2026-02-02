import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upwrkz/features/dashboard/presentation/pages/end_contract_screen.dart';
import 'package:upwrkz/features/dashboard/presentation/pages/make_dispute.dart';
import 'package:upwrkz/features/freelancer_list/presentation/pages/hire_freelancer.dart';
import '../../../Utils/auth_user.dart';
import '../../../features/contract/data/models/overview_model.dart';
import '../buttons/full_width_button.dart';

class OverviewTab extends StatefulWidget {
  final String contractId;
  final bool isHourly;

  const OverviewTab({
    super.key,
    required this.contractId,
    required this.isHourly,
  });

  @override
  State<OverviewTab> createState() => _OverviewTabState();
}

class _OverviewTabState extends State<OverviewTab> {
  final AuthUser _auth = AuthUser();
  ContractDetails? contract;
  bool isLoading = true;
  bool isProcessing = false;
  String memberType = '';

  @override
  void initState() {
    super.initState();
    _loadMemberType();
    _fetchOverview();
  }

  Future<void> _loadMemberType() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      memberType = prefs.getString('member_type') ?? '';
    });
  }

  Future<void> _fetchOverview() async {
    print("contractid: ${widget.contractId}");

    final response = await _auth.callApi(
      method: "GET",
      api: "/workroom/overview",
      extraQuery: {"contract_id": widget.contractId},
    );

    if (response != null && response['status'] == 1) {
      final parsed = WorkroomOverviewResponse.fromJson(response);

      setState(() {
        contract = parsed.data?.contractDetails;
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  Future<void> _pauseContract() async {
    if (isProcessing) return;

    setState(() {
      isProcessing = true;
    });
    print('pause :${widget.contractId}');
    try {
      final response = await _auth.callApi(
        method: "CUSTOM_POST",
        api: "/workroom/pauseaction_hourly",
        data: {"cid": widget.contractId.toString(), "action_type": "start"},
        requireAuth: true,
      );
      print('pause :${response}');

      if (response != null && response['status'] == 1) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Contract paused successfully"),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );

          await _fetchOverview();
        }
      } else {
        final errorMessage =
            response?['response']?['message'] ??
            response?['message'] ??
            "Failed to pause contract";
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error: $e"),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isProcessing = false;
        });
      }
    }
  }

  Future<void> _startContract() async {
    if (isProcessing) return;

    setState(() {
      isProcessing = true;
    });

    try {
      final response = await _auth.callApi(
        method: "POST",
        api: "/workroom/pauseaction_hourly",
        data: {"cid": widget.contractId.toString(), "action_type": "pause"},
        requireAuth: true,
      );

      if (response != null && response['status'] == 1) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Contract started successfully"),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );

          await _fetchOverview();
        }
      } else {
        final errorMessage =
            response?['response']?['message'] ??
            response?['message'] ??
            "Failed to start contract";
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error: $e"),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isProcessing = false;
        });
      }
    }
  }

  void _showPauseConfirmationDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Pause Contract"),
          content: const Text("Are you sure you want to pause this contract?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _pauseContract();
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              child: const Text("Pause", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _showStartConfirmationDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Start Contract"),
          content: const Text("Are you sure you want to start this contract?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _startContract();
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: const Text("Start", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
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

  bool get isContractPaused {
    if (contract == null) return false;

    if (contract!.isPause != null) {
      return contract!.isPause == "1";
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (contract == null) {
      return const Center(child: Text("Contract details not available"));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// PROFILE CARD
        Container(
          margin: const EdgeInsets.only(bottom: 12),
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
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(15, 15, 0, 0),
                child: CircleAvatar(
                  radius: 22.5,
                  backgroundImage: AssetImage("assets/images/profileimg.png"),
                ),
              ),
              const SizedBox(width: 12),

              /// MAIN CONTENT
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(0, 15, 10, 0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            contract!.contractor.memberName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          GestureDetector(
                            onTapDown: (details) {
                              _showInvoiceMenu(context, details.globalPosition);
                            },
                            child: const Icon(Icons.more_vert),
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

        /// STATS CARD
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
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
              _activityRow("Total Bill", "\$${contract!.totalBill}"),
              _activityRow("In Escrow", "\$${contract!.inEscrow ?? 0}"),
              _activityRow("Amount Paid", "\$${contract!.milestonePaid ?? 0}"),
              _activityRow("Remaining", "\$${contract!.balanceRemain ?? 0}"),
              _activityRow("Total Hour", contract!.totalHour),
              _activityRow("Accepted", contract!.totalApproved),
              _activityRow("Pending", contract!.totalPending),
              _activityRow("Yet to Bill", "\$${contract!.yetToBill ?? 0}"),
            ],
          ),
        ),

        const SizedBox(height: 12),

        /// END CONTRACT
        Container(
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
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 15, 10, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "End Contract",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                FullWidthButton(
                  title: "End Contract",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EndContractScreen(contractId: widget.contractId,),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showInvoiceMenu(BuildContext context, Offset position) async {
    // Create menu items list
    final List<PopupMenuItem<String>> menuItems = [];

    // Only show menu items if memberType is 'C'
    if (memberType == 'C') {
      // Always show New Contract and Add Fund options for memberType 'C'
      menuItems.addAll([
        const PopupMenuItem<String>(
          value: "new_contract",
          child: Row(
            children: [
              Icon(Icons.add_business, size: 20, color: Colors.black54),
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

        const PopupMenuItem<String>(
          value: "add_fund",
          child: Row(
            children: [
              Icon(Icons.add, size: 20, color: Colors.black54),
              SizedBox(width: 6),
              Text(
                "Add Fund",
                style: TextStyle(
                  color: Colors.black54,
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ]);

      // Add Pause/Start Contract option based on status
      if (isContractPaused) {
        // Contract is paused, show Start option
        menuItems.add(
          PopupMenuItem<String>(
            value: "start_contract",
            child: Row(
              children: [
                Icon(
                  Icons.play_arrow,
                  size: 20,
                  color: isProcessing ? Colors.grey : Colors.green,
                ),
                const SizedBox(width: 6),
                Text(
                  isProcessing ? "Processing..." : "Start Contract",
                  style: TextStyle(
                    color: isProcessing ? Colors.grey : Colors.green,
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        );
      } else {
        // Contract is active, show Pause option
        menuItems.add(
          PopupMenuItem<String>(
            value: "pause_contract",
            child: Row(
              children: [
                Icon(
                  Icons.pause,
                  size: 20,
                  color: isProcessing ? Colors.grey : Colors.orange,
                ),
                const SizedBox(width: 6),
                Text(
                  isProcessing ? "Processing..." : "Pause Contract",
                  style: TextStyle(
                    color: isProcessing ? Colors.grey : Colors.orange,
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        );
      }

      // if (!widget.isHourly) {
      //   menuItems.add(
      //     const PopupMenuItem<String>(
      //       value: "make_dispute",
      //       child: Row(
      //         children: [
      //           Icon(Icons.warning, size: 20, color: Colors.orange),
      //           SizedBox(width: 6),
      //           Text(
      //             "Make Dispute",
      //             style: TextStyle(
      //               color: Colors.orange,
      //               fontWeight: FontWeight.w500,
      //               fontSize: 16,
      //             ),
      //           ),
      //         ],
      //       ),
      //     ),
      //   );
      // }
    }

    // Don't show menu if no items (memberType is not 'C')
    if (menuItems.isEmpty) return;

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
      case "add_fund":
        _navigateToAddFund();
        break;

      case "new_contract":
        _navigateToNewContract();
        break;

      case "pause_contract":
        if (!isProcessing) {
          _showPauseConfirmationDialog();
        }
        break;

      case "start_contract":
        if (!isProcessing) {
          _showStartConfirmationDialog();
        }
        break;

      // case "make_dispute":
      //   _navigateToMakeDispute();
      //   break;
    }
  }

  // Navigation methods
  void _navigateToAddFund() {
    debugPrint("Navigate to Add Fund screen");

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Add Fund functionality - Implement this"),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _navigateToNewContract() {
    debugPrint("Navigate to New Contract screen");

     Navigator.push(
      context,
      MaterialPageRoute(builder: (_) =>  HireFreelancer(
        projectId: contract!.projectId, // Use projectId from contract
        projectTitle: contract!.projectTitle, // Use projectTitle from contract
        bidId: '', // Empty since this is a new contract
        memberId: contract!.contractor.memberId, // Use contractor memberId
      ),
      ),
      );
   }
}
