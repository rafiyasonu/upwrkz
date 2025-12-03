import 'package:flutter/material.dart';
import 'package:upwrkz/features/profile/presentation/pages/profile.dart';
import 'package:upwrkz/features/profile_onboarding/presentation/pages/skills.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/widgets/buttons/full_width_button.dart';
import '../../../../core/widgets/textfields/my_text_field.dart';
import '../../../../core/widgets/textfields/onboarding_textfield.dart';

import 'package:intl/intl.dart';

import '../../../profile/presentation/pages/edit_profile.dart';


class PersonalDetails extends StatefulWidget {
  PersonalDetails({super.key});

  @override
  State<PersonalDetails> createState() => _PersonalDetailsState();
}

class _PersonalDetailsState extends State<PersonalDetails> {
  final TextEditingController addressController = TextEditingController();
  final TextEditingController pincodeController = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  final TextEditingController hoursController = TextEditingController();

  List<String> availableHours = [
    "10 hrs/week",
    "20 hrs/week",
    "30 hrs/week",
    "40 hrs/week",
    "More than 40 hrs"
  ];



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context); // ← Go back
                  },
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        6,
                        0,
                        0,
                        0,
                      ),
                      child: Icon(
                        Icons.arrow_back_ios,
                        size: 20, // optional: reduce size so it fits nicely
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            // Title
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(0, 10, 0, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Text(
                      "1",
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(0, 5, 0, 0),
                    child: const Text(
                      "/",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(0, 10, 0, 0),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Text(
                        "4",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 5),

            // Section Title
            Center(
              child: const Text(
                "Add your Education",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Profile Photo + Upload
            Center(
              child: Column(
                children: [
                  Stack(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(2), // space for border thickness
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.green, // border color
                            width: 1.5,            // border width
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 55,
                          backgroundColor: Colors.grey.shade300,
                          child: const Icon(
                            Icons.person,
                            size: 55,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                      Positioned(
                        right: 5,
                        bottom: 5,
                        child: CircleAvatar(
                          radius: 18,
                          backgroundColor: Colors.white,
                          child: const Icon(Icons.camera_alt, color: AppColors.primary, size: 20),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 16),
                    ),
                    onPressed: () {},
                    child: const Text(
                      "+ Upload Photo",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                  )
                ],
              ),
            ),

            const SizedBox(height: 20),
            const Text("Address"),

            const SizedBox(height: 10),
            OnboardingTextField(
              controller: addressController,
              label: "Street Address",
            ),

            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(child: customDropdown("Select State")),
                const SizedBox(width: 14),
                Expanded(child: customDropdown("Select City")),
              ],
            ),

            const SizedBox(height: 15),
            OnboardingTextField(
            controller: pincodeController,
            label: "Pin Code",
          ),

            const SizedBox(height: 15),
            const Text("Date of Birth"),

            const SizedBox(height: 10),
            GestureDetector(
              onTap: () async {
                DateTime? pickedDate = await showDatePicker(
                  context: context,
                  initialDate: DateTime(2000),
                  firstDate: DateTime(1950),
                  lastDate: DateTime.now(),
                );

                if (pickedDate != null) {
                  setState(() {
                    dobController.text =
                    "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";
                  });
                }
              },
              child: AbsorbPointer(
                child: OnboardingTextField(
                  controller: dobController,
                  label: "Date of Birth",
                ),
              ),
            ),


            const SizedBox(height: 15),
            const Text("Language"),

            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: customDropdown("Select")),
                const SizedBox(width: 14),
                Expanded(child: customDropdown("Level")),
              ],
            ),

            const SizedBox(height: 15),
            const Text("Hourly Rate"),
            const SizedBox(height: 10),
            OnboardingTextField(
              controller: addressController,
              label: "Amount",
            ),

            const SizedBox(height: 15),
            const Text("Availability Per Week"),

            const SizedBox(height: 10),
            GestureDetector(
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
                  ),
                  builder: (context) {
                    return Container(
                      padding: const EdgeInsets.all(20),
                      height: 250,
                      child: ListView.builder(
                        itemCount: availableHours.length,
                        itemBuilder: (context, index) {
                          return ListTile(
                            title: Text(availableHours[index]),
                            onTap: () {
                              setState(() {
                                hoursController.text = availableHours[index];
                              });
                              Navigator.pop(context);
                            },
                          );
                        },
                      ),
                    );
                  },
                );
              },
              child: AbsorbPointer(
                child: OnboardingTextField(
                  controller: hoursController,
                  label: "Select Hours",
                  suffixIcon: Icons.keyboard_arrow_down,
                ),
              ),
            ),

            const SizedBox(height: 30),

            // Submit Button
            FullWidthButton(
              title: "Submit Profile",
              onTap: () {
                // Handle navigation here
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => Profile(),
                    settings: const RouteSettings(name: '/profile'),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // Reusable Widget: Dropdown
  Widget customDropdown(String hint) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey, width: 1.5),
        borderRadius: BorderRadius.circular(30),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: null,
          hint: Text(hint),
          items: const [],
          onChanged: (value) {},
        ),
      ),
    );
  }
}

