import 'package:flutter/material.dart';
import 'package:upwrkz/Utils/auth_user.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/localization/t.dart';
import 'package:upwrkz/core/session/session.dart';

class SendRefundBottomSheet extends StatefulWidget {
  final String disputeAmount;
  final Function()? onConfirm;
  final String milestoneId;
  final String? contractId;

  const SendRefundBottomSheet({
    super.key,
    required this.disputeAmount,
    this.onConfirm,
    required this.milestoneId,
    this.contractId,
  });

  @override
  State<SendRefundBottomSheet> createState() => _SendRefundBottomSheetState();
}

class _SendRefundBottomSheetState extends State<SendRefundBottomSheet> {
  bool _isLoading = false;
  String _errorMessage = '';

  Future<void> _sendRefund() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final response = await AuthUser().callApi(
        method: "CUSTOM_POST",
        api: "/workroom/accept_dispute_request",
        requireAuth: true,
        data: {
          'milestone_id': widget.milestoneId,
          'contract_id': widget.contractId,
        },
      );
      if (response is Map<String, dynamic> && response["status"] == 1) {
        if (widget.onConfirm != null) {
          widget.onConfirm!();
        }
        Navigator.pop(context);

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(t('refund_sent_success', fallback: 'Refund of ${widget.disputeAmount} sent successfully')),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        setState(() {
          _errorMessage = response["message"] ?? t('failed_to_process_refund', fallback: 'Failed to process refund');
          _isLoading = false;
        });
      }
    } catch (e) {
      print("Error sending refund: $e");
      setState(() {
        _errorMessage = t('network_error', fallback: 'Network error. Please try again.');
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final maxHeight = screenHeight * 0.7; // Reduced height since no amount selection

    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with close button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    userSession.isFreelancer.value
                        ? t('send_refund', fallback: 'Send Refund')
                        : t('approve_payment', fallback: 'Approve Payment'),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, size: 24),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Error message
              if (_errorMessage.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: Colors.red, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                ),

              // Warning Section
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber, color: Colors.orange, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        userSession.isFreelancer.value
                            ? t('refund_warning', fallback: 'You are about to send a refund of ${widget.disputeAmount}')
                            : t('approve_payment_warning', fallback: 'You are about to approve a payment of ${widget.disputeAmount}'),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Important Information Section
              Text(
                t('important_information', fallback: 'Important Information'),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 12),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: userSession.isFreelancer.value
                    ? [
                        _buildInfoItem(t('refund_amount_info',
                            fallback: 'Refund amount: ${widget.disputeAmount} (full amount)')),
                        const SizedBox(height: 8),
                        _buildInfoItem(t('refund_processing_time',
                            fallback: 'Refunds will be processed within 5-7 business days')),
                        const SizedBox(height: 8),
                        _buildInfoItem(t('refund_deduction_info',
                            fallback: 'The amount will be refund from escrow')),
                        const SizedBox(height: 8),
                        _buildInfoItem(t('refund_cancellation_info',
                            fallback: 'Once initiated, refunds cannot be cancelled')),
                        const SizedBox(height: 8),
                      ]
                    : [
                        _buildInfoItem(t('approve_amount_info',
                            fallback: 'Payment amount: ${widget.disputeAmount} (full amount)')),
                        const SizedBox(height: 8),
                        _buildInfoItem(t('payment_processing_time',
                            fallback: 'Payments will be processed and released to freelancer')),
                        const SizedBox(height: 8),
                        _buildInfoItem(t('escrow_release_info',
                            fallback: 'The amount will be released from the escrow balance')),
                        const SizedBox(height: 8),
                        _buildInfoItem(t('payment_final_info',
                            fallback: 'Once approved, the payment cannot be reversed')),
                        const SizedBox(height: 8),

                      ],
              ),

              const SizedBox(height: 20),

              // Dispute Amount Summary
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      userSession.isFreelancer.value
                          ? t('total_refund_amount', fallback: 'Total Refund Amount:')
                          : t('total_approval_amount', fallback: 'Total Approval Amount:'),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    Text(
                      widget.disputeAmount,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isLoading ? null : () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: BorderSide(color: Colors.grey.shade400),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        t('cancel', fallback: 'Cancel'),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _sendRefund,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                          : Text(
                        userSession.isFreelancer.value
                            ? t('confirm_refund', fallback: 'Confirm Refund')
                            : t('approve_payment', fallback: 'Approve Payment'),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // Bottom padding for safe area
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoItem(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 4),
          child: Icon(Icons.circle, size: 8, color: Colors.grey),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade700,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}