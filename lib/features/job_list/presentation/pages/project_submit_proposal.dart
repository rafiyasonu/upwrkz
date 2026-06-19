import 'package:flutter/material.dart';
import 'package:upwrkz/Utils/sidebar_state.dart';
import 'package:upwrkz/core/localization/t.dart';
import 'package:upwrkz/core/widgets/textfields/pill_dropdown_field.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/routes/smooth_route.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/popups/success.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';

class SubmitProposal extends StatefulWidget {
  const SubmitProposal({super.key, String? projectId});

  @override
  State<SubmitProposal> createState() => _SubmitProposalState();
}

class _SubmitProposalState extends State<SubmitProposal> {
  String? paymentType = t('by_milestone', fallback: "By milestone");

  final navItems = buildNavItems();
  bool hasSubmittedProposal =
      false; // <= change this based on API or user action
  String? jobType = t('by_project', fallback: "By Project");
  final List<String> jobTypes = [
    t('by_milestone', fallback: "By Milestone"),
    t('by_project', fallback: "By Project"),
  ];
  DateTime? dueDate;

  String? selectedTimeline = t('select_timeline', fallback: "Select Timeline");

  final List<String> timeline = [
    t('select_timeline', fallback: "Select Timeline"),
    t('one_week', fallback: "1 Week"),
    t('two_week', fallback: "2 Week"),
    t('three_week', fallback: "3 Week"),
    t('four_week', fallback: "4 Week"),
  ];

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.white,
      drawer: const Sidebar(),
      body: Column(
        children: [
          // --- REUSABLE HEADER ---
          AppHeader(
            onMenuTap: () {
              Navigator.push(context, slideLeftToRightRoute(const Sidebar()));
            },
            onNotificationTap: () {
              Navigator.push(context, smoothRoute(const NotificationScreen()));
            },
            onLanguageTap: () {
              // Open language selection popup
            },
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsetsGeometry.fromSTEB(15, 25, 15, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  cardContainer(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        titleText(t('payment_type', fallback: "Payment type")),
                        const SizedBox(height: 8),
                        PillDropdownField(
                          value: jobType,
                          options: jobTypes,
                          onChanged: (v) => setState(() => jobType = v),
                        ),
                        const SizedBox(height: 15),
                        projectPricing(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  /// PROJECT TIMELINE BLOCK
                  cardContainer(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        titleText(
                          t('project_timeline', fallback: "Project timeline"),
                        ),
                        const SizedBox(height: 8),
                        PillDropdownField(
                          value: selectedTimeline,
                          options: timeline,
                          onChanged: (value) {
                            setState(() => selectedTimeline = value);
                          },
                        ),
                        const SizedBox(height: 15),
                        titleText(t('cover_letter', fallback: "Cover Letter")),
                        const SizedBox(height: 8),
                        inputBox(height: 120, hint: ""),
                        const SizedBox(height: 15),
                        titleText(t('attachment', fallback: "Attachment")),
                        const SizedBox(height: 8),
                        fileUploadBox(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        height: 65,
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            // SAVE JOB BUTTON
            Expanded(
              child: Container(
                alignment: Alignment.center,
                child: Text(
                  t('save_job', fallback: "Save Job"),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: Colors.green,
                  ),
                ),
              ),
            ),

            // SEND / REVISED PROPOSAL BUTTON
            Expanded(
              child: GestureDetector(
                onTap: () {
                  SuccessDialog.show(
                    context,
                    title: t(
                      'project_submitted_successfully',
                      fallback: "Project Submitted Successfully",
                    ),
                  ); // <-- Works perfect  // <-- Works perfect
                },
                child: Container(
                  alignment: Alignment.center,
                  color: Colors.green,
                  child: Text(
                    t('submit_proposal', fallback: "Submit Proposal"),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ------------------ UI COMPONENTS -----------------------

  Widget cardContainer({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: child,
    );
  }

  Widget titleText(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      ),
    );
  }

  Widget dropDown({
    required String? value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton(
          value: value,
          icon: const Icon(Icons.keyboard_arrow_down_rounded),
          items: items
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget inputBox({double height = 52, required String hint}) {
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.black12),
      ),
      child: TextField(
        maxLines: null,
        expands: height > 60,
        decoration: InputDecoration(hintText: hint, border: InputBorder.none),
      ),
    );
  }

  Widget smallInput({required String hint}) {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.black12),
      ),
      child: TextField(
        decoration: InputDecoration(hintText: hint, border: InputBorder.none),
      ),
    );
  }

  Widget projectPricing() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                t('bid_price', fallback: "Bid price"),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Text(
                "\$10.0",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            t(
              'bid_price_description',
              fallback:
                  "This includes all milestones, and is the amount your client will see",
            ),
            style: const TextStyle(color: Colors.black54),
          ),
          const Divider(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                t('service_fee', fallback: "10% Service fee"),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Text(
                "\$2.0",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const Divider(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                t('earnings', fallback: "Earnings"),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Text(
                "\$12.0",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            t(
              'estimated_payment',
              fallback: "Your estimated payment, after service fees",
            ),
            style: const TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget fileUploadBox() {
    return Container(
      height: 120,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black45, style: BorderStyle.solid),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.cloud_upload, size: 40, color: Colors.green),
          const SizedBox(height: 8),
          Text(t('project_attachment', fallback: "Project Attachment")),
          const SizedBox(height: 4),
          Text(
            t('upload_file', fallback: "Upload File"),
            style: const TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }
}
