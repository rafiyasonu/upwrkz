import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'case_chat_bottom_sheet.dart';
import 'additional_info_bottom_sheet.dart'; // Updated import name
import 'send_refund_bottom_sheet.dart'; // Updated import name

class DisputeDetailsScreen extends StatefulWidget {
  final String disputeId;

  const DisputeDetailsScreen({
    Key? key,
    required this.disputeId,
  }) : super(key: key);

  @override
  State<DisputeDetailsScreen> createState() => _DisputeDetailsScreenState();
}

class _DisputeDetailsScreenState extends State<DisputeDetailsScreen> {
  final List<Map<String, dynamic>> topData = [
    {'title': 'Payment Issue', 'date': '2026-01-20'},
    {'title': 'Quality Concern', 'date': '2026-01-21'},
    {'title': 'Deadline Missed', 'date': '2026-01-22'},
    {'title': 'Scope Change', 'date': '2026-01-23'},
    {'title': 'Communication', 'date': '2026-01-24'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        elevation: 0.25,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text(
          'Resolution Center',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            /// ================= TOP CASES =================
            SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                itemCount: topData.length,
                itemBuilder: (context, index) {
                  return _buildTopCard(topData[index], index);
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
                  _actionsCard(),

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

  /// Method to show chat bottom sheet
  void _showChatBottomSheet(BuildContext context) {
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
      builder: (context) => CaseChatBottomSheet(caseId: 'DM-00000085'),
    );
  }

  /// Method to show additional info bottom sheet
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
        onSubmit: (text, attachments) {
          // Handle the submitted information
          print('Additional Info Submitted: $text');
          print('Attachments: $attachments');
          // You can add your API call here
        },
      ),
    );
  }

  /// Method to show send refund bottom sheet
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
        disputeAmount: '₹12.00',
        isPartialRefundAvailable: true,
        onConfirm: (amount) {
          // Handle the refund confirmation
          print('Refund Amount: $amount');
          // You can add your API call here
        },
      ),
    );
  }

  /// ================= CASE DETAILS CARD =================
  Widget _caseDetailsCard() {
    return Card(
      color: Colors.white,
      elevation: 0.25,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Case Details',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'Open',
                    style: TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _detailRow('ID', 'DM-00000085'),
            const SizedBox(height: 12),
            _detailRow('Dispute Amount', '₹12.00'),
            const SizedBox(height: 12),
            _detailRow('Role', 'Freelancer'),
            const SizedBox(height: 12),
            _detailRow('Created On', '2026-01-22'),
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
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Actions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Divider(height: 1, color: Colors.grey.shade200),
          _actionTile(
            icon: Icons.reply,
            iconBg: Colors.green.withOpacity(0.1),
            iconColor: Colors.green,
            title: 'Send Refund',
            subtitle: 'Initiate refund to buyer',
            onTap: () => _showSendRefundBottomSheet(context), // Updated method call
          ),
          Divider(height: 1, color: Colors.grey.shade200),
          _actionTile(
            icon: Icons.info_outline,
            iconBg: Colors.orange.withOpacity(0.1),
            iconColor: Colors.orange,
            title: 'Additional Information',
            subtitle: 'Submit more evidence or details',
            onTap: () => _showAdditionalInfoBottomSheet(context), // Updated method call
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
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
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
                  child: Icon(Icons.chat_bubble_outline,
                      color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Case Communication',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Icon(Icons.keyboard_arrow_up,
                    color: Colors.grey.shade600),
              ],
            ),

            const SizedBox(height: 16),

            /// Chat Active Badge
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                '● Chat Active • 48h 30m remaining',
                style: TextStyle(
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
                      children: const [
                        Text(
                          'Unknown',
                          style: TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 14),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'acC',
                          style:
                              TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Offer: ₹12.00 | ₹0.00',
                          style: TextStyle(
                              fontSize: 12, color: Colors.orange),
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
                label: const Text(
                  'Go to Chat',
                  style: TextStyle(fontSize: 16, color: Colors.white),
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

  /// ================= TOP CARD =================
  Widget _buildTopCard(Map<String, dynamic> item, int index) {
    return Container(
      width: 180,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Case ${index + 1}',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          Text(
            item['title'],
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          Text(
            item['date'],
            style:
                TextStyle(fontSize: 10, color: Colors.grey.shade600),
          ),
        ],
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
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconBg,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(subtitle,
                      style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600)),
                ],
              ),
            ),
            Icon(Icons.chevron_right,
                color: Colors.grey.shade400),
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
        Text(label,
            style:
                TextStyle(fontSize: 14, color: Colors.grey.shade600)),
        Text(value,
            style: const TextStyle(
                fontSize: 14, fontWeight: FontWeight.w500)),
      ],
    );
  }
}