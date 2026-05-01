import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:http/http.dart' as http;

import '../../../../Utils/auth_user.dart';
import '../../../../core/localization/t.dart';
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

  // Track upload status for each file
  bool isIdUploading = false;
  bool isAddressUploading = false;
  bool isIdUploaded = false;
  bool isAddressUploaded = false;

  Future<void> pickFile({required bool isIdProof}) async {
    debugPrint("📂 ========== PICK FILE STARTED ==========");
    debugPrint("📂 Document type: ${isIdProof ? 'ID Proof' : 'Address Proof'}");

    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'doc', 'docx'],
      );

      if (result != null && result.files.single.path != null) {
        File file = File(result.files.single.path!);

        // Get file size
        int fileSizeInBytes = await file.length();
        double fileSizeInKB = fileSizeInBytes / 1024;
        double fileSizeInMB = fileSizeInKB / 1024;

        debugPrint("📂 File picked successfully:");
        debugPrint("   - Name: ${result.files.single.name}");
        debugPrint("   - Path: ${result.files.single.path}");
        debugPrint(
          "   - Size: ${fileSizeInBytes} bytes (${fileSizeInKB.toStringAsFixed(2)} KB / ${fileSizeInMB.toStringAsFixed(2)} MB)",
        );
        debugPrint(
          "   - Extension: ${result.files.single.extension ?? 'unknown'}",
        );

        setState(() {
          if (isIdProof) {
            idProofFile = file;
            idProofFileName = result.files.single.name;
            isIdUploaded = false; // Reset upload status when new file picked
            uploadedIdFile = null; // Clear previous upload
            debugPrint("📂 ID Proof file stored in state");
          } else {
            addressProofFile = file;
            addressProofFileName = result.files.single.name;
            isAddressUploaded =
            false; // Reset upload status when new file picked
            uploadedAddressFile = null; // Clear previous upload
            debugPrint("📂 Address Proof file stored in state");
          }
        });

        // Automatically upload the file after picking
        await uploadFileAutomatically(isIdProof: isIdProof, file: file);
      } else {
        debugPrint("📂 No file selected or file picking cancelled");
      }
    } catch (e) {
      debugPrint("❌ Error picking file: $e");
      debugPrint("❌ Stack trace: ${StackTrace.current}");
    }
    debugPrint("📂 ========== PICK FILE ENDED ==========");
  }

  Future<void> uploadFileAutomatically({
    required bool isIdProof,
    required File file,
  }) async {
    setState(() {
      if (isIdProof) {
        isIdUploading = true;
      } else {
        isAddressUploading = true;
      }
    });

    debugPrint(
      "📤 Starting automatic upload for: ${isIdProof ? 'ID Proof' : 'Address Proof'}",
    );

    try {
      String? uploadedFileName = await uploadDocument(file);

      setState(() {
        if (isIdProof) {
          isIdUploading = false;
          if (uploadedFileName != null) {
            uploadedIdFile = uploadedFileName;
            isIdUploaded = true;
            debugPrint("✅ ID Proof uploaded successfully: $uploadedFileName");
            // Show success message for ID Proof
            _showSuccessMessage(t('id_proof_upload_success', fallback: "ID Proof file uploaded successfully!"));
          } else {
            isIdUploaded = false;
            debugPrint("❌ ID Proof upload failed");
            _showErrorMessage(t('id_proof_upload_failed', fallback: "Failed to upload ID Proof file"));
          }
        } else {
          isAddressUploading = false;
          if (uploadedFileName != null) {
            uploadedAddressFile = uploadedFileName;
            isAddressUploaded = true;
            debugPrint(
              "✅ Address Proof uploaded successfully: $uploadedFileName",
            );
            // Show success message for Address Proof
            _showSuccessMessage(t('address_proof_upload_success', fallback: "Address Proof file uploaded successfully!"));
          } else {
            isAddressUploaded = false;
            debugPrint("❌ Address Proof upload failed");
            _showErrorMessage(t('address_proof_upload_failed', fallback: "Failed to upload Address Proof file"));
          }
        }
      });
    } catch (e) {
      setState(() {
        if (isIdProof) {
          isIdUploading = false;
          isIdUploaded = false;
        } else {
          isAddressUploading = false;
          isAddressUploaded = false;
        }
      });
      _showErrorMessage(t('error_uploading_file', fallback: "Error uploading file: $e"));
      debugPrint("❌ Upload error: $e");
    }
  }

  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<String?> uploadDocument(File file) async {
    debugPrint("📤 Upload started");

    try {
      var uri = Uri.parse("${authUser.baseURL}/upload_attachment");

      var request = http.MultipartRequest("POST", uri);

      request.fields['from'] = 'verification_doc';

      request.files.add(
        await http.MultipartFile.fromPath(
          'fileinput[]',
          file.path,
        ),
      );

      var response = await request.send();
      var responseData = await http.Response.fromStream(response);

      // debugPrint("📤 Response status: ${response.statusCode}");
      // debugPrint("📤 Response body: ${responseData.body}");

      if (response.statusCode == 200) {
        final json = jsonDecode(responseData.body);

        if (json["status"] == 1) {
          final data = json["response"]["data"];

          if (data is List && data.isNotEmpty) {
            String filename = data[0]["filename"];
            debugPrint("✅ Upload success: $filename");
            return filename;
          }
        }
      }

      return null;
    } catch (e) {
      debugPrint("❌ Upload error: $e");
      return null;
    }
  }

  Future<bool> submitDocuments() async {
    debugPrint("📝 ========== SUBMIT DOCUMENTS STARTED ==========");
    debugPrint("📝 ID Proof Name: ${idTitleController.text}");
    debugPrint("📝 Address Proof Name: ${addressTitleController.text}");
    debugPrint("📝 Uploaded ID File: $uploadedIdFile");
    debugPrint("📝 Uploaded Address File: $uploadedAddressFile");

    try {
      debugPrint("📝 Preparing API call to: /user/send_document");
      debugPrint("📝 Request payload:");
      debugPrint("   - id_proof_name: ${idTitleController.text}");
      debugPrint("   - address_proof_name: ${addressTitleController.text}");
      debugPrint("   - projectfile_uploadfile1: $uploadedIdFile");
      debugPrint("   - projectfile_uploadfile2: $uploadedAddressFile");

      final response = await authUser.callApi(
        method: "POST",
        api: "/user/send_document",
        data: {
          "id_proof_name": idTitleController.text,
          "address_proof_name": addressTitleController.text,
          "projectfile_uploadfile1": jsonEncode({
            "file_name": uploadedIdFile,
          }),
          "projectfile_uploadfile2": jsonEncode({
            "file_name": uploadedAddressFile,
          }),
        },
      );

      debugPrint("📝 Submit API Response: $response");
      debugPrint("📝 Response status: ${response?["status"]}");
      debugPrint("📝 Response message: ${response?["message"]}");

      if (response != null && response["status"] == 1) {
        debugPrint("✅ Documents submitted successfully!");
        debugPrint("📝 ========== SUBMIT DOCUMENTS SUCCESS ==========");
        return true;
      } else {
        debugPrint(
          "❌ Submit failed - Status: ${response?["status"]}, Message: ${response?["message"]}",
        );
        debugPrint("📝 ========== SUBMIT DOCUMENTS FAILED ==========");
        return false;
      }
    } catch (e, stackTrace) {
      debugPrint("❌ Exception during document submission: $e");
      debugPrint("❌ Stack trace: $stackTrace");
      debugPrint("📝 ========== SUBMIT DOCUMENTS EXCEPTION ==========");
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
                    onPressed: () {
                      debugPrint("🔙 User tapped back button");
                      Navigator.pop(context);
                    },
                  ),
                  const SizedBox(width: 0),
                  Text(
                    t('upload_documents', fallback: "Upload Documents"),
                    style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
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
                      Text(
                        t('id_proof', fallback: "ID Proof"),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      OnboardingTextField(
                        controller: idTitleController,
                        label: t('document_name', fallback: "Document Name*"),
                        // onChanged: (value) {
                        //   debugPrint("📝 ID Document name changed: $value");
                        // },
                      ),
                      const SizedBox(height: 15),
                      _attachmentBox(
                        isIdProof: true,
                        fileName: idProofFileName,
                        isUploading: isIdUploading,
                        isUploaded: isIdUploaded,
                      ),

                      const SizedBox(height: 18),
                      Text(
                        t('address_proof', fallback: "Address Proof"),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      OnboardingTextField(
                        controller: addressTitleController,
                        label: t('document_name', fallback: "Document Name*"),
                        onChanged: (value) {
                          debugPrint(
                            "📝 Address Document name changed: $value",
                          );
                        },
                      ),
                      const SizedBox(height: 15),

                      _attachmentBox(
                        isIdProof: false,
                        fileName: addressProofFileName,
                        isUploading: isAddressUploading,
                        isUploaded: isAddressUploaded,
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
          title: t('submit', fallback: "Submit"),
          onTap: () async {
            debugPrint("🚀 ========== SUBMIT BUTTON TAPPED ==========");
            debugPrint("🚀 Current state before submission:");
            debugPrint("   - ID Document Name: ${idTitleController.text}");
            debugPrint(
              "   - Address Document Name: ${addressTitleController.text}",
            );
            debugPrint(
              "   - ID File: ${idProofFile != null ? idProofFileName : 'null'}",
            );
            debugPrint(
              "   - Address File: ${addressProofFile != null ? addressProofFileName : 'null'}",
            );
            debugPrint("   - Uploaded ID File: $uploadedIdFile");
            debugPrint("   - Uploaded Address File: $uploadedAddressFile");
            debugPrint("   - ID Upload Status: $isIdUploaded");
            debugPrint("   - Address Upload Status: $isAddressUploaded");

            // Validation
            if (idTitleController.text.isEmpty ||
                addressTitleController.text.isEmpty) {
              debugPrint("❌ Validation failed: Document name(s) missing");
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(t('please_enter_document_name', fallback: "Please enter document name"))),
              );
              return;
            }

            if (idProofFile == null || addressProofFile == null) {
              debugPrint("❌ Validation failed: One or both files not selected");
              debugPrint("   - ID File selected: ${idProofFile != null}");
              debugPrint(
                "   - Address File selected: ${addressProofFile != null}",
              );
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(t('please_upload_both_documents', fallback: "Please upload both documents"))),
              );
              return;
            }

            // Check if both files are uploaded
            if (!isIdUploaded || !isAddressUploaded) {
              debugPrint("❌ Validation failed: Files not uploaded yet");
              debugPrint("   - ID Uploaded: $isIdUploaded");
              debugPrint("   - Address Uploaded: $isAddressUploaded");
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(t('please_wait_uploading', fallback: "Please wait for files to finish uploading")),
                ),
              );
              return;
            }

            debugPrint("✅ Validation passed! Proceeding with submission...");

            /// LOADER
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (_) => const Center(child: CircularProgressIndicator( color: Colors.green,)),
            );

            try {
              /// Submit documents (files already uploaded)
              final isSubmitted = await submitDocuments();

              if (mounted) Navigator.pop(context); // remove loader

              if (isSubmitted) {
                debugPrint(
                  "✅ Documents submitted successfully.",
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: Colors.green,
                    content: Text(
                      t('documents_submitted_success', fallback: "✅ Documents submitted successfully."),
                    ),
                  ),
                );

                debugPrint("🚀 Navigating back to previous screen");
                Navigator.pop(context); // go back
              } else {
                debugPrint("❌ Document submission failed");
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(t('submission_failed', fallback: "Submission failed. Try again.")),
                  ),
                );
              }
            } catch (e, stackTrace) {
              debugPrint("❌ Unexpected error during submission process: $e");
              debugPrint("❌ Stack trace: $stackTrace");

              if (mounted) Navigator.pop(context); // remove loader

              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(t('error', fallback: "Error: $e"))));
            }

            debugPrint("🚀 ========== SUBMIT BUTTON PROCESS ENDED ==========");
          },
        ),
      ),
    );
  }

  Widget _attachmentBox({
    required bool isIdProof,
    required String? fileName,
    required bool isUploading,
    required bool isUploaded,
  }) {
    return InkWell(
      onTap: () {
        debugPrint(
          "📎 Attachment box tapped for: ${isIdProof ? 'ID Proof' : 'Address Proof'}",
        );
        if (!isUploading) {
          pickFile(isIdProof: isIdProof);
        } else {
          _showErrorMessage(t('please_wait_uploading_file', fallback: "Please wait, file is still uploading"));
        }
      },
      borderRadius: BorderRadius.circular(16),
      child: DottedBorder(
        borderType: BorderType.RRect,
        radius: const Radius.circular(16),
        dashPattern: const [4, 4],
        color: isUploaded ? Colors.green : const Color(0xFFE0E0E0),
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
              if (isUploading)
                const SizedBox(
                  height: 35,
                  width: 35,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.green,
                  ),
                )
              else if (isUploaded)
                Container(
                  height: 35,
                  width: 35,
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.check, color: Colors.green, size: 20),
                )
              else
                Image.asset(
                  "assets/images/dwnld.png",
                  height: 35,
                  width: 35,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    debugPrint(
                      "⚠️ Could not load asset image: assets/images/dwnld.png",
                    );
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
                    Text(
                      isIdProof
                          ? t('id_proof_document', fallback: "ID Proof Document")
                          : t('address_proof_document', fallback: "Address Proof Document"),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF4A4A4A),
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      isUploading
                          ? t('uploading', fallback: "Uploading...")
                          : (fileName ?? t('tap_to_upload_file', fallback: "Tap to upload file")),
                      style: TextStyle(
                        fontSize: 12,
                        color: isUploaded
                            ? Colors.green
                            : const Color(0xFF9E9E9E),
                        fontWeight: isUploaded
                            ? FontWeight.w500
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
              if (isUploaded)
                const Icon(Icons.cloud_done, color: Colors.green, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}