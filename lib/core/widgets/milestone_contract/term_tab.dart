import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import '../../../Utils/auth_user.dart';
import '../../../core/localization/t.dart';
import '../../../features/contract/data/models/term_model.dart';
import '../../../features/dashboard/presentation/pages/application_details.dart';
import '../../../features/job_list/data/models/job_model.dart';
import '../../../features/job_list/presentation/pages/project_details.dart';
import '../../../features/project_screens_employer/presentation/pages/offer_detail_employer.dart';
import '../../../features/project_screens_freelancer/data/models/offer_model.dart';
import '../../../features/project_screens_freelancer/presentation/pages/offer_details.dart';

class TermsTab extends StatefulWidget {
  final String contractId;
  const TermsTab({super.key, required this.contractId});

  @override
  State<TermsTab> createState() => _TermsTabState();
}

class _TermsTabState extends State<TermsTab> {
  final AuthUser _authUser = AuthUser();

  TermResponse? termResponse;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _fetchTerms();
  }

  Future<void> _fetchTerms() async {
    final res = await _authUser.callApi(
      method: "GET",
      api: "/workroom/term",
      data: {"contract_id": widget.contractId},
    );

    if (res != null && res['status'] == 1) {
      termResponse = TermResponse.fromJson(res);
    }

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(
        child: Padding(
          padding: EdgeInsetsGeometry.fromSTEB(0, 20, 0, 0),
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (termResponse == null) {
      return Center(
        child: Text(
          t(
            'failed_to_load_contract_terms',
            fallback: 'Failed to load contract terms',
          ),
        ),
      );
    }

    final details = termResponse!.data!.contractDetails;
    final isOwner = termResponse!.data!.isOwner == 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// PROFILE CARD
        (() {
          final String profileName;
          final String profileRole; // "Client" or "Freelancer"
          final String? profileLogo;
          final String avgRatingStr;

          if (!isOwner) {
            // I am a freelancer, show employer (owner)
            profileName = details.owner.memberName;
            profileRole = "Client";
            profileLogo = details.owner.logo;
            avgRatingStr = details.owner.statistics?.avgRating ?? "0.0";
          } else {
            // I am an employer, show freelancer (contractor)
            profileName = details.contractor.memberName;
            profileRole = "Freelancer";
            profileLogo = details.contractor.logo;
            avgRatingStr = details.contractor.avgRating;
          }

          final double avgRating = double.tryParse(avgRatingStr) ?? 0.0;
          final String ratingDisplay = avgRating > 0
              ? avgRating.toStringAsFixed(1)
              : "0.0";

          final String statusText;
          final Color statusBg;
          final Color statusTextColor;
          final bool showChevron;

          if (details.isContractEnded == "1") {
            statusText = "Completed";
            statusBg = const Color(0xFFE0F7FA);
            statusTextColor = const Color(0xFF00838F);
            showChevron = false;
          } else if (details.isPause == "1") {
            statusText = "Paused";
            statusBg = const Color(0xFFFFF3E0);
            statusTextColor = const Color(0xFFEF6C00);
            showChevron = isOwner;
          } else {
            statusText = "In Progress";
            statusBg = const Color(0xFFE8F5E9);
            statusTextColor = const Color(0xFF2E7D32);
            showChevron = isOwner;
          }

          // Calculate completion percentage
          double progressPercent = 0.0;
          if (details.isContractEnded == "1") {
            progressPercent = 1.0;
          }
          final int progressDisplay = (progressPercent * 100).toInt();

          // Calculate days left
          String daysLeftText = "";
          if (details.isContractEnded == "1") {
            daysLeftText = "Ended";
          } else {
            DateTime? endDate = DateTime.tryParse(details.contractDate);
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
                          backgroundColor:
                              (profileLogo != null && profileLogo.isNotEmpty)
                              ? Colors.grey[200]
                              : const Color(0xFFE8F5E9),
                          backgroundImage:
                              (profileLogo != null && profileLogo.isNotEmpty)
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
                          ? (tapDetails) {
                              _showInvoiceMenu(
                                context,
                                tapDetails.globalPosition,
                              );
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

        /// CONTRACT INFO
        Container(
          padding: const EdgeInsets.all(15),
          decoration: _cardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Text(
                t('contract_terms', fallback: 'Contract Terms'),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E50),
                ),
              ),
              const SizedBox(height: 18),
              // Main Row
              Row(
                children: [
                  _buildTermCol(
                    label: t('type', fallback: 'Type'),
                    value: details.isHourly
                        ? t('hourly', fallback: 'Hourly')
                        : t('fixed', fallback: 'Fixed'),
                    icon: Icons.assignment_outlined,
                    color: const Color(0xFF2E7D32),
                    bgColor: const Color(0xFFE8F5E9),
                  ),
                  _buildTermCol(
                    label: t('amount', fallback: 'Amount'),
                    value: "₹${details.contractAmount}",
                    icon: Icons.monetization_on_outlined,
                    color: const Color(0xFF1565C0),
                    bgColor: const Color(0xFFE3F2FD),
                  ),
                  _buildTermCol(
                    label: t('contract_date', fallback: 'Contract Date'),
                    value: _formatContractDate(details.contractDate),
                    icon: Icons.calendar_today_outlined,
                    color: const Color(0xFF7B1FA2),
                    bgColor: const Color(0xFFF3E5F5),
                    showBorder: false,
                  ),
                ],
              ),
              // Secondary Row (holds the remaining terms in 3-column alignment)
              const SizedBox(height: 16),
              Row(
                children: details.isHourly
                    ? [
                        _buildTermCol(
                          label: t('max_hours', fallback: 'Max Hours'),
                          value: details.maxHourLimit,
                          icon: Icons.access_time_outlined,
                          color: const Color(0xFFE65100),
                          bgColor: const Color(0xFFFFF3E0),
                        ),
                        _buildTermCol(
                          label: t('manual_hours', fallback: 'Manual Hours'),
                          value: details.allowManualHour
                              ? t('allowed', fallback: 'Allowed')
                              : t('not_allowed', fallback: 'Not Allowed'),
                          icon: Icons.lock_open_outlined,
                          color: const Color(0xFF00838F),
                          bgColor: const Color(0xFFE0F7FA),
                          showBorder: false,
                        ),
                        const Expanded(child: SizedBox()),
                      ]
                    : [
                        _buildTermCol(
                          label: t('manual_hours', fallback: 'Manual Hours'),
                          value: details.allowManualHour
                              ? t('allowed', fallback: 'Allowed')
                              : t('not_allowed', fallback: 'Not Allowed'),
                          icon: Icons.lock_open_outlined,
                          color: const Color(0xFFE65100),
                          bgColor: const Color(0xFFFFF3E0),
                          showBorder: false,
                        ),
                        const Expanded(child: SizedBox()),
                        const Expanded(child: SizedBox()),
                      ],
              ),
              const SizedBox(height: 16),
              const Divider(height: 0.5, thickness: 0.5),
              const SizedBox(height: 16),
              Text(
                t('description', fallback: 'Description'),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E50),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                details.description.trim().isEmpty
                    ? 'No description available'
                    : details.description,
                style: TextStyle(
                  fontSize: 13,
                  color: details.description.trim().isEmpty
                      ? Colors.grey.shade500
                      : Colors.black87,
                  fontStyle: details.description.trim().isEmpty
                      ? FontStyle.italic
                      : FontStyle.normal,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTermCol({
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

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: const [
        BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
      ],
    );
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

  void _showInvoiceMenu(BuildContext context, Offset position) async {
    final selected = await showMenu(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx,
        position.dy,
        position.dx,
        position.dy,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
      color: Colors.white,
      items: [
        PopupMenuItem(
          value: "view",
          child: Row(
            children: [
              const Icon(
                Icons.visibility_outlined,
                size: 18,
                color: Colors.black54,
              ),
              const SizedBox(width: 6),
              Text(
                t('view_offer', fallback: 'View Offer'),
                style: const TextStyle(
                  color: Colors.black54,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
        PopupMenuItem(
          value: "accept",
          child: Row(
            children: [
              const Icon(
                Icons.file_copy_outlined,
                size: 18,
                color: Colors.black54,
              ),
              const SizedBox(width: 6),
              Text(
                t('view_original_proposal', fallback: 'View Original Proposal'),
                style: const TextStyle(
                  color: Colors.black54,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
        PopupMenuItem(
          value: "reject",
          child: Row(
            children: [
              const Icon(Icons.work_outline, size: 18, color: Colors.black54),
              const SizedBox(width: 6),
              Text(
                t(
                  'view_original_job_posting',
                  fallback: 'View original job posting',
                ),
                style: const TextStyle(
                  color: Colors.black54,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    if (selected == null) return;

    if (selected == "view") {
      final details = termResponse?.data?.contractDetails;
      final isOwner = termResponse?.data?.isOwner == 1;

      if (isOwner) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                OfferDetailEmployer(contractId: widget.contractId),
          ),
        );
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OfferDetails(
              offer: OfferModel(
                projectId: details?.projectId ?? '',
                projectTitle: details?.projectTitle ?? '',
                offerId: widget.contractId,
                contractAmount:
                    double.tryParse(details?.contractAmount ?? '0') ?? 0,
                isHourly: details?.isHourly ?? false,
                status: OfferStatus.approved,
                contractDate: details?.contractDate ?? '',
                isContractEnded: false,
              ),
            ),
          ),
        );
      }
    } else if (selected == "accept") {
      final details = termResponse?.data?.contractDetails;
      if (details != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ApplicationDetailsScreen(
              bidId: details.bidId,
              projectId: details.projectId,
              isHourly: details.isHourly,
              memberName: details.contractor.memberName,
              memberHeading: details.contractor.heading,
              logo: details.contractor.logo,
            ),
          ),
        );
      }
    } else if (selected == "reject") {
      final details = termResponse?.data?.contractDetails;
      if (details != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => JobDetails(
              job: JobModel(
                id: details.projectId,
                title: details.projectTitle,
                description: "",
                type: details.isHourly ? "Hourly" : "Fixed",
                level: "",
                budget: details.contractAmount,
                projectType: "",
                location: "",
                countryCode: "",
                proposals: 0,
                postedAgo: "",
                isPaymentVerified: true,
                price: "",
                skills: const [],
                isFav: false,
              ),
            ),
          ),
        );
      }
    }
  }

  String _formatContractDate(String dateStr) {
    final parsed = DateTime.tryParse(dateStr);
    if (parsed == null) return dateStr;
    const months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];
    return "${parsed.day} ${months[parsed.month - 1]} ${parsed.year}";
  }
}
