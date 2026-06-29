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
            content: Text(
              t(
                'refund_sent_success',
                fallback: 'Refund of ${widget.disputeAmount} sent successfully',
              ),
            ),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        setState(() {
          _errorMessage =
              response["message"] ??
              t(
                'failed_to_process_refund',
                fallback: 'Failed to process refund',
              );
          _isLoading = false;
        });
      }
    } catch (e) {
      print("Error sending refund: $e");
      setState(() {
        _errorMessage = t(
          'network_error',
          fallback: 'Network error. Please try again.',
        );
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final maxHeight = screenHeight * 0.75;
    final isFreelancer = userSession.isFreelancer.value;

    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Drag handle
              Center(
                child: Container(
                  margin: const EdgeInsets.only(bottom: 15),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Header with close button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isFreelancer
                        ? t('send_refund', fallback: 'Send Refund')
                        : t('approve_payment', fallback: 'Approve Payment'),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF111827),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              // Error message
              if (_errorMessage.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 15),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFEE2E2)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: Color(0xFFEF4444),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage,
                          style: const TextStyle(
                            color: Color(0xFFEF4444),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Warning Section
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: Color(0xFFB45309),
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        isFreelancer
                            ? t(
                                'refund_warning',
                                fallback:
                                    'You are about to send a refund of ${widget.disputeAmount}',
                              )
                            : t(
                                'approve_payment_warning',
                                fallback:
                                    'You are about to approve a payment of ${widget.disputeAmount}',
                              ),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFB45309),
                          height: 1.4,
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
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(height: 12),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: isFreelancer
                    ? [
                        _buildInfoItem(
                          t(
                            'refund_amount_info',
                            fallback:
                                'Refund amount: ${widget.disputeAmount} (full amount)',
                          ),
                        ),
                        const SizedBox(height: 10),
                        _buildInfoItem(
                          t(
                            'refund_processing_time',
                            fallback:
                                'Refunds will be processed within 5-7 business days',
                          ),
                        ),
                        const SizedBox(height: 10),
                        _buildInfoItem(
                          t(
                            'refund_deduction_info',
                            fallback: 'The amount will be refunded from escrow',
                          ),
                        ),
                        const SizedBox(height: 10),
                        _buildInfoItem(
                          t(
                            'refund_cancellation_info',
                            fallback:
                                'Once initiated, refunds cannot be cancelled',
                          ),
                        ),
                      ]
                    : [
                        _buildInfoItem(
                          t(
                            'approve_amount_info',
                            fallback:
                                'Payment amount: ${widget.disputeAmount} (full amount)',
                          ),
                        ),
                        const SizedBox(height: 10),
                        _buildInfoItem(
                          t(
                            'payment_processing_time',
                            fallback:
                                'Payments will be processed and released to freelancer',
                          ),
                        ),
                        const SizedBox(height: 10),
                        _buildInfoItem(
                          t(
                            'escrow_release_info',
                            fallback:
                                'The amount will be released from the escrow balance',
                          ),
                        ),
                        const SizedBox(height: 10),
                        _buildInfoItem(
                          t(
                            'payment_final_info',
                            fallback:
                                'Once approved, the payment cannot be reversed',
                          ),
                        ),
                      ],
              ),

              const SizedBox(height: 20),

              // Dispute Amount Summary
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFDBEAFE)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isFreelancer
                          ? t(
                              'total_refund_amount',
                              fallback: 'Total Refund Amount:',
                            )
                          : t(
                              'total_approval_amount',
                              fallback: 'Total Approval Amount:',
                            ),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E40AF),
                      ),
                    ),
                    Text(
                      widget.disputeAmount,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF1E40AF),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton(
                        onPressed: _isLoading
                            ? null
                            : () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          side: const BorderSide(
                            color: Color.fromARGB(255, 66, 75, 91),
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          t('cancel', fallback: 'Cancel'),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF374151),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _sendRefund,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          elevation: 0,
                          shadowColor: AppColors.primary.withValues(alpha: 0.2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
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
                                isFreelancer
                                    ? t(
                                        'confirm_refund',
                                        fallback: 'Confirm Refund',
                                      )
                                    : t(
                                        'approve_payment',
                                        fallback: 'Approve Payment',
                                      ),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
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
        const Icon(
          Icons.info_outline_rounded,
          size: 16,
          color: AppColors.primary,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.black54,
              fontWeight: FontWeight.w500,
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }
}
