import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import '../../localization/t.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upwrkz/features/dashboard/presentation/pages/end_contract_screen.dart';
import 'package:upwrkz/features/freelancer_list/presentation/pages/hire_freelancer.dart';
import '../../../Utils/auth_user.dart';
import '../../../features/contract/data/models/overview_model.dart';
import '../../routes/smooth_route.dart';
import '../buttons/full_width_button.dart';

class OverviewTab extends StatefulWidget {
  final String contractId;
  final bool isHourly;
  final String? projectId;
  final String? projectTitle;
  final String? memberId;

  const OverviewTab({
    super.key,
    required this.contractId,
    required this.isHourly,
    this.projectId,
    this.projectTitle,
    this.memberId,
  });

  @override
  State<OverviewTab> createState() => _OverviewTabState();
}

class _OverviewTabState extends State<OverviewTab> {
  final AuthUser _auth = AuthUser();
  ContractDetails? contract;
  bool isOwner = false;
  ReviewItem? reviewByMe;
  ReviewItem? reviewToMe;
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
        isOwner = parsed.data?.isOwner == 1;
        reviewByMe = parsed.data?.reviews?.reviewByMe;
        reviewToMe = parsed.data?.reviews?.reviewToMe;
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  String _formatMinutes(String? minutesStr) {
    if (minutesStr == null || minutesStr.isEmpty) return "0hr 0min";
    final totalMinutes = int.tryParse(minutesStr) ?? 0;
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    return "${hours}hr ${minutes}min";
  }

  String _formatCurrency(dynamic value) {
    if (value == null) return "0.00";
    final amount = double.tryParse(value.toString()) ?? 0.0;
    return amount.toStringAsFixed(2);
  }

  Future<void> _pauseContract() async {
    if (isProcessing) return;

    setState(() {
      isProcessing = true;
    });

    print("🚀 PAUSE CONTRACT CALLED");
    print("📤 Sending data: cid=${widget.contractId}, action_type=pause");

    try {
      final response = await _auth.callApi(
        method: "POST",
        api: "/workroom/pauseaction_hourly",
        data: {
          "cid": widget.contractId.toString(),
          "action_type": "pause",
          "pushtarget": "1", // ✅ Enable Push Notification
        },
        requireAuth: true,
      );

      print("🔥 Pause API FULL RESPONSE: $response");

      if (response != null && response['status'] == 1) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(t('contract_paused_successfully', fallback: 'Contract paused successfully')),
              backgroundColor: Colors.green,
            ),
          );

