import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:upwrkz/Utils/auth_user.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/localization/t.dart';

class MakeDispute extends StatefulWidget {
  final String contractId;
  final String milestoneId;

  const MakeDispute({
    Key? key,
    required this.contractId,
    required this.milestoneId,
  }) : super(key: key);

  @override
  State<MakeDispute> createState() => _MakeDisputeState();
}
class _MakeDisputeState extends State<MakeDispute> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _descriptionController = TextEditingController();

  List<PlatformFile> _attachments = [];
  List<Map<String, dynamic>> uploadedFiles = [];
  bool isUploading = false;
  bool isSubmitting = false;
  bool _descriptionError = false;

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickFiles() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.any,
    );

    if (result != null && result.files.isNotEmpty) {
      // Store the platform files for display
      setState(() {
        _attachments.addAll(result.files);
      });

      // Auto-upload files
      await _autoUploadSelectedFiles(result.files);
    }
  }

  Future<bool> _uploadAttachment(PlatformFile platformFile) async {
    try {
      final file = File(platformFile.path!);

      final response = await AuthUser().callApi(
        method: "CUSTOM_POST",
        api: "/upload_attachment",
        requireAuth: true,
        data: {
          "from": "bid",
          "fileinput": file,
        },
      );

      if (response is Map<String, dynamic> && response["status"] == 1) {
        final uploadResponse = response["response"]?["upload_response"];

        if (uploadResponse != null && uploadResponse is Map<String, dynamic>) {
          // Create new file object
          final uploadedFileData = {
            "file_name": uploadResponse["file_name"]?.toString() ?? "",
            "original_name": uploadResponse["original_name"]?.toString() ?? platformFile.name,
          };

          setState(() {
            uploadedFiles.add(uploadedFileData);
          });

          _showSuccess(t('file_uploaded', fallback: "File uploaded: ${uploadResponse["original_name"] ?? platformFile.name}"));
          return true;
        } else {
          _showError(t('invalid_upload_response', fallback: "Invalid upload response format"));
          return false;
        }
      } else {
        _showError(t('upload_failed', fallback: "Upload failed: ${response?["message"] ?? "Unknown error"}"));
        return false;
      }
    } catch (e) {
      _showError(t('upload_error', fallback: "Upload error: $e"));
      return false;
    }
  }

  Future<void> _autoUploadSelectedFiles(List<PlatformFile> files) async {
    if (files.isEmpty) return;

    setState(() {
      isUploading = true;
    });

    int successCount = 0;
    for (var file in files) {
      if (file.path != null) {
        final success = await _uploadAttachment(file);
        if (success) successCount++;
      }
    }

    setState(() {
      isUploading = false;
    });

    if (successCount > 0) {
      _showSuccess(t('files_uploaded_success', fallback: "$successCount file(s) uploaded successfully!"));
    }
  }

  void _deleteUploadedFile(int index) {
    if (index >= 0 && index < uploadedFiles.length) {
      final file = uploadedFiles[index];

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: AppColors.backgroundColor,
          title: Text(t('remove_file', fallback: "Remove File?"), style: TextStyle(color: AppColors.primary)),
          content: Text(t('confirm_remove_file', fallback: "Are you sure you want to remove ${file["original_name"]} from this dispute?"),
              style: TextStyle(color: AppColors.primary.withOpacity(0.8))),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(t('cancel', fallback: "Cancel"), style: TextStyle(color: AppColors.primary)),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  uploadedFiles.removeAt(index);
                });
                Navigator.pop(context);
                _showSuccess(t('file_removed_from_dispute', fallback: "File removed from dispute"));
              },
              child: Text(t('remove', fallback: "Remove"), style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      );
    }
  }


  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  Future<void> _submitDisputeApi() async {
    try {
      setState(() {
        isSubmitting = true;
      });
      print('ssss m:${widget.contractId}');
      print('ssss m:${widget.milestoneId}');
      final response = await AuthUser().callApi(
        method: "CUSTOM_POST",
        api: "/workroom/dispute_request",
        requireAuth: true,
        data: {
          "contract_id": widget.contractId,
          "milestone_id": widget.milestoneId,
          "details": _descriptionController.text.trim(),
          "projectfile": jsonEncode(uploadedFiles),
        },
      );
      print('ssss m:${response}');
      if (response is Map<String, dynamic>) {
        if (response["status"] == 1) {
          // Success
          _showSuccess(t('dispute_submitted_success', fallback: "Dispute submitted successfully!"));

          // Show success dialog
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              backgroundColor: AppColors.backgroundColor,
              title: Text(t('dispute_submitted', fallback: 'Dispute Submitted'), style: TextStyle(color: AppColors.primary)),
              content: Text(
                t('dispute_review_message', fallback: 'Your dispute has been submitted successfully. Our team will review it within 24-48 hours.'),
                style: TextStyle(color: AppColors.primary.withOpacity(0.8)),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context); // close dialog
                    Navigator.pop(context, true); // 🔥 send success back
                  },
                  child: Text(t('ok', fallback: 'OK'), style: TextStyle(color: AppColors.primary)),
                ),
              ],
            ),
          );

        } else {
          // API returned error
          _showError(response["message"] ?? t('failed_to_submit_dispute', fallback: "Failed to submit dispute"));
        }
      } else {
        _showError(t('invalid_response_format', fallback: "Invalid response format"));
      }
    } catch (e) {
      _showError(t('error_submitting_dispute', fallback: "Error submitting dispute: $e"));
    } finally {
      setState(() {
        isSubmitting = false;
      });
    }
  }

  void _validateAndSubmit() {
    // Reset error state
    setState(() {
      _descriptionError = false;
    });

    // Check if description is empty
    if (_descriptionController.text.trim().isEmpty) {
      setState(() {
        _descriptionError = true;
      });
      _showError(t('please_describe_reason', fallback: "Please describe the reason for dispute"));
      return;
    }

    // Check if files are still uploading
    if (isUploading) {
      _showError(t('wait_for_upload', fallback: "Please wait for files to finish uploading"));
      return;
    }

    // Submit the dispute
    _submitDisputeApi();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    // Dynamic sizing based on screen size
    final descriptionBoxHeight = screenHeight * 0.15;
    final dragDropBoxHeight = screenHeight * 0.16;
    final iconSize = screenWidth * 0.08;
    final fontSize = screenWidth * 0.035;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
        iconTheme: IconThemeData(color: AppColors.primary),
        title: Text(t('dispute', fallback: 'Dispute'), style: TextStyle(color: AppColors.primary)),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(screenWidth * 0.05),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Information Text at the top
            Container(
              margin: EdgeInsets.only(bottom: screenHeight * 0.02),
              padding: EdgeInsets.all(screenWidth * 0.04),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.primary.withOpacity(0.15),
                  width: 0.5,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline, size: fontSize * 1.2, color: AppColors.primary),
                      SizedBox(width: screenWidth * 0.02),
                      Text(
                        t('important_information', fallback: 'Important Information'),
                        style: TextStyle(
                          fontSize: fontSize,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Text(
                    t('dispute_info_text', fallback: '• Please provide clear and detailed explanation\n'
                        '• Include relevant evidence such as screenshots\n'
                        '• Our team will review within 24-48 hours\n'
                        '• Both parties will be notified of the dispute'),
                    style: TextStyle(
                      fontSize: fontSize * 0.85,
                      color: Colors.black.withOpacity(0.8),
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            // Description Section
            Text(
              t('describe_reason', fallback: 'Please Describe the reason'),
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),

            SizedBox(height: screenHeight * 0.01),

            Container(
              height: descriptionBoxHeight,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _descriptionError ? Colors.red : Colors.black.withOpacity(0.2),
                  width: _descriptionError ? 1.5 : 0.8,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _descriptionController,
                maxLines: null,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: fontSize * 0.9,
                ),
                decoration: InputDecoration(
                  hintText: t('type_reason_hint', fallback: 'Type your reason here...'),
                  hintStyle: TextStyle(
                    color: Colors.black.withOpacity(0.5),
                    fontSize: fontSize * 0.9,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(screenWidth * 0.04),
                ),
                onChanged: (value) {
                  // Clear error when user starts typing
                  if (value.isNotEmpty && _descriptionError) {
                    setState(() {
                      _descriptionError = false;
                    });
                  }
                },
              ),
            ),

            if (_descriptionError) ...[
              SizedBox(height: screenHeight * 0.008),
              Text(
                t('please_describe_reason', fallback: 'Please describe the reason for dispute'),
                style: TextStyle(
                  fontSize: fontSize * 0.8,
                  color: Colors.red,
                ),
              ),
            ],

            SizedBox(height: screenHeight * 0.02),

            // Attachments Section
            Text(
              t('drag_drop_attachments', fallback: 'Drag & Drop Attachments'),
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),

            SizedBox(height: screenHeight * 0.01),

            // Drag & Drop Area with upload indicator
            GestureDetector(
              onTap: isUploading ? null : _pickFiles,
              child: Container(
                height: dragDropBoxHeight,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: isUploading ? Colors.grey.shade100 : Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.black.withOpacity(0.2),
                    width: 0.8,
                    style: BorderStyle.solid,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (isUploading)
                      CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                      )
                    else
                      Icon(
                        Icons.cloud_upload_outlined,
                        size: iconSize,
                        color: Colors.black.withOpacity(0.6),
                      ),
                    SizedBox(height: screenHeight * 0.015),
                    Text(
                      isUploading ? t('uploading', fallback: 'Uploading...') : t('drag_files_here', fallback: 'Drag files here'),
                      style: TextStyle(
                        fontSize: fontSize,
                        color: Colors.black.withOpacity(0.7),
                      ),
                    ),
                    if (!isUploading) ...[
                      SizedBox(height: screenHeight * 0.008),
                      Text(
                        t('or', fallback: 'or'),
                        style: TextStyle(
                          fontSize: fontSize * 0.8,
                          color: Colors.black.withOpacity(0.5),
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.008),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: screenWidth * 0.05,
                          vertical: screenHeight * 0.008,
                        ),
                        child: Text(
                          t('browse_files', fallback: 'Browse Files'),
                          style: TextStyle(
                            fontSize: fontSize * 0.85,
                            color: Colors.black.withOpacity(0.7),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // File format info
            Padding(
              padding: EdgeInsets.only(top: screenHeight * 0.01),
              child: Text(
                t('supported_formats', fallback: 'Supported formats: Images, PDF, Word, Excel (Max 10MB)'),
                style: TextStyle(
                  fontSize: fontSize * 0.8,
                  color: Colors.black.withOpacity(0.5),
                ),
              ),
            ),

            // Uploaded Files Section
            if (uploadedFiles.isNotEmpty) ...[
              SizedBox(height: screenHeight * 0.02),
              Text(
                t('uploaded_files_count', fallback: 'Uploaded Files (${uploadedFiles.length}):'),
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: screenHeight * 0.01),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: uploadedFiles.length,
                itemBuilder: (context, index) {
                  final file = uploadedFiles[index];
                  return Container(
                    margin: EdgeInsets.only(bottom: screenHeight * 0.008),
                    padding: EdgeInsets.all(screenWidth * 0.03),
                    decoration: BoxDecoration(
                      color: AppColors.backgroundColor,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: AppColors.primary.withOpacity(0.1),
                        width: 0.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.insert_drive_file_outlined,
                          color: AppColors.primary,
                          size: fontSize * 1.1,
                        ),
                        SizedBox(width: screenWidth * 0.03),
                        Expanded(
                          child: Text(
                            file["original_name"] ?? t('unknown_file', fallback: "Unknown file"),
                            style: TextStyle(
                              fontSize: fontSize * 0.9,
                              color: AppColors.primary,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.delete_outline,
                            color: AppColors.primary,
                            size: fontSize,
                          ),
                          onPressed: () => _deleteUploadedFile(index),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],

            SizedBox(height: screenHeight * 0.03),

            // Submit Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: (isUploading || isSubmitting) ? null : _validateAndSubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: (isUploading || isSubmitting)
                      ? AppColors.primary.withOpacity(0.5)
                      : AppColors.primary,
                  foregroundColor: AppColors.backgroundColor,
                  padding: EdgeInsets.symmetric(vertical: screenHeight * 0.018),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
                child: isSubmitting
                    ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: fontSize,
                      height: fontSize,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(AppColors.backgroundColor),
                      ),
                    ),
                    SizedBox(width: screenWidth * 0.03),
                    Text(
                      t('submitting', fallback: 'Submitting...'),
                      style: TextStyle(
                        fontSize: fontSize * 1.1,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                )
                    : Text(
                  t('send_details', fallback: 'Send Details'),
                  style: TextStyle(
                    fontSize: fontSize * 1.1,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            SizedBox(height: screenHeight * 0.02),
          ],
        ),
      ),
    );
  }
}