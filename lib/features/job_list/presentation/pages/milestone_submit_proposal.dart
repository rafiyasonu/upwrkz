import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:upwrkz/core/widgets/textfields/pill_dropdown_field.dart';
import 'package:upwrkz/features/job_list/presentation/pages/project_submit_proposal.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/popups/success.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';

class SendProposal extends StatefulWidget {
  final String? projectId;
  final bool? isHourly;

  const SendProposal({
    super.key,
    required this.projectId,
    required this.isHourly,
  });

  @override
  State<SendProposal> createState() => _SendProposalState();
}

class _SendProposalState extends State<SendProposal> {
  String? paymentType = "By milestone";

  final navItems = buildNavItems();
  bool hasSubmittedProposal = false;   // <= change this based on API or user action
  String? jobType = "By Milestone";
  final List<String> jobTypes = [
    "By Milestone",
    "By Project",
  ];
  DateTime? dueDate;

  String? selectedTimeline = "Select Timeline";

  final List<String> timeline = [
    "Select Timeline",
    "1 Week",
    "2 Week",
    "3 Week",
    "4 Week",
  ];

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.white,
      drawer: const Sidebar(),
      body: Column(
        children: [          // --- REUSABLE HEADER ---
          AppHeader(
            onMenuTap: () {
              _scaffoldKey.currentState!.openDrawer(); // <<< OPEN SIDEBAR
            },
            onNotificationTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const NotificationScreen(),
                ),
              );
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
                        titleText("Payment type"),
                        const SizedBox(height: 8),
                        PillDropdownField(
                          value: jobType,
                          options: jobTypes,
                          onChanged: (v) => setState(() => jobType = v),
                        ),
                        const SizedBox(height: 15),
                        titleText("Add milestones"),
                        const SizedBox(height: 8),
                        inputBox(height: 100, hint: "Description"),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Expanded(
                                child: GestureDetector(
                                  onTap: () async {
                                    final DateTime? picked = await showDatePicker(
                                      context: context,
                                      initialDate: DateTime.now(),
                                      firstDate: DateTime(2020),
                                      lastDate: DateTime(2035),
                                    );

                                    if (picked != null) {
                                      setState(() => dueDate = picked);
                                    }
                                  },
                                  child: Container(
                                    height: 52,
                                    padding: const EdgeInsets.symmetric(horizontal: 14),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(30),
                                      border: Border.all(color: Colors.black12),
                                    ),
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      dueDate == null
                                          ? "Due date"                                   // Default text
                                          : "${dueDate!.day}/${dueDate!.month}/${dueDate!.year}",  // Selected date
                                      style: const TextStyle(fontSize: 16, color: Colors.black87),
                                    ),
                                  ),
                                ),
                              ),

                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: smallInput(hint: "Amount"),
                            )
                          ],
                        ),
                        const SizedBox(height: 15),
                        Container(
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.primary, width: 1.6),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Text(
                            "+Add More",
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.green,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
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
                        titleText("Project timeline"),
                        const SizedBox(height: 8),
                        PillDropdownField(
                          value: selectedTimeline,
                          options: timeline,
                          onChanged: (value) {
                            setState(() => selectedTimeline = value);
                          },
                        ),
                        const SizedBox(height: 15),
                        titleText("Cover Letter"),
                        const SizedBox(height: 8),
                        inputBox(height: 120, hint: ""),
                        const SizedBox(height: 15),
                        titleText("Attachment"),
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
                color: Colors.black12, blurRadius: 6, offset: Offset(0, -2)),
          ],
        ),
        child: Row(
          children: [
            // SAVE JOB BUTTON
            Expanded(
              child: Container(
                alignment: Alignment.center,
                child: const Text(
                  "Save Job",
                  style: TextStyle(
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
              title: "Project Submitted Successfully",
            );// <-- Works perfect
          },
          child: Container(
            alignment: Alignment.center,
            color: Colors.green,
            child: const Text(
              "Submit Proposal",
              style: TextStyle(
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
        decoration: InputDecoration(
          hintText: hint,
          border: InputBorder.none,
        ),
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
        decoration: InputDecoration(
          hintText: hint,
          border: InputBorder.none,
        ),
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
        children: const [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Project price", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              Text("\$10.0", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ],
          ),
          SizedBox(height: 5),
          Text(
            "This includes all milestones, and is the amount your client will see",
            style: TextStyle(color: Colors.black54),
          ),
          Divider(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("10% Service fee", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              Text("\$2.0", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ],
          ),
          Divider(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Earnings", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              Text("\$12.0", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ],
          ),
          SizedBox(height: 5),
          Text(
            "Your estimated payment, after service fees",
            style: TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget fileUploadBox() {
    return DottedBorder(
      color: Colors.black45,
      strokeWidth: 1.2,
      dashPattern: [6, 4], // 6 = dash length, 4 = gap
      borderType: BorderType.RRect,
      radius: const Radius.circular(14),
      child: Container(
        height: 120,
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.cloud_upload, size: 40, color: Colors.green),
            SizedBox(height: 8),
            Text("Project Attachment"),
            SizedBox(height: 4),
            Text("Upload File", style: TextStyle(color: Colors.black54)),
          ],
        ),
      ),
    );
  }

  Widget bottomButtons() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: const BoxDecoration(color: Colors.white),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFE8FAD9),
                borderRadius: BorderRadius.circular(40),
              ),
              child: const Text(
                "Back",
                style: TextStyle(color: Colors.green, fontSize: 18),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(40),
              ),
              child: const Text(
                "Submit Proposal",
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }
}