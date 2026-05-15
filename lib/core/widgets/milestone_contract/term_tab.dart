import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
    final String profileHeading;
    final String? profileLogo;

    if (isOwner) {
      // I am an employer, show freelancer (contractor)
      profileName = details.contractor.memberName;
      profileHeading = details.contractor.heading;
      profileLogo = details.contractor.logo;
    } else {
      // I am a freelancer, show employer (owner)
      profileName = details.owner.organizationName;
      profileHeading = details.owner.memberName;
      profileLogo = details.owner.logo;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
                          GestureDetector(
                            onTapDown: (tapDetails) {
                              _showInvoiceMenu(context, tapDetails.globalPosition);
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
              Text(
                t('description', fallback: 'Description'),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(details.description),
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              "$title:",
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value)),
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
