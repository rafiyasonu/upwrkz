import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:upwrkz/features/profile/presentation/pages/profile.dart';
import 'package:upwrkz/features/profile_onboarding/presentation/pages/skills.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/widgets/buttons/full_width_button.dart';
import '../../../../core/widgets/textfields/my_text_field.dart';
import '../../../../core/widgets/textfields/onboarding_dropdown_field.dart';
import '../../../../core/widgets/textfields/onboarding_half_dropdown.dart';
import '../../../../core/widgets/textfields/onboarding_textfield.dart';

import 'package:intl/intl.dart';

import '../../../profile/presentation/pages/edit_profile.dart';
import '../../../../Utils/auth_user.dart'; // REQUIRED for file upload



class PersonalDetails extends StatefulWidget {
  PersonalDetails({super.key});

  @override
  State<PersonalDetails> createState() => _PersonalDetailsState();
}

class _PersonalDetailsState extends State<PersonalDetails> {
  final TextEditingController addressController = TextEditingController();
  final TextEditingController pincodeController = TextEditingController();
  final TextEditingController dobController = TextEditingController();

  String? selectedHours;
  List<String> availableHours = [
    "10 hrs/week",
    "20 hrs/week",
    "30 hrs/week",
    "40 hrs/week",
    "More than 40 hrs"
  ];

  // IMAGE PICK + UPLOAD
  File? pickedImage;
  String? uploadedImageUrl; // server full_path
  bool isUploading = false;

  final ImagePicker picker = ImagePicker();


  // Pick Image from Gallery
  Future<void> pickFromGallery() async {
    final XFile? img = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (img != null) {
      setState(() {
        pickedImage = File(img.path);
      });
    }
  }

  // Pick Image from Camera
  Future<void> pickFromCamera() async {
    final XFile? img = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
    );

    if (img != null) {
      setState(() {
        pickedImage = File(img.path);
      });
    }
  }

  // Bottom Sheet for choosing option
  Future<void> showImagePickerOptions() async {
    return showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo),
              title: const Text("Choose from Gallery"),
              onTap: () async {
                Navigator.pop(context);
                await pickFromGallery();
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text("Take a Photo"),
              onTap: () async {
                Navigator.pop(context);
                await pickFromCamera();
              },
            ),
          ],
        ),
      ),
    );
  }




  // Upload Image using your AuthUser CLASS
  Future<void> uploadImage() async {
    if (pickedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please choose an image first")),
      );
      return;
    }

    setState(() {
      isUploading = true;
    });

    try {
      final data = {
        "from": "postjob",
        "fileinput[]": pickedImage!,
      };

      final AuthUser auth = AuthUser();

      final response = await auth.callApi(
        method: "CUSTOM_POST",
        api: "/upload_attachment",
        data: data,
      );

      print("UPLOAD RESPONSE => ${jsonEncode(response)}");

      if (response != null && response["status"] == 1) {
        final list = response["response"]["data"];
        final fullPath = list[0]["full_path"];

        setState(() {
          uploadedImageUrl = fullPath;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Photo uploaded successfully")),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response["message"] ?? "Upload failed")),
        );
      }
    } catch (e) {
      print("UPLOAD ERROR => $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error uploading photo")),
      );
    }

    setState(() {
      isUploading = false;
    });
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Back Button
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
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
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(6, 0, 0, 0),
                      child: Icon(Icons.arrow_back_ios, size: 18, color: Colors.black),
                    ),
                  ),
                ),
              ],
            ),

            // Top Step Indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Text(
                    "1",
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 8),
                const Text("/", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Text("4", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),

            const SizedBox(height: 20),
            const Center(
              child: Text(
                "Add basic details",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
            ),

            const SizedBox(height: 20),

            // -----------------------------------------------------
            //               PROFILE PHOTO SECTION (UPDATED)
            // -----------------------------------------------------
            Center(
              child: Column(
                children: [
                  Stack(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.green, width: 1.5),
                        ),
                        child: CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.grey.shade300,
                          backgroundImage: uploadedImageUrl != null
                              ? NetworkImage(uploadedImageUrl!)
                              : pickedImage != null
                              ? FileImage(pickedImage!) as ImageProvider
                              : null,
                          child: pickedImage == null && uploadedImageUrl == null
                              ? const Icon(Icons.person, size: 55, color: Colors.grey)
                              : null,
                        ),
                      ),

                      Positioned(
                        right: 5,
                        bottom: 5,
                        child: GestureDetector(
                          onTap: showImagePickerOptions,
                          child: CircleAvatar(
                            radius: 18,
                            backgroundColor: Colors.white,
                            child: const Icon(Icons.camera_alt, color: AppColors.primary, size: 20),
                          ),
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
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    ),
                    onPressed: isUploading
                        ? null
                        : () async {
                      await showImagePickerOptions();
                      if (pickedImage != null) {
                        uploadImage();   // Upload only when user picks image
                      }
                    },
                    child: isUploading
                        ? const SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2),
                    )
                        : const Text(
                      "+ Upload Photo",
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),


            // -----------------------------------------------------
            //                REST OF YOUR ORIGINAL UI
            // -----------------------------------------------------

            const SizedBox(height: 15),
            const Text("Address",
                style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black87, fontSize: 13)
            ),

            const SizedBox(height: 8),
            OnboardingTextField(
              controller: addressController,
              label: "Street Address",
            ),

            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(
                  child: OnboardingHalfDropdown(
                    value: null,
                    items: ["State", "Bihar", "Jharkhand", "West Bengal", "UP"],
                    onChanged: (value) {},
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OnboardingHalfDropdown(
                    value: null,
                    items: ["City", "Patna", "Ranchi", "Kolkata", "Varanasi"],
                    onChanged: (value) {},
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),
            OnboardingTextField(
              controller: pincodeController,
              label: "Pin Code",
            ),


            // DOB
            const SizedBox(height: 15),
            const Text("Date of Birth",
                style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black87, fontSize: 13)),
            const SizedBox(height: 8),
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
            const Text("Language",
                style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black87, fontSize: 13)
            ),

            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OnboardingHalfDropdown(
                    value: null,
                    items: ["Select", "English", "Hindi", "Urdu"],
                    onChanged: (value) {},
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OnboardingHalfDropdown(
                    value: null,
                    items: ["Level", "Basic", "Intermediate", "Fluent", "Native"],
                    onChanged: (value) {},
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),
            const Text("Hourly Rate",
                style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black87, fontSize: 13)),
            const SizedBox(height: 8),
            OnboardingTextField(
              controller: addressController,
              label: "Amount",
            ),

            const SizedBox(height: 15),
            const Text("Availability Per Week",
                style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black87, fontSize: 13)
            ),

            const SizedBox(height: 8),
            OnboardingDropdownField(
              value: selectedHours,
              hintText: "Select Hours",
              items: availableHours,
              onChanged: (value) {
                setState(() {
                  selectedHours = value!;
                });
              },
            ),

            const SizedBox(height: 30),

            FullWidthButton(
              title: "Submit Profile",
              onTap: () {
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
}
