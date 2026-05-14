import 'package:flutter/material.dart';

import '../../../Utils/auth_user.dart';
import '../../../core/localization/t.dart';
import '../../../features/contract/data/models/term_model.dart';
import '../../../features/project_screens_employer/presentation/pages/offer_detail_employer.dart';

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
      return const Center(child: CircularProgressIndicator());
    }

    if (termResponse == null) {
      return Center(child: Text(t('failed_to_load_contract_terms', fallback: 'Failed to load contract terms')));
    }

    final details = termResponse!.data!.contractDetails;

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
                  backgroundImage: (details.contractor.logo != null &&
                      details.contractor.logo!.isNotEmpty)
                      ? NetworkImage(details.contractor.logo!)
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
                      padding:
                      const EdgeInsets.fromLTRB(0, 15, 10, 0),
                      child: Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            details.contractor.memberName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          GestureDetector(
                            onTapDown: (details) {
                              _showInvoiceMenu(
                                  context, details.globalPosition);
                            },
                            child: const Icon(Icons.more_vert),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding:
                      const EdgeInsets.fromLTRB(0, 0, 10, 0),
                      child: Text(
                        details.contractor.heading,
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
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => OfferDetailEmployer(
            contractId: widget.contractId,
          ),
        ),
      );
    } else if (selected == "accept") {
      print("View Original Proposal");
    } else if (selected == "reject") {
      print("View Original Job Posting");
    }
  }
}
