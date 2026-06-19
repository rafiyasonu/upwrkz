import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:upwrkz/core/localization/t.dart';
import '../../../../Utils/date_formatter.dart';
import '../../../../core/constants/colors.dart';
import '../../data/models/offer_details_model.dart';
import '../../data/models/offer_model.dart';
import '../../services/offer_action_service.dart';
import '../../services/offer_details_service.dart';

class OfferDetails extends StatefulWidget {
  final OfferModel offer;
  const OfferDetails({super.key, required this.offer});

  @override
  State<OfferDetails> createState() => _OfferDetailsState();
}

class _OfferDetailsState extends State<OfferDetails> {
  OfferDetailsModel? offerDetails;
  bool isLoading = true;
  String? currentUserId;

  final OfferActionService _offerActionService = OfferActionService();

  bool get isPendingContract => offerDetails?.contractStatus == 0;

  User? get otherUser {
    if (offerDetails == null || currentUserId == null) return null;

    if (currentUserId == offerDetails!.owner?.id) {
      return offerDetails!.contractor;
    } else if (currentUserId == offerDetails!.contractor?.id) {
      return offerDetails!.owner;
    }
    return null;
  }

  bool get canAcceptReject {
    if (offerDetails == null || currentUserId == null) return false;

    return isPendingContract && currentUserId == offerDetails!.contractor?.id;
  }

  @override
  void initState() {
    super.initState();
    _loadCurrentUserId();
  }

  Future<void> _loadCurrentUserId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final memberId = prefs.getString("member_id");

      setState(() {
        currentUserId = memberId;
      });