          await _fetchOverview();
        }
      } else {
        final errorMessage =
            response?['response']?['message'] ??
                response?['message'] ??
                "Failed to pause contract";

        print("❌ Pause failed: $errorMessage");

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      print("💥 Pause Exception: $e");

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error: $e"),
            backgroundColor: Colors.red,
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

    print("🚀 START CONTRACT CALLED");
    print("📤 Sending data: cid=${widget.contractId}, action_type=start");

    try {
      final response = await _auth.callApi(
        method: "POST",
        api: "/workroom/pauseaction_hourly",
        data: {
          "cid": widget.contractId.toString(),
          "action_type": "start",
          "pushtarget": "1",
        },
        requireAuth: true,
      );

      print("🔥 Start API FULL RESPONSE: $response");

      if (response != null && response['status'] == 1) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(t('contract_started_successfully', fallback: 'Contract started successfully')),
              backgroundColor: Colors.green,
            ),
          );

          await _fetchOverview();
        }
      } else {
        final errorMessage =
            response?['response']?['message'] ??
                response?['message'] ??
                "Failed to start contract";

        print("❌ Start failed: $errorMessage");

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      print("💥 Start Exception: $e");

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error: $e"),
            backgroundColor: Colors.red,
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
          title: Text(t('pause_contract', fallback: 'Pause Contract')),
          content: Text(t('confirm_pause', fallback: 'Are you sure you want to pause this contract?')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(t('cancel', fallback: 'Cancel')),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _pauseContract();
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              child: Text(t('pause', fallback: 'Pause'), style: const TextStyle(color: Colors.white)),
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
          title: Text(t('confirm_initiate', fallback: 'Confirm Initiate')),
          content: Text(t('confirm_start', fallback: 'Are you sure you want to start this contract?')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(t('cancel', fallback: 'Cancel')),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _startContract();
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: Text(t('start', fallback: 'Start'), style: const TextStyle(color: Colors.white)),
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
    return contract!.isPause == "1";
  }

  Widget _reviewCard({required String title, required String rating, required String comment}) {
    double starRating = double.tryParse(rating) ?? 0.0;
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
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
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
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
      return const Center(child: Padding(
        padding: EdgeInsetsGeometry.fromSTEB(0, 20, 0, 0),
        child: CircularProgressIndicator(color: AppColors.primary,),
      ));
    }

    if (contract == null) {
      return Center(child: Text(t('contract_details_not_available', fallback: 'Contract details not available')));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// PROFILE CARD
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
                Padding(
                  padding: const EdgeInsets.fromLTRB(15, 15, 0, 0),
                  child: CircleAvatar(
                    radius: 22.5,
                    backgroundColor: Colors.grey[200],
                    backgroundImage: (profileLogo != null &&
                        profileLogo.isNotEmpty)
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
                            if (memberType == 'C')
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
              _activityRow(t('total_bill', fallback: 'Total Bill'), "\$${_formatCurrency(contract!.totalBill)}"),
              _activityRow(t('in_escrow', fallback: 'In Escrow'), "\$${_formatCurrency(contract!.inEscrow)}"),
              _activityRow(t('amount_paid', fallback: 'Amount Paid'), "\$${_formatCurrency(contract!.milestonePaid)}"),
              _activityRow(t('remaining', fallback: 'Remaining'), "\$${_formatCurrency(contract!.balanceRemain)}"),
              _activityRow(t('total_hour', fallback: 'Total Hour'), _formatMinutes(contract!.totalHour)),
              _activityRow(t('accepted', fallback: 'Accepted'), _formatMinutes(contract!.totalApproved)),
              _activityRow(t('pending', fallback: 'Pending'), _formatMinutes(contract!.totalPending)),
              _activityRow(t('yet_to_bill', fallback: 'Yet to Bill'), "\$${_formatCurrency(contract!.yetToBill)}"),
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
                      color: Colors.green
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
          const SizedBox(height: 20),
        ],

        /// END CONTRACT SECTION

        if (contract!.isContractEnded == "1" && memberType == 'F' && reviewByMe == null)
          Container(
            child: FullWidthButton(
              title: t('send_feedback', fallback: 'Send Feedback'),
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
        else if (contract!.isContractEnded == "0" && memberType == 'C')
          Container(
            child: FullWidthButton(
              title: t('end_contract', fallback: 'End Contract'),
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
        PopupMenuItem<String>(
          value: "new_contract",
          child: Row(
            children: [
              const Icon(Icons.add_business, size: 20, color: Colors.black54),
              const SizedBox(width: 6),
              Text(
                t('new_contract', fallback: 'New Contract'),
                style: const TextStyle(
                  color: Colors.black54,
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: "add_fund",
          child: Row(
            children: [
              const Icon(Icons.add, size: 20, color: Colors.black54),
              const SizedBox(width: 6),
              Text(
                t('add_fund', fallback: 'Add Fund'),
                style: const TextStyle(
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
                  isProcessing ? t('processing', fallback: 'Processing...') : t('start_contract', fallback: 'Start Contract'),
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
                  isProcessing ? t('processing', fallback: 'Processing...') : t('pause_contract', fallback: 'Pause Contract'),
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
    }
  }

  // Navigation methods
  void _navigateToAddFund() {
    final TextEditingController amountController = TextEditingController();
    final FocusNode focusNode = FocusNode();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Text(t('add_fund', fallback: 'Add Fund')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 45,
                child: TextField(
                  controller: amountController,
                  focusNode: focusNode,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontSize: 14),
                  decoration: InputDecoration(
                    hintText: t('enter_amount', fallback: 'Enter amount'),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Colors.grey),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Colors.grey),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: Colors.green,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(t('cancel', fallback: 'Cancel')),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                final amount = amountController.text.trim();

                if (amount.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(t('enter_amount', fallback: 'Enter amount'))),
                  );
                  return;
                }

                Navigator.pop(context);
                _addFund(amount);
              },
              child: Text(t('ok', fallback: 'OK')),
            ),
          ],
        );
      },
    );
  }

  Future<void> _addFund(String amount) async {
    if (isProcessing) return;

    setState(() {
      isProcessing = true;
    });

    print("🚀 ADD FUND CALLED");
    print("📤 Sending: cid=${widget.contractId}, amount=$amount");

    try {
      final response = await _auth.callApi(
        method: "POST",
        api: "/workroom/addfundtoescrow",
        data: {
          "cid": widget.contractId.toString(),
          "amount": amount,
        },
        requireAuth: true,
      );

      print("🔥 Add Fund RESPONSE: $response");

      if (response != null && response['status'] == 1) {
        final message = "Fund added successfully";

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: Colors.green,
            ),
          );

          await _fetchOverview();
        }
      } else {
        final errorMessage =
            response?['response']?['message'] ??
                response?['message'] ??
                "Failed to add fund";

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      print("💥 Add Fund Exception: $e");

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error: $e"),
            backgroundColor: Colors.red,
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

  void _navigateToNewContract() {
    debugPrint("Navigate to New Contract screen");

    // Provide default empty strings for null values
    final projectIdValue = widget.projectId ?? contract?.projectId ?? '';
    final projectTitleValue = widget.projectTitle ?? contract?.projectTitle ?? '';
    final memberIdValue = widget.memberId ?? contract?.contractor.memberId ?? '';

    // ✅ Get these values from the contract object
    final memberNameValue = contract?.contractor.memberName ?? '';
    final memberHeadingValue = contract?.contractor.memberHeading ?? '';
    final logoValue = contract?.contractor.logo ?? '';

    Navigator.push(
      context,
      smoothRoute(
        HireFreelancer(
          projectId: projectIdValue,
          projectTitle: projectTitleValue,
          bidId: memberIdValue,
          memberId: memberIdValue,
          memberName: memberNameValue,
          memberHeading: memberHeadingValue,
          logo: logoValue,
        ),
      ),
    );
  }

}