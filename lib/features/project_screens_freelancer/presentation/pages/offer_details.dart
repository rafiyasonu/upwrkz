import 'package:flutter/material.dart';

import '../../../../Utils/date_formatter.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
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
  int selectedIndex = 0; // if using bottom navigation
  final navItems = buildNavItems();

  OfferDetailsModel? offerDetails;
  bool isLoading = true;

  bool get isPendingContract =>
      offerDetails?.contractStatus == 0;

  final OfferActionService _offerActionService = OfferActionService();
  bool isActionLoading = false;

  @override
  void initState() {
    super.initState();
    _loadOfferDetails();
  }

  Future<void> _loadOfferDetails() async {
    final service = OfferDetailsService();

    final data = await service.fetchOfferDetails(
      contractId: widget.offer.offerId!,
    );

    setState(() {
      offerDetails = data;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,

      body: SafeArea(
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : offerDetails == null
            ? const Center(child: Text("Failed to load offer details"))
            : _buildContent(),
      ),
    );
  }

  /// ------------------ UI CARDS ------------------

  Widget _detailsCard() {
    return _card(
      title: "Details",
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            offerDetails!.contractDetails,
            style: const TextStyle(fontSize: 14, height: 1.5),
          ),
          const SizedBox(height: 12),
          Text(
            widget.offer.projectTitle ?? "",
            style: const TextStyle(
              color: Colors.green,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _milestoneCard() {
    return _card(
      title: "Milestones (${offerDetails!.milestones.length})",
      child: Column(
        children: offerDetails!.milestones.map((m) {
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  m.title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Text("Budget: \$${m.amount}"),
                Text("Due: ${DateFormatter.formatDateTime(m.dueDate)}"),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _attachmentCard() {
    if (offerDetails!.attachments.isEmpty) return const SizedBox();

    return _card(
      title: "Attachments",
      child: Column(
        children: offerDetails!.attachments.map((a) {
          return ListTile(
            leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
            title: Text(a.name),
            onTap: () {
              // open a.url
            },
          );
        }).toList(),
      ),
    );
  }

  Widget _card({
    required String title,
    required Widget child,
    Widget? trailing,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Divider(),
              const Spacer(),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 20, 15, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(),
          const SizedBox(height: 15),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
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
                        /// PROFILE IMAGE
                        Padding(
                          padding: const EdgeInsetsGeometry.fromSTEB(
                            15,
                            15,
                            0,
                            0,
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(40),
                            child: Image.asset(
                              "assets/images/profileimg.png",
                              width: 45,
                              height: 45,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),

                        const SizedBox(width: 12),

                        /// MAIN CONTENT
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              /// NAME + FLAG + STATUS BADGE
                              Padding(
                                padding: const EdgeInsetsGeometry.fromSTEB(
                                  0,
                                  15,
                                  10,
                                  0,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          "Rafiya Parween",
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.black87,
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

                                    /// MENU BUTTON
                                    if (isPendingContract)
                                      GestureDetector(
                                        onTapDown: (TapDownDetails details) {
                                          _showInvoiceMenu(context, details.globalPosition);
                                        },
                                        child: const Icon(
                                          Icons.more_vert,
                                          color: Colors.black54,
                                        ),
                                      ),
                                  ],
                                ),
                              ),

                              Padding(
                                padding: const EdgeInsetsGeometry.fromSTEB(
                                  0,
                                  0,
                                  10,
                                  0,
                                ),
                                child: Text(
                                  "Mobile App Developer",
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
                  const SizedBox(height: 15),
                  _detailsCard(),
                  const SizedBox(height: 15),
                  _milestoneCard(),
                  const SizedBox(height: 15),
                  _attachmentCard(),
                  const SizedBox(height: 15),
                  _termCard(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Padding(
              padding: EdgeInsetsDirectional.fromSTEB(7, 0, 0, 0),
              child: Icon(Icons.arrow_back_ios, size: 18, color: Colors.black),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            offerDetails?.projectTitle ?? "",
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            overflow: TextOverflow.ellipsis,
          ),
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
          value: "accept",
          child: Row(
            children: const [
              Icon(Icons.handshake_outlined, size: 20, color: Colors.black54),
              SizedBox(width: 6),
              Text(
                "Accept Offer",
                style: TextStyle(
                  color: Colors.black54,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        PopupMenuItem(
          value: "reject",
          child: Row(
            children: const [
              Icon(Icons.cancel_outlined, size: 20, color: Colors.black54),
              SizedBox(width: 6),
              Text(
                "Reject Offer",
                style: TextStyle(
                  color: Colors.black54,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    if (selected == null) return;

    if (selected == "accept") {
      _handleAcceptOffer();
    } else if (selected == "reject") {
      _handleRejectOffer();
    }
  }

  Future<void> _handleAcceptOffer() async {
    setState(() => isActionLoading = true);

    final success = await _offerActionService.acceptOffer(
      offerId: widget.offer.offerId!, // ⚠ make sure this exists
    );

    setState(() => isActionLoading = false);

    if (success) {
      _showSuccessDialog("Offer accepted successfully 🎉");
    } else {
      _showError("Failed to accept offer");
    }
  }

  Future<void> _handleRejectOffer() async {
    setState(() => isActionLoading = true);

    final success = await _offerActionService.rejectOffer(
      offerId: widget.offer.offerId!,
    );

    setState(() => isActionLoading = false);

    if (success) {
      _showSuccessDialog("Offer rejected successfully");
    } else {
      _showError("Failed to reject offer");
    }
  }

  void _showSuccessDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text("Success"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // close dialog
              Navigator.pop(context); // go back to list
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  Widget _termCard() {
    if (offerDetails?.allowManualHour == 0 ||
        offerDetails!.maxHourLimit.isEmpty || offerDetails!.maxHourLimit ==0) {
      return const SizedBox.shrink();
    } else {

    return _card(
      title: "Term",
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                "Hourly Rate:  ",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              Text("\$${widget.offer.contractAmount}/hr"),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              const Text(
                "Max Limit:  ",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              Text("${offerDetails!.maxHourLimit} hr/week"),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              const Text(
                "Allow Manual Hour:  ",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              Text(offerDetails!.allowManualHour == 1 ? "Yes" : "No"),
            ],
          ),
        ],
      ),
    );
    }
  }

}
