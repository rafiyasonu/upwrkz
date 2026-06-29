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
    required this.contractId,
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
              response["message"] ??
              t(
                'failed_to_load_dispute_details',
                fallback: 'Failed to load dispute details',
              );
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
              response["message"] ??
              t(
                'failed_to_load_dispute_details',
                fallback: 'Failed to load dispute details',
              );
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
      backgroundColor: const Color.fromARGB(255, 253, 252, 250),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 253, 252, 250),
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 50,
        title: Text(
          t('resolution_center', fallback: 'Resolution Center'),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: Color(0xFF111827),
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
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
                  const SizedBox(height: 5),

                  /// ================= TOP CASES =================
                  if (_steps != null && _steps!.isNotEmpty)
                    SizedBox(
                      height: 130,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 15,
                        ),
                        itemCount: _steps!.length,
                        itemBuilder: (context, index) {
                          return _buildTopCard(_steps![index], index);
                        },
                      ),
                    ),

                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 2,
                    ),
                    child: Column(
                      children: [
                        /// ================= CASE DETAILS =================
                        _caseDetailsCard(),

                        const SizedBox(height: 15),

                        /// ================= ACTIONS =================
                        if (!widget.isApproved) ...[
                          _actionsCard(),
                          const SizedBox(height: 15),
                        ],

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
    final title =
        step['heading']?.toString() ??
        '${t('step', fallback: 'Step')} ${index + 1}';
    final date = step['date']?.toString() ?? t('no_date', fallback: 'No date');
    final isActive = step['is_active'] == 1;

    String formattedDate = date;
    if (date.contains(' ')) {
      formattedDate = date.split(' ')[0];
    }

    return Container(
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(14),
      constraints: const BoxConstraints(minWidth: 140, maxWidth: 240),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFFEFF6FF) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isActive ? const Color(0xFFDBEAFE) : const Color(0xFFF1F3F5),
          width: isActive ? 2 : 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: isActive
                ? const Color(0xFF1E40AF).withValues(alpha: 0.04)
                : Colors.black.withValues(alpha: 0.01),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${t('step', fallback: 'Step')} $stepNumber',
            style: TextStyle(
              fontSize: 11,
              color: isActive ? const Color(0xFF1E40AF) : Colors.black45,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: isActive ? const Color(0xFF111827) : Colors.black54,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            formattedDate,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: isActive
                  ? const Color(0xFF1E40AF).withValues(alpha: 0.7)
                  : Colors.black38,
            ),
          ),
        ],
      ),
    );
  }

  /// ================= CASE DETAILS CARD =================
  Widget _caseDetailsCard() {
    final isOpen = _contractDetails?['dispute_status'] == "0";
    final status = isOpen
        ? t('open', fallback: "Open")
        : t('closed', fallback: "Closed");
    final statusColor = isOpen
        ? const Color(0xFF047857)
        : const Color(0xFFEF4444);
    final statusBg = isOpen ? const Color(0xFFECFDF5) : const Color(0xFFFEF2F2);
    final statusBorder = isOpen
        ? const Color(0xFFD1FAE5)
        : const Color(0xFFFEE2E2);

    final amount = '₹${_contractDetails?['milestone_amount'] ?? '0.00'}';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F3F5), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Top Gradient Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color.fromARGB(255, 46, 113, 21),
                  Color.fromARGB(255, 72, 183, 38),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      t('case_details', fallback: 'Case Details'),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: statusBorder),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 3),
          Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Prominent Amount Card (Colorful & Premium)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFAF5FF), Color(0xFFF5F3FF)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFFEDE9FE),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: const Color(0xFF8B5CF6).withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.account_balance_wallet_rounded,
                          color: Color(0xFF7C3AED),
                          size: 17,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t('dispute_amount', fallback: 'Dispute Amount'),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF6B21A8),
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            amount,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF5B21B6),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                /// Metadata Rows
                _infoDetailRow(
                  icon: Icons.qr_code_rounded,
                  iconColor: const Color(0xFF3B82F6),
                  iconBg: const Color(0xFFEFF6FF),
                  label: t('id', fallback: 'ID'),
                  value: _contractDetails?['case_number'] ?? 'N/A',
                ),
                const SizedBox(height: 10),
                _infoDetailRow(
                  icon: Icons.person_pin_rounded,
                  iconColor: const Color(0xFF10B981),
                  iconBg: const Color(0xFFECFDF5),
                  label: t('role', fallback: 'Role'),
                  value: userSession.isFreelancer.value
                      ? t('freelancer', fallback: 'Freelancer')
                      : t('employer', fallback: 'Employer'),
                ),
                const SizedBox(height: 10),
                _infoDetailRow(
                  icon: Icons.calendar_today_rounded,
                  iconColor: const Color(0xFFF59E0B),
                  iconBg: const Color(0xFFFFFBEB),
                  label: t('created_on', fallback: 'Created On'),
                  value:
                      _contractDetails?['dispute_date']
                          ?.toString()
                          .split(' ')
                          .first ??
                      '2026-01-22',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoDetailRow({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: iconBg,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: iconColor, size: 16),
        ),
        const SizedBox(width: 10),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: Colors.black45,
            fontWeight: FontWeight.w600,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: Color(0xFF111827),
          ),
        ),
      ],
    );
  }

  /// ================= ACTIONS CARD =================
  Widget _actionsCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F3F5), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              t('actions', fallback: 'Actions'),
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: Color(0xFF111827),
              ),
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF3F4F6)),
          _actionTile(
            icon: Icons.reply_rounded,
            iconBg: const Color(0xFFECFDF5),
            iconColor: const Color(0xFF047857),
            title: userSession.isFreelancer.value
                ? t('send_refund', fallback: 'Send Refund')
                : t('approve_payment', fallback: 'Approve Payment'),
            subtitle: userSession.isFreelancer.value
                ? t('initiate_refund', fallback: 'Initiate refund to buyer')
                : t(
                    'approve_and_release',
                    fallback: 'Approve and release payment',
                  ),
            onTap: () => _showSendRefundBottomSheet(context),
          ),
          const Divider(height: 1, color: Color(0xFFF3F4F6)),
          _actionTile(
            icon: Icons.info_outline_rounded,
            iconBg: const Color(0xFFFFF7ED),
            iconColor: const Color(0xFFC2410C),
            title: t(
              'additional_information',
              fallback: 'Additional Information',
            ),
            subtitle: t(
              'submit_more_evidence',
              fallback: 'Submit more evidence or details',
            ),
            onTap: () => _showAdditionalInfoBottomSheet(context),
          ),
        ],
      ),
    );
  }

  /// ================= CASE COMMUNICATION CARD =================
  Widget _caseCommunicationCard() {
    final otherParty = userSession.isFreelancer.value
        ? (_contractDetails?['owner'])
        : (_contractDetails?['contractor']);
    final otherPartyName =
        otherParty?['member_name'] ?? t('unknown', fallback: 'Unknown');
    final otherPartyRole = userSession.isFreelancer.value
        ? t('client', fallback: 'Client')
        : t('freelancer', fallback: 'Freelancer');

    String initials = '';
    if (otherPartyName.isNotEmpty) {
      final words = otherPartyName.trim().split(' ');
      if (words.length >= 2) {
        initials = '${words[0][0]}${words[1][0]}';
      } else if (words.isNotEmpty && words[0].isNotEmpty) {
        initials = words[0][0];
      }
    }
    initials = initials.toUpperCase();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F3F5), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [
            /// Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(
                    Icons.chat_bubble_outline_rounded,
                    color: AppColors.primary,
                    size: 15,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    t('case_communication', fallback: 'Case Communication'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF111827),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            /// Chat Active Badge
            Container(
              width: double.infinity,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFDBEAFE)),
              ),
              child: Text(
                t('chat_active', fallback: '● Chat Active • 48h 30m remaining'),
                style: const TextStyle(
                  color: Color(0xFF1E40AF),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 15),

            /// User Card
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFF1F3F5)),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                    child: Text(
                      initials,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          otherPartyName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            color: Color(0xFF111827),
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          otherPartyRole,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black54,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        /// Offer badge
                        // Container(
                        //   padding: const EdgeInsets.symmetric(
                        //     horizontal: 8,
                        //     vertical: 4,
                        //   ),
                        //   decoration: BoxDecoration(
                        //     color: const Color(0xFFFFFBEB),
                        //     borderRadius: BorderRadius.circular(6),
                        //     border: Border.all(color: const Color(0xFFFEF3C7)),
                        //   ),
                        //   child: Row(
                        //     mainAxisSize: MainAxisSize.min,
                        //     children: [
                        //       const Icon(
                        //         Icons.local_offer_outlined,
                        //         size: 12,
                        //         color: Color(0xFFD97706),
                        //       ),
                        //       const SizedBox(width: 4),
                        //       Text(
                        //         '${t('offer', fallback: 'Offer')}: ₹${_contractDetails?['milestone_amount'] ?? '0.00'}',
                        //         style: const TextStyle(
                        //           fontSize: 11,
                        //           fontWeight: FontWeight.bold,
                        //           color: Color(0xFFD97706),
                        //         ),
                        //       ),
                        //     ],
                        //   ),
                        // ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// Go to Chat Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () => _showChatBottomSheet(context),
                icon: const Icon(
                  Icons.chat_bubble_rounded,
                  color: Colors.white,
                  size: 18,
                ),
                label: Text(
                  t('go_to_chat', fallback: 'Go to Chat'),
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
                  shadowColor: AppColors.primary.withValues(alpha: 0.2),
                ),
              ),
            ),
            const SizedBox(height: 5),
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
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
        child: Row(
          children: [
            Container(
              width: 35,
              height: 35,
              decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
              child: Icon(icon, color: iconColor, size: 18),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black45,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.black26),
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
          style: const TextStyle(
            fontSize: 13,
            color: Colors.black45,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: Color(0xFF111827),
          ),
        ),
      ],
    );
  }

  void _showChatBottomSheet(BuildContext context) {
    // Get the submission array from case details
    final submissions = _CaseDetails?['submission'] as List<dynamic>?;
    final contractDetails = _CaseDetails;
    final otherParty =
        _contractDetails?['owner'] ?? _contractDetails?['contractor'];
    final otherPartyName =
        otherParty?['member_name'] ?? t('unknown', fallback: 'Unknown');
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
        contractId:
            _contractDetails?['contract_id'] ??
            '', // Use contract_id from contract details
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
