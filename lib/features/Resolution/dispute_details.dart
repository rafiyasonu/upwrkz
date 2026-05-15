import 'package:flutter/material.dart';
import 'package:upwrkz/Utils/auth_user.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/localization/t.dart';
import 'package:upwrkz/core/session/session.dart';
import 'case_chat_bottom_sheet.dart';
import 'additional_info_bottom_sheet.dart';
import 'send_refund_bottom_sheet.dart';

class DisputeDetailsScreen extends StatefulWidget {
  final String disputeId;
  final String contractId;
  final bool isApproved;

  const DisputeDetailsScreen({
    super.key,
    required this.disputeId,
    required  this.contractId,
    required this.isApproved,
  });

  @override
  State<DisputeDetailsScreen> createState() => _DisputeDetailsScreenState();
}

class _DisputeDetailsScreenState extends State<DisputeDetailsScreen> {
  Map<String, dynamic>? _disputeData;
  Map<String, dynamic>? _contractDetails;
  Map<String, dynamic>? _CaseDetails;
  List<dynamic>? _steps;
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadDisputeDetails();
    _loadCaseCommunicationDetails();
  }

  Future<void> _loadDisputeDetails() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final response = await AuthUser().callApi(
        method: "GET",
        api: "/workroom/view_dispute",
        requireAuth: true,
        data: {'milestone_id': widget.disputeId},
      );

      if (response is Map<String, dynamic> && response["status"] == 1) {
        final data = response["response"]?["data"];

        setState(() {
          _disputeData = data;
          _contractDetails = data?["contractDetails"];
          _steps = data?["step"];
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage =
              response["message"] ?? t('failed_to_load_dispute_details', fallback: 'Failed to load dispute details');
          _isLoading = false;
        });
      }
    } catch (e) {
      print("Error loading dispute details: $e");
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _loadCaseCommunicationDetails() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final response = await AuthUser().callApi(
        method: "GET",
        api: "/workroom/dispute_negotiation",
        requireAuth: true,
        data: {'milestone_id': widget.disputeId, 'is_additional': '0'},
      );

      if (response is Map<String, dynamic> && response["status"] == 1) {
        final data = response["response"]?["data"];

        setState(() {
          // Store the contract details which includes the submission array
          _CaseDetails = data?["contractDetails"];
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage =
              response["message"] ?? t('failed_to_load_dispute_details', fallback: 'Failed to load dispute details');
          _isLoading = false;
        });
      }
    } catch (e) {
      print("Error loading dispute details: $e");
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF6F4F1),
      appBar: AppBar(
        backgroundColor: Color(0xFFF6F4F1),
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 40,
        title: Text(
          t('resolution_center', fallback: 'Resolution Center'),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        iconTheme: IconThemeData(color: Colors.black),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary,))
          : _errorMessage.isNotEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              _errorMessage,
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadDisputeDetails,
              child: Text(t('retry', fallback: 'Retry')),
            ),
          ],
        ),
      )
          : SingleChildScrollView(
        child: Column(
          children: [
            /// ================= TOP CASES =================
            if (_steps != null && _steps!.isNotEmpty)
              SizedBox(
                height: 120,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  itemCount: _steps!.length,
                  itemBuilder: (context, index) {
                    return _buildTopCard(_steps![index], index);
                  },
                ),
              ),

            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  /// ================= CASE DETAILS =================
                  _caseDetailsCard(),

                  const SizedBox(height: 12),

                  /// ================= ACTIONS =================
                  if (!widget.isApproved) _actionsCard(),

                  const SizedBox(height: 12),

                  /// ================= CASE COMMUNICATION =================
                  _caseCommunicationCard(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ================= TOP CASES =================
  Widget _buildTopCard(Map<String, dynamic> step, int index) {
    final stepNumber = step['step']?.toString() ?? (index + 1).toString();
    final title = step['heading']?.toString() ?? '${t('step', fallback: 'Step')} ${index + 1}';
    final date = step['date']?.toString() ?? t('no_date', fallback: 'No date');

    String formattedDate = date;
    if (date.contains(' ')) {
      formattedDate = date.split(' ')[0];
    }

    return Container(
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: step['is_active'] == 1
            ? AppColors.primary.withOpacity(0.1)
            : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: step['is_active'] == 1
              ? AppColors.primary
              : Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${t('step', fallback: 'Step')} $stepNumber',
            style: TextStyle(
              fontSize: 12,
              color: step['is_active'] == 1
                  ? AppColors.primary
                  : Colors.grey.shade700,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: step['is_active'] == 1
                  ? Colors.black
                  : Colors.grey.shade800,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          Text(
            formattedDate,
            style: TextStyle(
              fontSize: 10,
              color: step['is_active'] == 1
                  ? Colors.grey.shade700
                  : Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  /// ================= CASE DETAILS CARD =================
  Widget _caseDetailsCard() {
    final status = _contractDetails?['dispute_status'] == "0"
        ? t('open', fallback: "Open")
        : t('closed', fallback: "Closed");
    final statusColor = _contractDetails?['dispute_status'] == "0"
        ? Colors.green
        : Colors.red;
    final statusBg = _contractDetails?['dispute_status'] == "0"
        ? Colors.green.withOpacity(0.1)
        : Colors.red.withOpacity(0.1);

    return Card(
      color: Colors.white,
      elevation: 0.25,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  t('case_details', fallback: 'Case Details'),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _detailRow(t('id', fallback: 'ID'), _contractDetails?['case_number'] ?? 'N/A'),
            const SizedBox(height: 12),
            _detailRow(
              t('dispute_amount', fallback: 'Dispute Amount'),
              '₹${_contractDetails?['milestone_amount'] ?? '0.00'}',
            ),
            const SizedBox(height: 12),
            _detailRow(t('role', fallback: 'Role'),
                userSession.isFreelancer.value ? t('freelancer', fallback: 'Freelancer') : t('employer', fallback: 'Employer')),
            const SizedBox(height: 12),
            _detailRow(
              t('created_on', fallback: 'Created On'),
              _contractDetails?['dispute_date']?.toString().split(' ').first ??
                  '2026-01-22',
            ),
          ],
        ),
      ),
    );
  }

  /// ================= ACTIONS CARD =================
  Widget _actionsCard() {
    return Card(
      color: Colors.white,
      elevation: 0.25,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Actions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          Divider(height: 1, color: Colors.grey.shade200),
          _actionTile(
            icon: Icons.reply,
            iconBg: Colors.green.withOpacity(0.1),
            iconColor: Colors.green,
            title: userSession.isFreelancer.value
                ? t('send_refund', fallback: 'Send Refund')
                : t('approve_payment', fallback: 'Approve Payment'),
            subtitle: userSession.isFreelancer.value
                ? t('initiate_refund', fallback: 'Initiate refund to buyer')
                : t('approve_and_release', fallback: 'Approve and release payment'),
            onTap: () => _showSendRefundBottomSheet(context),
          ),
          Divider(height: 1, color: Colors.grey.shade200),
          _actionTile(
            icon: Icons.info_outline,
            iconBg: Colors.orange.withOpacity(0.1),
            iconColor: Colors.orange,
            title: t('additional_information', fallback: 'Additional Information'),
            subtitle: t('submit_more_evidence', fallback: 'Submit more evidence or details'),
            onTap: () => _showAdditionalInfoBottomSheet(context),
          ),
        ],
      ),
    );
  }

  /// ================= CASE COMMUNICATION CARD =================
  Widget _caseCommunicationCard() {
    return Card(
      color: Colors.white,
      elevation: 0.25,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            /// Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.chat_bubble_outline,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Case Communication',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                Icon(Icons.keyboard_arrow_up, color: Colors.grey.shade600),
              ],
            ),

            const SizedBox(height: 16),

            /// Chat Active Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                t('chat_active', fallback: '● Chat Active • 48h 30m remaining'),
                style: const TextStyle(
                  color: Colors.green,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            const SizedBox(height: 16),

            /// User Card
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: Colors.grey.shade300,
                    child: const Icon(Icons.person, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t('other_party_name', fallback: 'Other Party Name'),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          t('other_party_role', fallback: 'Other Party Role'),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${t('offer', fallback: 'Offer')}: ₹${_contractDetails?['milestone_amount'] ?? '0.00'} | ₹0.00',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.orange,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            /// Go to Chat Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () => _showChatBottomSheet(context),
                icon: const Icon(Icons.chat, color: Colors.white, size: 20),
                label: Text(
                  t('go_to_chat', fallback: 'Go to Chat'),
                  style: const TextStyle(fontSize: 16, color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ================= ACTION TILE =================
  Widget _actionTile({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
              child: Icon(icon, color: iconColor),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }

  /// ================= DETAIL ROW =================
  Widget _detailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  void _showChatBottomSheet(BuildContext context) {
    // Get the submission array from case details
    final submissions = _CaseDetails?['submission'] as List<dynamic>?;
    final contractDetails = _CaseDetails;
    final otherParty = _contractDetails?['owner'] ?? _contractDetails?['contractor'];
    final otherPartyName = otherParty?['member_name'] ?? t('unknown', fallback: 'Unknown');
    final otherPartyRole = otherParty == _contractDetails?['owner']
        ? t('client', fallback: 'Client')
        : t('freelancer', fallback: 'Freelancer');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      builder: (context) => CaseChatBottomSheet(
        caseId: widget.disputeId,
        submissions: submissions ?? [], // Pass all submissions
        contractDetails: contractDetails,
        disputeAmount: '₹${_contractDetails?['milestone_amount'] ?? '0.00'}',
      ),
    );
  }

  void _showAdditionalInfoBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      builder: (context) => AdditionalInfoBottomSheet(
        milestoneId: widget.disputeId,
        contractId: _contractDetails?['contract_id'] ?? '', // Use contract_id from contract details
      ),
    ).then((success) {
      if (success == true) {
        // Refresh the data if submission was successful
        _loadCaseCommunicationDetails();
      }
    });
  }
  void _showSendRefundBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      builder: (context) => SendRefundBottomSheet(
        disputeAmount: '₹${_contractDetails?['milestone_amount'] ?? '0.00'}',
        milestoneId: widget.disputeId,
        contractId: widget.contractId,
        onConfirm: () {
          print('Refund initiated');
        },
      ),
    );
  }
}