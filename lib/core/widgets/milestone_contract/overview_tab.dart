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
  bool _showHourlyDetails = false;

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
              content: Text(
                t(
                  'contract_paused_successfully',
                  fallback: 'Contract paused successfully',
                ),
              ),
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
            SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
          );
        }
      }
    } catch (e) {
      print("💥 Pause Exception: $e");

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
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
              content: Text(
                t(
                  'contract_started_successfully',
                  fallback: 'Contract started successfully',
                ),
              ),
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
            SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
          );
        }
      }
    } catch (e) {
      print("💥 Start Exception: $e");

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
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
          content: Text(
            t(
              'confirm_pause',
              fallback: 'Are you sure you want to pause this contract?',
            ),
          ),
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
              child: Text(
                t('pause', fallback: 'Pause'),
                style: const TextStyle(color: Colors.white),
              ),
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
          content: Text(
            t(
              'confirm_start',
              fallback: 'Are you sure you want to start this contract?',
            ),
          ),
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
              child: Text(
                t('start', fallback: 'Start'),
                style: const TextStyle(color: Colors.white),
              ),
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

  bool get isContractPaused {
    if (contract == null) return false;
    return contract!.isPause == "1";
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
                  fontSize: 14,
                ),
              ),
              Row(
                children: [
                  const Icon(Icons.star, color: Colors.orange, size: 17),
                  const SizedBox(width: 4),
                  Text(
                    starRating.toStringAsFixed(1),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 4),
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
      return const Center(
        child: Padding(
          padding: EdgeInsetsGeometry.fromSTEB(0, 20, 0, 0),
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (contract == null) {
      return Center(
        child: Text(
          t(
            'contract_details_not_available',
            fallback: 'Contract details not available',
          ),
        ),
      );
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
            profileName = contract!.owner.memberName;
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
            } else if (contract!.isHourly) {
              double limitHours =
                  double.tryParse(contract!.maxHourLimit) ?? 0.0;
              double approvedMinutes =
                  double.tryParse(contract!.totalApproved) ?? 0.0;
              double approvedHours = approvedMinutes / 60.0;
              if (limitHours > 0) {
                progressPercent = (approvedHours / limitHours).clamp(0.0, 1.0);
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
                            style: TextStyle(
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
                        Text(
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

        /// STATS CARD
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
              // Header Row: Budget Summary and View Details action link
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    t('budget_summary', fallback: 'Budget Summary'),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2C3E50),
                    ),
                  ),
                  if (contract!.isHourly)
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _showHourlyDetails = !_showHourlyDetails;
                        });
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _showHourlyDetails
                                ? t('view_less', fallback: 'View Less')
                                : t('view_more', fallback: 'View More'),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF2E7D32),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Icon(
                            _showHourlyDetails
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            color: const Color(0xFF2E7D32),
                            size: 16,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              // Grid Row: 4 Columns (Total Budget, In Escrow, Paid, Remaining)
              Row(
                children: [
                  _buildBudgetCol(
                    label: t('total_bill', fallback: 'Total Bill'),
                    value: "\$${_formatCurrency(contract!.totalBill)}",
                    icon: Icons.account_balance_wallet_outlined,
                    color: const Color(0xFF2E7D32),
                    bgColor: const Color(0xFFE8F5E9),
                  ),
                  _buildBudgetCol(
                    label: t('in_escrow', fallback: 'In Escrow'),
                    value: "\$${_formatCurrency(contract!.inEscrow)}",
                    icon: Icons.shield_outlined,
                    color: const Color(0xFF1565C0),
                    bgColor: const Color(0xFFE3F2FD),
                  ),
                  _buildBudgetCol(
                    label: t('amount_paid', fallback: 'Amount Paid'),
                    value: "\$${_formatCurrency(contract!.milestonePaid)}",
                    icon: Icons.monetization_on_outlined,
                    color: const Color(0xFF7B1FA2),
                    bgColor: const Color(0xFFF3E5F5),
                  ),
                  _buildBudgetCol(
                    label: t('remaining', fallback: 'Remaining'),
                    value: "\$${_formatCurrency(contract!.balanceRemain)}",
                    icon: Icons.wallet_outlined,
                    color: const Color(0xFFE65100),
                    bgColor: const Color(0xFFFFF3E0),
                    showBorder: false,
                  ),
                ],
              ),
              // Hourly details (toggled display)
              if (contract!.isHourly && _showHourlyDetails) ...[
                const SizedBox(height: 16),
                const Divider(height: 1, thickness: 1),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _buildBudgetCol(
                      label: t('total_hour', fallback: 'Total Hour'),
                      value: _formatMinutes(contract!.totalHour),
                      icon: Icons.access_time_outlined,
                      color: Colors.teal,
                      bgColor: Colors.teal[50]!,
                    ),
                    _buildBudgetCol(
                      label: t('accepted', fallback: 'Accepted'),
                      value: _formatMinutes(contract!.totalApproved),
                      icon: Icons.check_circle_outline,
                      color: Colors.green,
                      bgColor: Colors.green[50]!,
                    ),
                    _buildBudgetCol(
                      label: t('pending', fallback: 'Pending'),
                      value: _formatMinutes(contract!.totalPending),
                      icon: Icons.hourglass_empty_outlined,
                      color: Colors.amber[800]!,
                      bgColor: Colors.amber[50]!,
                    ),
                    _buildBudgetCol(
                      label: t('yet_to_bill', fallback: 'Yet to Bill'),
                      value: "\$${_formatCurrency(contract!.yetToBill)}",
                      icon: Icons.receipt_long_outlined,
                      color: Colors.indigo,
                      bgColor: Colors.indigo[50]!,
                      showBorder: false,
                    ),
                  ],
                ),
              ],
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
                      color: const Color(0xFF2E7D32),
                    ),
                  ),
                  if (memberType == 'C' && isOwner && reviewToMe == null)
                    const SizedBox(height: 2),
                  Text(
                    "Freelancer not send feedback yet",
                    style: const TextStyle(color: Colors.orange, fontSize: 14),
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
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 10),
          _reviewCard(
            title: t('your_review', fallback: 'Your Review'),
            rating: reviewByMe!.rating,
            comment: reviewByMe!.review,
          ),
          const SizedBox(height: 13),
          _reviewCard(
            title: memberType == 'F'
                ? t('employer_review', fallback: "Employer's Review")
                : t('freelancer_review', fallback: "Freelancer's Review"),
            rating: reviewToMe!.rating,
            comment: reviewToMe!.review,
          ),
          const SizedBox(height: 15),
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

                if (result == true) {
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

                if (result == true) {
                  _fetchOverview();
                }
              },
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
                  isProcessing
                      ? t('processing', fallback: 'Processing...')
                      : t('start_contract', fallback: 'Start Contract'),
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
                  isProcessing
                      ? t('processing', fallback: 'Processing...')
                      : t('pause_contract', fallback: 'Pause Contract'),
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
                    SnackBar(
                      content: Text(
                        t('enter_amount', fallback: 'Enter amount'),
                      ),
                    ),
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
        data: {"cid": widget.contractId.toString(), "amount": amount},
        requireAuth: true,
      );

      print("🔥 Add Fund RESPONSE: $response");

      if (response != null && response['status'] == 1) {
        final message = "Fund added successfully";

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(message), backgroundColor: Colors.green),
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
            SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
          );
        }
      }
    } catch (e) {
      print("💥 Add Fund Exception: $e");

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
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
    final projectTitleValue =
        widget.projectTitle ?? contract?.projectTitle ?? '';
    final memberIdValue =
        widget.memberId ?? contract?.contractor.memberId ?? '';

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
