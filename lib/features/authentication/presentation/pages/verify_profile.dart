import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:dotted_border/dotted_border.dart';

import '../../../../Utils/auth_user.dart';
import '../../../../core/widgets/buttons/full_width_button.dart';
import '../../../../core/widgets/textfields/onboarding_textfield.dart';

class VerifyProfile extends StatefulWidget {
  const VerifyProfile({super.key});

  @override
  State<VerifyProfile> createState() => _VerifyProfileState();
}

class _VerifyProfileState extends State<VerifyProfile> {
  final TextEditingController idTitleController = TextEditingController();
  final TextEditingController addressTitleController = TextEditingController();

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Static placeholder values
  String? selectedCategoryId = "1";
  String? selectedSubCategoryId = "2";
  String? selectedCategoryName = "Technology";
  String? selectedSubCategoryName = "Web Development";
  String? attachmentOriginalName = "sample_document.pdf";

  File? idProofFile;
  File? addressProofFile;

  String? idProofFileName;
  String? addressProofFileName;

  final AuthUser authUser = AuthUser();

  String? uploadedIdFile;
  String? uploadedAddressFile;

  Future<void> pickFile({required bool isIdProof}) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();

    if (result != null && result.files.single.path != null) {
      File file = File(result.files.single.path!);

      setState(() {
        if (isIdProof) {
          idProofFile = file;
          idProofFileName = result.files.single.name;
        } else {
          addressProofFile = file;
          addressProofFileName = result.files.single.name;
        }
      });
    }
  }

  Future<String?> uploadDocument(File file) async {
    final response = await authUser.callApi(
      method: "CUSTOM_POST",
      api: "/upload_attachment",
      data: {
        "from": "verification_doc",
        "fileinput[]": file, // ✅ FIXED HERE
      },
    );

    debugPrint("📤 Upload Response: $response");

    if (response != null && response["status"] == 1) {
      final filename = response["response"]["data"]["filename"];
      debugPrint("✅ Uploaded File Name: $filename");
      return filename;
    } else {
      debugPrint("❌ Upload failed");
      return null;
    }
  }

  Future<bool> submitDocuments() async {
    final response = await authUser.callApi(
      method: "POST",
      api: "/user/send_document",
      data: {
        "id_proof_name": idTitleController.text,
        "address_proof_name": addressTitleController.text,
        "projectfile_uploadfile1": uploadedIdFile,
        "projectfile_uploadfile2": uploadedAddressFile,
      },
    );

    debugPrint("📤 Submit Response: $response");

    if (response != null && response["status"] == 1) {
      return true;
    } else {
      debugPrint("❌ Submit failed");
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF6F4F1),
      body: SafeArea(
        child: Column(
          children: [
            /// TOP BAR
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 2),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 0),
                  const Text(
                    "Upload Documents",
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),

            /// FORM
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "ID Proof",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      OnboardingTextField(
                        controller: idTitleController,
                        label: "Document Name*",
                      ),
                      const SizedBox(height: 15),
                      _attachmentBox(
                        isIdProof: true,
                        fileName: idProofFileName,
                      ),

                      const SizedBox(height: 18),
                      const Text(
                        "Address Proof",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      OnboardingTextField(
                        controller: addressTitleController,
                        label: "Document Name*",
                      ),
                      const SizedBox(height: 15),

                      _attachmentBox(
                        isIdProof: false,
                        fileName: addressProofFileName,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsetsGeometry.fromSTEB(15, 0, 15, 20),
        child: FullWidthButton(
          title: "Submit",
            onTap: () async {
              debugPrint("🪪 ID File: $uploadedIdFile");
              debugPrint("🏠 Address File: $uploadedAddressFile");
              if (idTitleController.text.isEmpty || addressTitleController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Please enter document name")),
                );
                return;
              }

              if (idProofFile == null || addressProofFile == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Please upload both documents")),
                );
                return;
              }

              /// LOADER
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (_) => const Center(child: CircularProgressIndicator()),
              );

              try {
                /// STEP 1: Upload files
                uploadedIdFile = await uploadDocument(idProofFile!);
                uploadedAddressFile = await uploadDocument(addressProofFile!);

                if (uploadedIdFile == null || uploadedAddressFile == null) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("File upload failed")),
                  );
                  return;
                }

                /// STEP 2: Submit documents
                final isSubmitted = await submitDocuments();

                Navigator.pop(context); // remove loader

                if (isSubmitted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      backgroundColor: Colors.green,
                      content: Text(
                        "✅ Documents submitted successfully!\nYour verification is under review.",
                      ),
                      duration: Duration(seconds: 3),
                    ),
                  );

                  /// BACK TO DASHBOARD
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Submission failed. Try again.")),
                  );
                }
              } catch (e) {
                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Error: $e")),
                );
              }

            }
        ),
      ),
    );
  }

  Widget _attachmentBox({
    required bool isIdProof,
    required String? fileName,
  }) {
    return InkWell(
      onTap: () => pickFile(isIdProof: isIdProof),
      borderRadius: BorderRadius.circular(16),
      child: DottedBorder(
        borderType: BorderType.RRect,
        radius: const Radius.circular(16),
        dashPattern: const [4, 4],
        color: const Color(0xFFE0E0E0),
        strokeWidth: 1,
        child: Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              /// ICON CIRCLE
              Image.asset(
                "assets/images/dwnld.png",
                height: 35,
                width: 35,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 35,
                    width: 35,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.attach_file, size: 20),
                  );
                },
              ),
              const SizedBox(width: 12),
              /// TEXT
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Document File",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF4A4A4A),
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      fileName ?? "Upload File",
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF9E9E9E),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}