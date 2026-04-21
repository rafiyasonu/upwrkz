import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:upwrkz/core/localization/t.dart';
import '../../../../Utils/date_formatter.dart';
import '../../services/offer_detail_employer_servuces.dart';
import '../../data/models/offer_detail_employer_model.dart';

class OfferDetailEmployer extends StatefulWidget {
  final String contractId;

  const OfferDetailEmployer({
    super.key,
    required this.contractId,
  });

  @override
  State<OfferDetailEmployer> createState() => _OfferDetailEmployerState();
}

class _OfferDetailEmployerState extends State<OfferDetailEmployer> {
  OfferDetailEmployerModel? offerDetails;
  bool isLoading = true;

  bool get isPendingContract => offerDetails?.contractStatus == 0;

  @override
  void initState() {
    super.initState();
    _loadOfferDetails();
  }

  Future<void> _loadOfferDetails() async {
    final service = OfferDetailEmployerServices();

    final data = await service.fetchOfferDetails(
      contractId: widget.contractId,
    );

    setState(() {
      offerDetails = data;
      isLoading = false;
    });
  }

  Future<void> _openAttachment(String url) async {
    final Uri uri = Uri.parse(url);

    if (!await launchUrl(
      uri,
      mode: LaunchMode.externalApplication, // opens in browser
    )) {
      throw 'Could not launch $url';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF6F4F1),
      body: SafeArea(
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : offerDetails == null
            ? Center(child: Text(t('failed_to_load_offer_details', fallback: "Failed to load offer details")))
            : _buildContent(),
      ),
    );
  }

  // ================= MAIN CONTENT =================

  Widget _buildContent() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 5, 15, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              /// Back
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

              /// Title
              Text(
                offerDetails!.projectTitle,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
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

                  // Milestones before profile
                  if (offerDetails!.milestones.isNotEmpty) _milestoneCard(),
                  if (offerDetails!.milestones.isNotEmpty)
                    const SizedBox(height: 15),

                  // Profile card after milestones
                  _profileCard(),
                  const SizedBox(height: 15),

                  // Attachments
                  if (offerDetails!.attachments.isNotEmpty) _attachmentCard(),
                  if (offerDetails!.attachments.isNotEmpty)
                    const SizedBox(height: 15),

                  // Terms
                  _termCard(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= OPTIMIZED DETAILS CARD =================

  Widget _detailsCard() {
    return _card(
      title: t('offer_details', fallback: "Offer Details"),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Description
          if (offerDetails!.contractDetails.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                const SizedBox(height: 8),
                Text(
                  offerDetails!.contractDetails,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),

          // Contract Info Grid
          Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Contract Type & Amount
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _infoItem(
                      title: t('contract_type', fallback: "Contract Type"),
                      value: offerDetails!.isHourly ? t('hourly', fallback: "Hourly") : t('fixed_price', fallback: "Fixed Price"),
                      valueColor:
                      offerDetails!.isHourly ? Colors.orange : Colors.green,
                    ),
                    _infoItem(
                      title: t('amount', fallback: "Amount"),
                      value: "\$${offerDetails!.contractAmount}",
                      valueColor: Colors.green,
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Contract Status & Date
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _infoItem(
                      title: t('status', fallback: "Status"),
                      value: _getStatusText(offerDetails!.contractStatus),
                      valueColor: _getStatusColor(offerDetails!.contractStatus),
                    ),
                    _infoItem(
                      title: t('date', fallback: "Date"),
                      value: DateFormatter.formatDateTime(
                          offerDetails!.contractDate),
                      valueColor: Colors.black54,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoItem({
    required String title,
    required String value,
    Color valueColor = Colors.black87,
  }) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: valueColor,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ],
      ),
    );
  }

  // ================= MILESTONES =================

  Widget _milestoneCard() {
    return _card(
      title: t('milestones', fallback: "Milestones (${offerDetails!.milestones.length})"),
      child: Column(
        children: offerDetails!.milestones.asMap().entries.map((entry) {
          final index = entry.key;
          final milestone = entry.value;
          return Container(
            margin: EdgeInsets.only(bottom: index == offerDetails!.milestones.length - 1 ? 0 : 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green.shade100),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    "${index + 1}",
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.green,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        milestone.title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              "${t('budget', fallback: "Budget")}: \$${milestone.amount}",
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.black54,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              "${t('due', fallback: "Due")}: ${DateFormatter.formatDateTime(milestone.dueDate)}",
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.black54,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  // ================= PROFILE CARD (DYNAMIC WITH AVATAR) =================

  Widget _profileCard() {
    return _card(
      title: t('freelancer_profile', fallback: "Freelancer Profile"),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Dynamic avatar with fallback
          ClipRRect(
            borderRadius: BorderRadius.circular(40),
            child: _buildProfileAvatar(),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        offerDetails?.contractorName ?? t('freelancer_name', fallback: "Freelancer Name"),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Image.asset(
                      "assets/images/flag.png",
                      width: 20,
                      height: 20,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  offerDetails?.contractorHeading ?? t('professional', fallback: "Professional"),
                  style: const TextStyle(color: Colors.black54, fontSize: 14),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.orange, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      (offerDetails?.contractorAvgRating ?? 0).toString(),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        "${offerDetails?.contractorAvgRating ?? "0"} ${t('reviews', fallback: "Reviews")}",
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (isPendingContract)
                  Row(
                    children: [
                      const SizedBox(width: 8),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper method to build profile avatar with fallback
  Widget _buildProfileAvatar() {
    // Check if contractorAvatar exists and is not empty
    final avatarUrl = offerDetails?.contractorAvatar;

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
                child: CircularProgressIndicator(strokeWidth: 2),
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

  // ================= ATTACHMENTS =================

  Widget _attachmentCard() {
    return _card(
      title: t('attachments', fallback: "Attachments (${offerDetails!.attachments.length})"),
      child: Column(
        children: offerDetails!.attachments.map((attachment) {
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              children: [
                Icon(
                  _getFileIcon(attachment.name),
                  color: _getFileColor(attachment.name),
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    attachment.name,
                    style: const TextStyle(fontSize: 14),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.download, size: 20, color: Colors.green,),
                  onPressed: () {
                    _openAttachment(attachment.url);
                  },
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  // ================= TERMS =================

  Widget _termCard() {
    if (offerDetails!.allowManualHour == 0 ||
        offerDetails!.maxHourLimit <= 0) {
      return const SizedBox.shrink();
    }

    return _card(
      title: t('terms_conditions', fallback: "Terms & Conditions"),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _termRow(
            title: t('hourly_rate', fallback: "Hourly Rate"),
            value: "\$${offerDetails!.contractAmount}/hr",
          ),
          const SizedBox(height: 8),
          _termRow(
            title: t('max_weekly_limit', fallback: "Max Weekly Limit"),
            value: "${offerDetails!.maxHourLimit} ${t('hours_per_week', fallback: "hours/week")}",
          ),
          const SizedBox(height: 8),
          _termRow(
            title: t('manual_hours', fallback: "Manual Hours"),
            value: offerDetails!.allowManualHour == 1 ? t('allowed', fallback: "Allowed") : t('not_allowed', fallback: "Not Allowed"),
          ),
        ],
      ),
    );
  }

  Widget _termRow({required String title, required String value}) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Text(
            "$title:",
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black54,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
      ],
    );
  }

  // ================= CARD =================

  Widget _card({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  // ================= HELPERS =================

  String _getStatusText(int status) {
    switch (status) {
      case 0:
        return t('pending', fallback: "Pending");
      case 1:
        return t('approved', fallback: "Approved");
      case 2:
        return t('rejected', fallback: "Rejected");
      default:
        return t('unknown', fallback: "Unknown");
    }
  }

  Color _getStatusColor(int status) {
    switch (status) {
      case 0:
        return Colors.orange;
      case 1:
        return Colors.green;
      case 2:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getFileIcon(String fileName) {
    final ext = fileName.toLowerCase().split('.').last;
    if (ext.contains('pdf')) return Icons.picture_as_pdf;
    if (ext.contains('doc') || ext.contains('docx')) return Icons.description;
    if (ext.contains('xls') || ext.contains('xlsx')) return Icons.table_chart;
    if (ext.contains('png') || ext.contains('jpg') || ext.contains('jpeg')) {
      return Icons.image;
    }
    if (ext.contains('zip') || ext.contains('rar')) return Icons.archive;
    return Icons.insert_drive_file;
  }

  Color _getFileColor(String fileName) {
    final ext = fileName.toLowerCase().split('.').last;
    if (ext.contains('pdf')) return Colors.red;
    if (ext.contains('doc') || ext.contains('docx')) return Colors.blue;
    if (ext.contains('xls') || ext.contains('xlsx')) return Colors.green;
    if (ext.contains('png') || ext.contains('jpg') || ext.contains('jpeg')) {
      return Colors.purple;
    }
    if (ext.contains('zip') || ext.contains('rar')) return Colors.orange;
    return Colors.grey;
  }
}