      await _loadOfferDetails();
    } catch (e) {
      print("Error loading user ID: $e");
      await _loadOfferDetails();
    }
  }

  Future<void> _loadOfferDetails() async {
    final data = await OfferDetailsService().fetchOfferDetails(
      contractId: widget.offer.offerId,
    );

    setState(() {
      offerDetails = data;
      isLoading = false;
    });
  }

  Future<void> _openAttachment(String url) async {
    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(t('invalid_file_url', fallback: "Invalid file URL")),
        ),
      );
      return;
    }

    final Uri uri = Uri.parse(url);

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t('could_not_open_file', fallback: "Could not open file"),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF6F4F1),
      body: SafeArea(
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Colors.green),
              )
            : offerDetails == null
            ? Center(
                child: Text(
                  t(
                    'failed_to_load_offer_details',
                    fallback: "Failed to load offer details",
                  ),
                ),
              )
            : _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 10, 15, 0),
      child: Column(
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: const Icon(
                  Icons.arrow_back,
                  size: 24,
                  color: Colors.black,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  offerDetails!.projectTitle,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w600,
                  ),
                  softWrap: true,
                  overflow: TextOverflow.visible,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _detailsCard(),
                  const SizedBox(height: 15),

                  if (offerDetails!.isHourly &&
                      offerDetails!.maxHourLimit != "0.00" &&
                      offerDetails!.maxHourLimit.isNotEmpty)
                    _termCard(),

                  const SizedBox(height: 15),

                  if (offerDetails!.milestones.isNotEmpty) _milestoneCard(),

                  const SizedBox(height: 15),

                  _profileCard(),

                  const SizedBox(height: 15),

                  if (offerDetails!.attachments.isNotEmpty) _attachmentsCard(),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailsCard() {
    return _whiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t('offer_details', fallback: "Offer Details"),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          Text(offerDetails!.contractDetails, softWrap: true),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t('amount', fallback: "Amount"),
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "\$${offerDetails!.contractAmount}",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    t('type', fallback: "Type"),
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    child: Text(
                      offerDetails!.isHourly
                          ? t('hourly', fallback: "Hourly")
                          : t('fixed', fallback: "Fixed"),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: offerDetails!.isHourly
                            ? Colors.orange
                            : Colors.green,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (canAcceptReject) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(50),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: _handleRejectOffer,
                    child: Text(
                      t('reject_offer', fallback: "Reject Offer"),
                      style: const TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(50),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: _handleAcceptOffer,
                    child: Text(
                      t('accept_offer', fallback: "Accept Offer"),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _termCard() {
    return _whiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t('terms', fallback: "Terms"),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          _termRow(
            t('hourly_rate', fallback: "Hourly Rate"),
            "\$${offerDetails!.contractAmount} /hr",
          ),
          _termRow(
            t('max_limitt', fallback: "Max Limit"),
            "${offerDetails!.maxHourLimit} ${t('hr_per_week', fallback: "hr/week")}",
          ),
          _termRow(
            t('allow_manual_hour', fallback: "Allow Manual Hour"),
            offerDetails!.allowManualHour == 1
                ? t('yes', fallback: "Yes")
                : t('no', fallback: "No"),
          ),
        ],
      ),
    );
  }

  Widget _termRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              "$title: ",
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(flex: 3, child: Text(value)),
        ],
      ),
    );
  }

  Widget _milestoneCard() {
    return _whiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t(
              'milestones',
              fallback:
                  "Milestones (${offerDetails!.milestones.length.toString().padLeft(2, '0')})",
            ),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          ...offerDetails!.milestones.asMap().entries.map((e) {
            final m = e.value;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xffEDF6E5),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.green.shade100),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${e.key + 1}. ${m.title}",
                          style: const TextStyle(fontWeight: FontWeight.w600),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "${t('budget', fallback: "Budget")}: \$${m.amount}",
                          style: const TextStyle(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      "${t('due', fallback: "Due")}: ${DateFormatter.formatDateTime(m.dueDate)}",
                      style: const TextStyle(fontSize: 12),
                      textAlign: TextAlign.right,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // ================= UPDATED PROFILE CARD WITH DYNAMIC AVATAR =================

  Widget _profileCard() {
    final user = otherUser;
    final userType = currentUserId == offerDetails!.owner?.id
        ? t('freelancer', fallback: "Freelancer")
        : t('client', fallback: "Client");

    return _whiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "${t('aboutt', fallback: "About")} ${currentUserId == offerDetails!.owner?.id ? t('freelancerr', fallback: "Freelancer") : t('clientt', fallback: "Client")}",
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              // Dynamic avatar with fallback
              ClipRRect(
                borderRadius: BorderRadius.circular(30),
                child: _buildProfileAvatar(user),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.name ?? t('unknown_user', fallback: "Unknown User"),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user?.heading ?? userType,
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 14,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.orange, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          "${user?.avgRating ?? "0.0"} ${t('rating', fallback: "Rating")}",
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Helper method to build profile avatar with fallback
  Widget _buildProfileAvatar(User? user) {
    // Check if logo exists and is not empty
    final avatarUrl = offerDetails?.logo ?? user?.avatar;

    if (avatarUrl != null && avatarUrl.isNotEmpty) {
      // Try to load network image
      return Image.network(
        avatarUrl,
        width: 60,
        height: 60,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          // Fallback to static asset if network image fails
          return Image.asset(
            "assets/images/profileimg.png",
            width: 60,
            height: 60,
            fit: BoxFit.cover,
          );
        },
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            width: 60,
            height: 60,
            color: Colors.grey.shade200,
            child: const Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.green,
                ),
              ),
            ),
          );
        },
      );
    } else {
      // Fallback to static asset if no avatar URL
      return Image.asset(
        "assets/images/profileimg.png",
        width: 60,
        height: 60,
        fit: BoxFit.cover,
      );
    }
  }

  Widget _attachmentsCard() {
    return _whiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t('attachments', fallback: "Attachments"),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: offerDetails!.attachments.map((attachment) {
              return GestureDetector(
                onTap: () {
                  _openAttachment(attachment.url);
                },
                child: Container(
                  width: 100,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade300),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.backgroundColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.insert_drive_file,
                          color: Colors.grey,
                          size: 24,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _getFileExtension(attachment.name).toUpperCase(),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _getFileName(attachment.name),
                        style: const TextStyle(
                          fontSize: 10,
                          overflow: TextOverflow.ellipsis,
                        ),
                        maxLines: 1,
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  String _getFileName(String fullName) {
    final name = fullName.split('/').last;
    if (name.length > 15) {
      return '${name.substring(0, 12)}...';
    }
    return name;
  }

  String _getFileExtension(String fileName) {
    final parts = fileName.split('.');
    return parts.length > 1 ? parts.last : 'file';
  }

  Widget _whiteCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  Future<void> _handleAcceptOffer() async {
    final success = await _offerActionService.acceptOffer(
      offerId: widget.offer.offerId,
    );

    if (success) {
      _showSuccessDialog(
        title: t('success', fallback: "Success!"),
        message: t(
          'offer_accepted_success',
          fallback: "Offer accepted successfully 🎉",
        ),
        icon: Icons.check_circle_outline_rounded,
        primaryColor: AppColors.primary,
        accentColor: const Color(0xFFE8F5E9),
      );
    } else {
      _showError(
        t('failed_to_accept_offer', fallback: "Failed to accept offer"),
      );
    }
  }

  Future<void> _handleRejectOffer() async {
    final success = await _offerActionService.rejectOffer(
      offerId: widget.offer.offerId,
    );

    if (success) {
      _showSuccessDialog(
        title: t('offer_rejected', fallback: "Offer Rejected"),
        message: t(
          'offer_rejected_success',
          fallback: "Offer rejected successfully",
        ),
        icon: Icons.info_outline_rounded,
        primaryColor: Colors.red,
        accentColor: const Color(0xFFFFEBEE),
      );
    } else {
      _showError(
        t('failed_to_reject_offer', fallback: "Failed to reject offer"),
      );
    }
  }

  void _showSuccessDialog({
    required String title,
    required String message,
    required IconData icon,
    required Color primaryColor,
    required Color accentColor,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        elevation: 0,
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.rectangle,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 20.0,
                offset: const Offset(0.0, 10.0),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: accentColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: primaryColor, size: 40),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                message,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    elevation: 0,
                  ),
                  onPressed: () {
                    Navigator.pop(context); // close dialog
                    Navigator.pop(context, true); // send result back
                  },
                  child: Text(
                    t('ok', fallback: "OK"),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }
}
