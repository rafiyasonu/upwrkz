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
      data: {
        "contract_id": widget.contractId,
      },
    );

    if (res != null && res['status'] == 1) {
      termResponse = TermResponse.fromJson(res);
    }

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: Padding(
        padding: EdgeInsetsGeometry.fromSTEB(0, 20, 0, 0),
        child: CircularProgressIndicator(color: AppColors.primary),
      ));
    }

    if (termResponse == null) {
      return Center(child: Text(t('failed_to_load_contract_terms', fallback: 'Failed to load contract terms')));
    }

    final details = termResponse!.data!.contractDetails;
    final isOwner = termResponse!.data!.isOwner == 1;

    final String profileName;
    final String? profileLogo;
    final String profileRole = isOwner ? "Freelancer" : "Client";
    final String avgRatingStr = isOwner ? details.contractor.avgRating : "0.0";

    if (isOwner) {
      // I am an employer, show freelancer (contractor)
      profileName = details.contractor.memberName;
      profileLogo = details.contractor.logo;
    } else {
      // I am a freelancer, show employer (owner)
      profileName = details.owner.organizationName;
      profileLogo = details.owner.logo;
    }

    final double avgRating = double.tryParse(avgRatingStr) ?? 0.0;
    final String ratingDisplay = avgRating > 0 ? avgRating.toStringAsFixed(1) : "0.0";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// PROFILE CARD (Matches overview_tab flat style)
        Padding(
          padding: const EdgeInsets.only(bottom: 15, top: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Avatar with online status dot
              Stack(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: Colors.grey[200],
                    backgroundImage: (profileLogo != null && profileLogo.isNotEmpty)
                        ? NetworkImage(profileLogo)
                        : const AssetImage("assets/images/profileimg.png") as ImageProvider,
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

              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profileRole,
                      style: TextStyle(
                        color: Colors.grey[600],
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
                        if (ratingDisplay != "0.0") ...[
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
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // More vertical menu action
              GestureDetector(
                onTapDown: (tapDetails) {
                  _showInvoiceMenu(context, tapDetails.globalPosition);
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.more_vert,
                    color: Colors.black54,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
        ),

        /// CONTRACT INFO
        Container(
          padding: const EdgeInsets.all(15),
          decoration: _cardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _row(t('project', fallback: 'Project'), details.projectTitle),
              _row(t('contract', fallback: 'Contract'), details.contractTitle),
              _row(t('type', fallback: 'Type'), details.isHourly ? t('hourly', fallback: 'Hourly') : t('fixed', fallback: 'Fixed')),
              _row(t('amount', fallback: 'Amount'), "₹ ${details.contractAmount}"),
              _row(t('contract_date', fallback: 'Contract Date'), details.contractDate),
              _row(t('max_hours', fallback: 'Max Hours'), details.maxHourLimit),
              _row(
                t('manual_hours', fallback: 'Manual Hours'),
                details.allowManualHour ? t('allowed', fallback: 'Allowed') : t('not_allowed', fallback: 'Not Allowed'),
              ),
              const SizedBox(height: 12),
              const Divider(height: 1, thickness: 1),
              const SizedBox(height: 12),
              Text(
                t('description', fallback: 'Description'),
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                details.description,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  color: Color(0xFF2C3E50),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF2C3E50),
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: const [
        BoxShadow(
          color: Colors.black12,
          blurRadius: 6,
          offset: Offset(0, 3),
        ),
      ],
    );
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
              const Icon(Icons.visibility_outlined, size: 18, color: Colors.black54),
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
              const Icon(Icons.file_copy_outlined, size: 18, color: Colors.black54),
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
                t('view_original_job_posting', fallback: 'View original job posting'),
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
            builder: (context) => OfferDetailEmployer(
              contractId: widget.contractId,
            ),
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
                contractAmount: double.tryParse(details?.contractAmount ?? '0') ?? 0,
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
}
