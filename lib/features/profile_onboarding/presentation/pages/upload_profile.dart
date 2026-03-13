import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

import 'package:upwrkz/features/profile_onboarding/presentation/pages/about.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/widgets/buttons/full_width_button.dart';

import '../../../../Utils/auth_user.dart';



class UploadProfile extends StatefulWidget {
  UploadProfile({super.key});

  @override
  State<UploadProfile> createState() => _UploadProfileState();
}

class _UploadProfileState extends State<UploadProfile> {
  bool get isProfileUploaded =>
      uploadedLogoUrl != null && uploadedLogoUrl!.isNotEmpty;
  final TextEditingController addressController = TextEditingController();
  final TextEditingController pincodeController = TextEditingController();
  final TextEditingController dobController = TextEditingController();

  File? pickedImage;
  String? croppedBase64;
  String? uploadedLogoUrl;
  bool isUploading = false;

  final ImagePicker picker = ImagePicker();

  Future<File?> pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final XFile? file = await picker.pickImage(
      source: source,
      imageQuality: 90,
    );

    if (file == null) return null;
    return File(file.path);
  }
  Future<File?> cropImage(File image) async {
    final cropped = await ImageCropper().cropImage(
      sourcePath: image.path,
      aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
      compressQuality: 90,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Crop Photo',
          toolbarColor: AppColors.primary,
          toolbarWidgetColor: Colors.white,
          lockAspectRatio: true,
        ),
        IOSUiSettings(
          title: 'Crop Photo',
          aspectRatioLockEnabled: true,
        ),
      ],
    );

    if (cropped == null) return null;
    return File(cropped.path);
  }
  Future<String> fileToBase64(File file) async {
    final bytes = await file.readAsBytes();
    return base64Encode(bytes);
  }
  Future<void> uploadProfilePhoto() async {
    if (pickedImage == null) return;

    setState(() => isUploading = true);

    try {
      croppedBase64 = await fileToBase64(pickedImage!);

      final AuthUser auth = AuthUser();

      final response = await auth.callApi(
        method: "POST",
        api: "/user/save_profile",
        extraQuery: {
          "originatesoft_lang": "en",
          "for": "logo",
        },
        data: {
          "logo_data": croppedBase64, // ✅ FIXED
        },
      );

      print("SAVE PROFILE RESPONSE => $response");

      if (response != null && response["status"] == 1) {
        uploadedLogoUrl =
        response["response"]["data"]["attachment"]["logo"];

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Profile photo uploaded",
              style: const TextStyle(color: Colors.white)),
            backgroundColor: AppColors.primary,
          ),
        );
      } else {
        throw "Upload failed";
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error uploading photo",
            style: const TextStyle(color: Colors.white)),
          backgroundColor: Colors.red,
        ),
      );
    }

    setState(() => isUploading = false);
  }
  Future<void> chooseAndUpload(ImageSource source) async {
    final file = await pickImage(source);
    if (file == null) return;

    final cropped = await cropImage(file);
    if (cropped == null) return;

    setState(() {
      pickedImage = cropped; // ✅ UI updates immediately
    });

    await uploadProfilePhoto(); // ✅ save_profile API
  }

  Future<void> showImagePickerOptions() async {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo),
              title: const Text("Gallery"),
              onTap: () {
                Navigator.pop(context);
                chooseAndUpload(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text("Camera"),
              onTap: () {
                Navigator.pop(context);
                chooseAndUpload(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF6F4F1),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          child: Column(
            children: [

              /// TOP BAR
              Row(
                children: [
                  const Text(
                    "Upload Profile Picture",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 35),

              /// STEP INDICATOR
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: Column(
                  children: [

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [

                        /// 01 CIRCLE
                        Container(
                          height: 28,
                          width: 28,
                          decoration: const BoxDecoration(
                            color: Color(0xFF4C9C2F),
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Padding(
                              padding: EdgeInsets.all(2),
                              child: Text(
                                "01",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 8),

                        const Text(
                          "/",
                          style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF4C9C2F)
                          ),
                        ),

                        const SizedBox(width: 8),

                        /// 04 CIRCLE
                        Container(
                          height: 28,
                          width: 28,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Color(0xFF4C9C2F),
                              width: 1.5,
                            ),
                          ),
                          child: const Center(
                            child: Padding(
                              padding: EdgeInsets.all(2),
                              child: Text(
                                "06",
                                style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF4C9C2F),
                                    fontSize: 12
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    /// PROGRESS BAR
                    ClipRRect(
                      borderRadius: BorderRadius.circular(30),
                      child: SizedBox(
                        height: 5,
                        child: Stack(
                          children: [

                            /// Background
                            Container(
                              width: double.infinity,
                              color: Colors.grey.shade300,
                            ),

                            /// Gradient Progress
                            FractionallySizedBox(
                              widthFactor: 0.17, // progress value
                              child: Container(
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Color(0xFF255812),
                                      Color(0xFF4FBE27),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  ],
                ),
              ),

              // -----------------------------------------------------
              //               PROFILE PHOTO SECTION (UPDATED)
              // -----------------------------------------------------
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Stack(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Color(0xFF64BE43), width: 2),
                            ),
                            child: CircleAvatar(
                              radius: 50,
                              backgroundColor: Colors.grey.shade300,
                              child: ClipOval(
                                child: pickedImage != null
                                // 1️⃣ Show local image FIRST
                                    ? Image.file(
                                  pickedImage!,
                                  width: 100,
                                  height: 100,
                                  fit: BoxFit.cover,
                                )

                                // 2️⃣ Show network image ONLY if not default svg
                                    : (uploadedLogoUrl != null &&
                                    !uploadedLogoUrl!.endsWith('default-organization-logo.svg'))
                                    ? (uploadedLogoUrl!.endsWith('.svg')
                                    ? SvgPicture.network(
                                  uploadedLogoUrl!,
                                  width: 100,
                                  height: 100,
                                  fit: BoxFit.cover,
                                )
                                    : Image.network(
                                  uploadedLogoUrl!,
                                  width: 100,
                                  height: 100,
                                  fit: BoxFit.cover,
                                ))

                                // 3️⃣ Fallback icon
                                    : const Icon(
                                  Icons.person,
                                  size: 55,
                                  color: Colors.grey,
                                ),
                              ),
                            )
                          ),

                          Positioned(
                            right: 5,
                            bottom: 5,
                            child: GestureDetector(
                              onTap: showImagePickerOptions,
                              child: CircleAvatar(
                                radius: 18,
                                backgroundColor: Colors.white,
                                child: const Icon(Icons.camera_alt, color: Color(0xFF64BE43), size: 20),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      const Text(
                        "Add your Photo",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),

                      // ElevatedButton(
                      //   style: ElevatedButton.styleFrom(
                      //     backgroundColor: Colors.white,
                      //     foregroundColor: AppColors.primary,
                      //     shape: RoundedRectangleBorder(
                      //       borderRadius: BorderRadius.circular(30),
                      //     ),
                      //     padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      //   ),
                      //   onPressed: isUploading ? null : showImagePickerOptions,
                      //
                      //   child: isUploading
                      //       ? const SizedBox(
                      //     height: 16,
                      //     width: 16,
                      //     child: CircularProgressIndicator(
                      //         color: Colors.white, strokeWidth: 2),
                      //   )
                      //       : const Text(
                      //     "+ Upload Photo",
                      //     style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF64BE43)),
                      //   ),
                      // ),
                    ],
                  ),
                ),
              ),

            ],
          ),
        ),
      ),
        bottomNavigationBar:  Padding(
          padding: const EdgeInsetsGeometry.fromSTEB(15, 0, 15, 20),
          child: FullWidthButton(
            title: "Continue",
            onTap: isProfileUploaded
                ? () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => About(
                    profileData: {
                      "logo_url": uploadedLogoUrl,
                      "logo_base64": croppedBase64,
                    },
                  ),
                ),
              );
            }
                : () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Please upload a profile photo to continue"),
                ),
              );
            },
          ),
        ),
    );
  }
}
