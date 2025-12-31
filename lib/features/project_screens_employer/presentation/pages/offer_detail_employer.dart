import 'package:flutter/material.dart';
import '../../../../Utils/date_formatter.dart';
import '../../../../core/constants/colors.dart';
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

  // ================= HEADER =================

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
              child: Icon(Icons.arrow_back_ios, size: 18),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            offerDetails!.projectTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  // ================= MAIN CONTENT =================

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
                  _profileCard(),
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

  // ================= PROFILE CARD =================

  Widget _profileCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(15, 15, 0, 0),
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
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(0, 15, 10, 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Text(
                            "Asim Patra",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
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
                      // if (isPendingContract)
                      //   GestureDetector(
                      //     onTapDown: (d) =>
                      //         _showStaticMenu(context, d.globalPosition),
                      //     child: const Icon(Icons.more_vert),
                      //   ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "Mobile App Developer",
                    style: TextStyle(color: Colors.black54, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= DETAILS =================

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
            offerDetails!.projectTitle,
            style: const TextStyle(
              color: Colors.green,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ================= MILESTONES =================

  Widget _milestoneCard() {
    if (offerDetails!.milestones.isEmpty) return const SizedBox();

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
                Text(m.title,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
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

  // ================= ATTACHMENTS =================

  Widget _attachmentCard() {
    if (offerDetails!.attachments.isEmpty) return const SizedBox();

    return _card(
      title: "Attachments",
      child: Column(
        children: offerDetails!.attachments.map((a) {
          return ListTile(
            leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
            title: Text(a.name),
          );
        }).toList(),
      ),
    );
  }

  // ================= TERMS =================

  Widget _termCard() {
    final double maxHour = offerDetails!.maxHourLimit;

    if (offerDetails!.allowManualHour == 0 || maxHour <= 0) {
      return const SizedBox.shrink();
    }

    return _card(
      title: "Term",
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Hourly Rate: \$${offerDetails!.contractAmount}/hr"),
          const SizedBox(height: 6),
          Text("Max Limit: ${offerDetails!.maxHourLimit} hr/week"),
          const SizedBox(height: 6),
          Text(
            "Allow Manual Hour: ${offerDetails!.allowManualHour == 1 ? "Yes" : "No"}",
          ),
        ],
      ),
    );
  }

  // ================= CARD =================

  Widget _card({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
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
          Text(title,
              style:
              const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  // ================= STATIC MENU =================

  void _showStaticMenu(BuildContext context, Offset position) {
    showMenu(
      context: context,
      position:
      RelativeRect.fromLTRB(position.dx, position.dy, 0, 0),
      items: const [
        PopupMenuItem(
          child: Text("Accept Offer"),
        ),
        PopupMenuItem(
          child: Text("Reject Offer"),
        ),
      ],
    );
  }
}