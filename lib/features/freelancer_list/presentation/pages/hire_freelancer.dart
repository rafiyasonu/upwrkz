import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/widgets/buttons/full_width_button.dart';

import '../../../../core/widgets/buttons/two_action_button.dart';
import '../../../../core/widgets/textfields/onboarding_textfield.dart';
import '../../../../core/widgets/textfields/pill_description_field.dart';

class HireFreelancer extends StatefulWidget {
  final String projectId;
  final String projectTitle;
  const HireFreelancer({super.key,
    required this.projectId,
    required this.projectTitle,
  });

  @override
  State<HireFreelancer> createState() => _HireFreelancerState();
}

class _HireFreelancerState extends State<HireFreelancer> {
  bool depositFull = true;
  final TextEditingController totalAmountController = TextEditingController();
  final TextEditingController dueDateController = TextEditingController();
  final TextEditingController hourlyRateController = TextEditingController();
  final TextEditingController contractTitleController = TextEditingController();
  final TextEditingController weeklyLimitController = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  DateTime? selectedDueDate;
  bool isHourly = true;
  double hourlyRate = 50000;
  bool agreed = true;
  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date != null) {
      dueDateController.text =
      "${date.day}/${date.month}/${date.year}";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        elevation: 0,
        toolbarHeight: 40,
        backgroundColor: AppColors.backgroundColor,
        scrolledUnderElevation: 0,
        leading: const Icon(Icons.arrow_back, color: Colors.black),
        title: const Text(
          "Offer for Project Title",
          style: TextStyle(color: Colors.black87, fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsetsGeometry.fromSTEB(15, 10, 15, 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _profileCard(),
            const SizedBox(height: 15),

            OnboardingTextField(
              controller: contractTitleController,
              label: "Contract Title",
            ),
            const SizedBox(height: 15),

            _priceTypeToggle(),
            const SizedBox(height: 15),

            if (isHourly) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(15),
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
                    OnboardingTextField(
                      controller: hourlyRateController,
                      label: "Hourly Rate",
                    ),

                    const SizedBox(height: 15),

                    _infoBox(),

                    const SizedBox(height: 15),

                    OnboardingTextField(
                      controller: weeklyLimitController,
                      label: "Weekly Limit",
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 15),

            ] else ...[
              _fixedPriceSection(),
              const SizedBox(height: 15),
            ],

            PillDescriptionField(
              controller: descriptionController,
              hintText: "Write description here...",
            ),
            const SizedBox(height: 15),

            _uploadBox(),
            const SizedBox(height: 15),

            _termsCheckbox(),
            const SizedBox(height: 30),

            FullWidthButton(title: "Hire Ashram Pakhira",
                onTap: saveAndHire,
            )
          ],
        ),
      ),
    );
  }
  Future<void> saveAndHire() async {}

  Widget _profileCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 22,
            backgroundImage: NetworkImage(
              "https://i.pravatar.cc/150?img=3",
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Ashish Surname",
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    Row(
                      children: const [
                        Icon(Icons.star, color: Colors.orange, size: 16),
                        SizedBox(width: 4),
                        Text("4.0", style: TextStyle(fontSize: 12)),
                        Text(" (14)", style: TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
                Text(
                  "Sr. Mobile App Developer",
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _inputField(String hint, {int maxLines = 1}) {
    return TextField(
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: const Color(0xFFEAF3D8),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.green.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.green.shade300),
        ),
      ),
    );
  }

  Widget _priceTypeToggle() {
    return Row(
      children: [
        _toggleButton("Fixed Price", !isHourly, () {
          setState(() => isHourly = false);
        }),
        const SizedBox(width: 12),
        _toggleButton("Hourly Price", isHourly, () {
          setState(() => isHourly = true);
        }),
      ],
    );
  }

  Widget _toggleButton(String text, bool active, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: active ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: AppColors.primary),
          ),
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.primary),
                    color: active ? Colors.white : Colors.transparent,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  text,
                  style: TextStyle(
                    color: active ? Colors.white : AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  Widget _fixedPriceSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// TOTAL AMOUNT
          OnboardingTextField(
            controller: totalAmountController,
            label: "Total amount",
          ),

          const SizedBox(height: 15),

          /// DEPOSIT INTO ESCROW
          const Text(
            "Deposit into Escrow",
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 5),

          _escrowOption(
            title: "Deposit for the whole project",
            value: true,
          ),
          _escrowOption(
            title: "Deposit a lesser amount for first milestone",
            value: false,
          ),

          const SizedBox(height: 10),

          DateSelectField(
            controller: dobController,
            hint: "Select Date",
            onTap: () {
              _selectDate(context);
            },
          ),
        ],
      ),
    );
  }
  Widget _escrowOption({
    required String title,
    required bool value,
  }) {
    return GestureDetector(
      onTap: () => setState(() => depositFull = value),
      child: Row(
        children: [
          Radio<bool>(
            value: value,
            groupValue: depositFull,
            activeColor: AppColors.primary,
            onChanged: (v) => setState(() => depositFull = v!),
          ),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoBox() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: const [
          Icon(Icons.info_outline, size: 16),
          SizedBox(width: 4),
          Expanded(
            child: Text(
              "Ashish Per's profile rate is \$25.00 /hr",
              style: TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _uploadBox() {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.primary,
          style: BorderStyle.solid,
          width: 1.2,
        ),
      ),
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.upload_file, color: AppColors.primary,),
            SizedBox(width: 8),
            Text(
              "Upload Attachments",
              style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _termsCheckbox() {
    return Row(
      children: [
        Checkbox(
          value: agreed,
          activeColor: AppColors.primary,
          onChanged: (v) => setState(() => agreed = v!),
        ),
        Expanded(
          child: RichText(
            text: const TextSpan(
              style: TextStyle(color: Colors.black, fontSize: 13),
              children: [
                TextSpan(text: "I agree to the "),
                TextSpan(
                  text: "Terms of Service",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(text: ", including the "),
                TextSpan(
                  text: "User Agreement & Privacy Policy",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _submitButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        onPressed: () {},
        child: const Text(
          "Offer Now",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );

    if (pickedDate != null) {
      setState(() {
        selectedDueDate = pickedDate;

        // UI display only
        dobController.text = DateFormat('dd MMM yyyy').format(pickedDate);
      });
    }
  }
}
class DateSelectField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final VoidCallback onTap;

  const DateSelectField({
    super.key,
    required this.controller,
    required this.hint,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AbsorbPointer(
        child: TextField(
          controller: controller,
          style: const TextStyle(
            color: Colors.grey, // ✅ selected date text color
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              color: Colors.grey, // ✅ hint color
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: const BorderSide(color: Colors.black12),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: const BorderSide(color: Colors.black12),
            ),
            suffixIcon: const Icon(
              Icons.calendar_today,
              size: 18,
              color: Colors.grey, // ✅ icon color
            ),
          ),
        ),
      ),
    );
  }
}