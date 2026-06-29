import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:upwrkz/Utils/auth_user.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/localization/t.dart';

class AdditionalInfoBottomSheet extends StatefulWidget {
  final String milestoneId;
  final String contractId;

  const AdditionalInfoBottomSheet({
    super.key,
    required this.milestoneId,
    required this.contractId,
  });

  @override
  State<AdditionalInfoBottomSheet> createState() => _AdditionalInfoBottomSheetState();
}

class _AdditionalInfoBottomSheetState extends State<AdditionalInfoBottomSheet> {
  final TextEditingController _textController = TextEditingController();
  List<Map<String, dynamic>> uploadedFiles = [];
  bool isUploading = false;
  final bool _isLoading = false;
  bool _isSubmitting = false;
  String _errorMessage = '';
  int _characterCount = 0;
  final int _maxCharacters = 2000;

  @override
  void initState() {
    super.initState();
    _textController.addListener(_updateCharacterCount);
    debugPrint('========== AdditionalInfoBottomSheet INITIALIZED ==========');
    debugPrint('Milestone ID: ${widget.milestoneId}');
    debugPrint('Contract ID: ${widget.contractId}');
    debugPrint('==========================================================');
  }

  @override
  void dispose() {
    _textController.removeListener(_updateCharacterCount);
    _textController.dispose();
    debugPrint('========== AdditionalInfoBottomSheet DISPOSED ==========');
    super.dispose();
  }

  void _updateCharacterCount() {
    setState(() {
      _characterCount = _textController.text.length;
    });
  }

  // ---------------- ATTACHMENT UPLOAD FUNCTION ----------------
  Future<bool> _uploadAttachment(File file) async {
    debugPrint('========== UPLOAD ATTACHMENT START ==========');
    debugPrint('File path: ${file.path}');
    debugPrint('File size: ${await file.length()} bytes');
    debugPrint('File exists: ${await file.exists()}');

    try {
      final requestData = {
        "from": "bid",
        "fileinput": file,
      };
      debugPrint('Request data keys: ${requestData.keys}');
      debugPrint('Calling API: /upload_attachment');

      final response = await AuthUser().callApi(
        method: "CUSTOM_POST",
        api: "/upload_attachment",
        requireAuth: true,
        data: requestData,
      );

      debugPrint('Upload API Response Type: ${response.runtimeType}');
      debugPrint('Upload API Response: $response');

      if (response is Map<String, dynamic>) {
        debugPrint('Response status: ${response["status"]}');
        debugPrint('Response keys: ${response.keys}');

        if (response["status"] == 1) {
          final uploadResponse = response["response"]?["upload_response"];
          debugPrint('Upload response data: $uploadResponse');

          if (uploadResponse != null && uploadResponse is Map<String, dynamic>) {
            debugPrint('File uploaded successfully: ${uploadResponse["original_name"]}');
            debugPrint('File ID: ${uploadResponse["id"]}');
            debugPrint('File URL: ${uploadResponse["file_url"]}');

            setState(() {
              uploadedFiles.add(uploadResponse);
            });

            debugPrint('Total uploaded files count: ${uploadedFiles.length}');
            _showSuccess(t('file_uploaded', fallback: "File uploaded: ${uploadResponse["original_name"] ?? file.path.split('/').last}"));
            debugPrint('========== UPLOAD ATTACHMENT SUCCESS ==========');
            return true;
          } else {
            debugPrint('ERROR: Invalid upload response format - uploadResponse is null or wrong type');
            _showError(t('invalid_upload_response', fallback: "Invalid upload response format"));
            debugPrint('========== UPLOAD ATTACHMENT FAILED ==========');
            return false;
          }
        } else {
          final errorMsg = response["message"] ?? t('unknown_error', fallback: "Unknown error");
          debugPrint('ERROR: Upload failed with status ${response["status"]}: $errorMsg');
          _showError(t('upload_failed', fallback: "Upload failed: $errorMsg"));
          debugPrint('========== UPLOAD ATTACHMENT FAILED ==========');
          return false;
        }
      } else {
        debugPrint('ERROR: Response is not a Map: ${response.runtimeType}');
        _showError(t('invalid_response_format', fallback: "Invalid response format"));
        debugPrint('========== UPLOAD ATTACHMENT FAILED ==========');
        return false;
      }
    } catch (e, stackTrace) {
      debugPrint('========== UPLOAD ATTACHMENT EXCEPTION ==========');
      debugPrint('Exception: $e');
      debugPrint('Stack trace: $stackTrace');
      _showError(t('upload_error', fallback: "Upload error: $e"));
      debugPrint('========== UPLOAD ATTACHMENT FAILED ==========');
      return false;
    }
  }

  // ---------------- AUTO UPLOAD WHEN FILES ARE SELECTED ----------------
  Future<void> _autoUploadSelectedFiles(List<File> files) async {
    debugPrint('========== AUTO UPLOAD SELECTED FILES START ==========');
    debugPrint('Number of files to upload: ${files.length}');

    if (files.isEmpty) {
      debugPrint('No files to upload');
      return;
    }

    setState(() {
      isUploading = true;
    });

    int successCount = 0;
    for (int i = 0; i < files.length; i++) {
      debugPrint('Uploading file ${i + 1}/${files.length}');
      final success = await _uploadAttachment(files[i]);
      if (success) {
        successCount++;
        debugPrint('File ${i + 1} uploaded successfully');
      } else {
        debugPrint('File ${i + 1} upload failed');
      }
    }

    setState(() {
      isUploading = false;
    });

    debugPrint('Upload summary: $successCount/${files.length} files uploaded successfully');

    if (successCount > 0) {
      _showSuccess(t('files_uploaded_success', fallback: "$successCount file(s) uploaded successfully!"));
    }
    debugPrint('========== AUTO UPLOAD SELECTED FILES END ==========');
  }

  // ---------------- DELETE UPLOADED FILE ----------------
  void _deleteUploadedFile(int index) {
    debugPrint('========== DELETE UPLOADED FILE ==========');
    debugPrint('Deleting file at index: $index');

    if (index >= 0 && index < uploadedFiles.length) {
      final file = uploadedFiles[index];
      debugPrint('File to delete: ${file["original_name"]}');
      debugPrint('Is existing file: ${file["is_new"] == "0"}');

      final isExistingFile = file["is_new"] == "0";

      if (isExistingFile) {
        debugPrint('Showing confirmation dialog for existing file');
        // For existing files, show confirmation dialog
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(t('remove_file', fallback: "Remove File?")),
            content: Text(t('confirm_remove_file', fallback: "Are you sure you want to remove ${file["original_name"]} from this proposal?")),
            actions: [
              TextButton(
                onPressed: () {
                  debugPrint('User cancelled deletion');
                  Navigator.pop(context);
                },
                child: Text(t('cancel', fallback: "Cancel")),
              ),
              TextButton(
                onPressed: () {
                  debugPrint('User confirmed deletion');
                  setState(() {
                    uploadedFiles.removeAt(index);
                  });
                  Navigator.pop(context);
                  _showSuccess(t('file_removed_from_proposal', fallback: "File removed from proposal"));
                  debugPrint('File removed, remaining files: ${uploadedFiles.length}');
                },
                child: Text(t('remove', fallback: "Remove"), style: const TextStyle(color: Colors.red)),
              ),
            ],
          ),
        );
      } else {
        // For new files, just remove
        debugPrint('Removing new file without confirmation');
        setState(() {
          uploadedFiles.removeAt(index);
        });
        _showSuccess(t('file_removed', fallback: "File removed"));
        debugPrint('File removed, remaining files: ${uploadedFiles.length}');
      }
    }
    debugPrint('========== DELETE UPLOADED FILE END ==========');
  }

  // ---------------- FILE PICKER ----------------
  Future<void> _pickFiles() async {
    debugPrint('========== PICK FILES START ==========');
    debugPrint('Current file count: ${uploadedFiles.length}/5');

    if (uploadedFiles.length >= 5) {
      debugPrint('Maximum files reached, cannot add more');
      _showError(t('max_files_allowed', fallback: "Maximum 5 files allowed"));
      return;
    }

    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.any,
      );

      if (result != null) {
        debugPrint('Files picked: ${result.files.length}');
        for (int i = 0; i < result.files.length; i++) {
          debugPrint('File ${i + 1}: ${result.files[i].name}, Size: ${result.files[i].size} bytes');
        }

        final files = result.paths.map((e) => File(e!)).toList();
        await _autoUploadSelectedFiles(files);
      } else {
        debugPrint('User cancelled file picker');
      }
    } catch (e, stackTrace) {
      debugPrint('ERROR picking files: $e');
      debugPrint('Stack trace: $stackTrace');
      _showError(t('error_picking_files', fallback: "Error picking files: $e"));
    }
    debugPrint('========== PICK FILES END ==========');
  }

  // ---------------- CHECK IF SUBMIT IS ENABLED ----------------
  bool _isSubmitEnabled() {
    final description = _textController.text.trim();
    final isEnabled = description.isNotEmpty &&
        description.length >= 10 &&
        !isUploading &&
        !_isSubmitting;

    debugPrint('Submit enabled check:');
    debugPrint('  - Description: "$description" (length: ${description.length})');
    debugPrint('  - Description not empty: ${description.isNotEmpty}');
    debugPrint('  - Description length >= 10: ${description.length >= 10}');
    debugPrint('  - Not uploading: ${!isUploading}');
    debugPrint('  - Not submitting: ${!_isSubmitting}');
    debugPrint('  - Result: $isEnabled');

    return isEnabled;
  }

  // ---------------- SEND ADDITIONAL INFORMATION ----------------
  Future<void> _sendAdditionalInformation() async {
    debugPrint('========== SEND ADDITIONAL INFORMATION START ==========');

    if (!_isSubmitEnabled()) {
      debugPrint('Submit not enabled, returning early');
      return;
    }

    final description = _textController.text.trim();
    debugPrint('Description: "$description" (length: ${description.length})');
    debugPrint('Milestone ID: ${widget.milestoneId}');
    debugPrint('Contract ID: ${widget.contractId}');
    debugPrint('Uploaded files count: ${uploadedFiles.length}');
    debugPrint('Uploaded files data: ${json.encode(uploadedFiles)}');

    if (description.isEmpty) {
      debugPrint('ERROR: Description is empty');
      _showError(t('please_enter_information', fallback: "Please enter additional information"));
      return;
    }

    if (description.length < 10) {
      debugPrint('ERROR: Description too short (${description.length} chars, need 10)');
      _showError(t('provide_more_details', fallback: "Please provide more detailed information (minimum 10 characters)"));
      return;
    }

    if (isUploading) {
      debugPrint('ERROR: Still uploading files');
      _showError(t('wait_for_upload', fallback: "Please wait for file uploads to complete"));
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = '';
    });

    try {
      final requestData = {
        'milestone_id': widget.milestoneId,
        'contract_id': widget.contractId,
        'details': description,
        'projectfile': json.encode(uploadedFiles),
        'is_additional': '1',
      };

      debugPrint('Request data:');
      debugPrint('  - milestone_id: ${requestData['milestone_id']}');
      debugPrint('  - contract_id: ${requestData['contract_id']}');
      debugPrint('  - details length: ${(requestData['details'] as String).length}');
      debugPrint('  - projectfile (encoded): ${requestData['projectfile']}');
      debugPrint('  - is_additional: ${requestData['is_additional']}');

      debugPrint('Calling API: /workroom/negotiation_send_request');
      final response = await AuthUser().callApi(
        method: "CUSTOM_POST",
        api: "/workroom/negotiation_send_request",
        requireAuth: true,
        data: requestData,
      );

      debugPrint('API Response Type: ${response.runtimeType}');
      debugPrint('API Response: $response');

      if (response is Map<String, dynamic>) {
        debugPrint('Response status: ${response["status"]}');
        debugPrint('Response message: ${response["message"]}');
        debugPrint('All response keys: ${response.keys}');

        if (response["status"] == 1) {
          debugPrint('SUCCESS: Additional information submitted successfully');
          _showSuccess(t('additional_info_submitted', fallback: "Additional information submitted successfully!"));
          await Future.delayed(const Duration(milliseconds: 500));
          debugPrint('Closing bottom sheet with success');
          Navigator.pop(context, true); // Return true to indicate success
        } else {
          debugPrint('ERROR: API returned status ${response["status"]}');
          final errorMsg = response["message"] ?? t('failed_to_submit', fallback: 'Failed to submit additional information');
          debugPrint('Error message: $errorMsg');
          setState(() {
            _errorMessage = errorMsg;
            _isSubmitting = false;
          });
        }
      } else {
        debugPrint('ERROR: Response is not a Map, type: ${response.runtimeType}');
        setState(() {
          _errorMessage = t('invalid_response_format', fallback: 'Invalid response format from server');
          _isSubmitting = false;
        });
      }
    } catch (e, stackTrace) {
      debugPrint('========== EXCEPTION IN SEND ADDITIONAL INFORMATION ==========');
      debugPrint('Exception type: ${e.runtimeType}');
      debugPrint('Exception: $e');
      debugPrint('Stack trace: $stackTrace');
      setState(() {
        _errorMessage = t('network_error', fallback: 'Network error. Please try again.');
        _isSubmitting = false;
      });
    }
    debugPrint('========== SEND ADDITIONAL INFORMATION END ==========');
  }

  void _showError(String message) {
    debugPrint('Showing error snackbar: $message');
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showSuccess(String message) {
    debugPrint('Showing success snackbar: $message');
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('========== BUILDING ADDITIONAL INFO BOTTOM SHEET ==========');
    final screenHeight = MediaQuery.of(context).size.height;
    final maxHeight = screenHeight * 0.85;
    debugPrint('Screen height: $screenHeight, Max height: $maxHeight');

    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Drag handle
              Center(
                child: Container(
                  margin: const EdgeInsets.only(bottom: 15),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Header with close button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    t('additional_information', fallback: 'Additional Information'),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF111827),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      debugPrint('Close button pressed');
                      Navigator.pop(context);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              // Error message
              if (_errorMessage.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 15),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFEE2E2)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline_rounded, color: Color(0xFFEF4444), size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage,
                          style: const TextStyle(color: Color(0xFFEF4444), fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),

              // Description
              Text(
                t('additional_info_description', fallback: 'Provide any additional information, evidence, or clarifications that support your case. This information will be reviewed and added to the case file.'),
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.black54,
                  fontWeight: FontWeight.w500,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 18),

              // Text Field with character count
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _textController,
                    maxLines: 5,
                    maxLength: _maxCharacters,
                    style: const TextStyle(fontSize: 14, color: Color(0xFF111827), fontWeight: FontWeight.w500),
                    decoration: InputDecoration(
                      hintText: t('type_additional_info_hint', fallback: 'Type your additional information here...'),
                      hintStyle: const TextStyle(color: Colors.black38, fontSize: 14),
                      counterText: "",
                      fillColor: const Color(0xFFF9FAFB),
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                      ),
                      contentPadding: const EdgeInsets.all(16),
                    ),
                    onChanged: (value) {
                      debugPrint('Text field changed: length ${value.length}');
                    },
                  ),
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      t('characters_count', fallback: '$_characterCount/$_maxCharacters characters'),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: _characterCount > _maxCharacters ? const Color(0xFFEF4444) : Colors.black38,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              // Attachments Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    t('attachments', fallback: 'Attachments'),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF111827),
                    ),
                  ),
                  Text(
                    t('files_count', fallback: '${uploadedFiles.length}/5 files'),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.black38,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // Upload button and loading indicator
              if (isUploading)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        t('uploading_files', fallback: 'Uploading files...'),
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),

              // Attachments Grid
              if (uploadedFiles.isNotEmpty) ...[
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1,
                  ),
                  itemCount: uploadedFiles.length,
                  itemBuilder: (context, index) {
                    final file = uploadedFiles[index];
                    final fileName = file["original_name"] ?? t('file', fallback: "file_$index");
                    final fileType = file["file_type"] ?? "";

                    return Stack(
                      children: [
                        Container(
                          width: double.infinity,
                          height: double.infinity,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF9FAFB),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE5E7EB)),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _getFileIcon(fileType),
                                size: 28,
                                color: AppColors.primary,
                              ),
                              const SizedBox(height: 6),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 6),
                                child: Text(
                                  _truncateFileName(fileName),
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF374151),
                                  ),
                                  maxLines: 2,
                                  textAlign: TextAlign.center,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          top: 5,
                          right: 5,
                          child: GestureDetector(
                            onTap: () => _deleteUploadedFile(index),
                            child: Container(
                              padding: const EdgeInsets.all(3),
                              decoration: const BoxDecoration(
                                color: Color(0xFFEF4444),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close_rounded,
                                size: 12,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 12),
              ],

              // Add Attachment Button
              if (uploadedFiles.length < 5)
                GestureDetector(
                  onTap: isUploading || _isSubmitting ? null : _pickFiles,
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isUploading || _isSubmitting
                          ? const Color(0xFFF3F4F6)
                          : const Color(0xFFF9FAFB),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFFD1D5DB),
                        style: BorderStyle.solid,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.cloud_upload_outlined,
                          size: 20,
                          color: isUploading || _isSubmitting
                              ? Colors.black26
                              : AppColors.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          t('add_attachment', fallback: 'Add Attachment (${uploadedFiles.length}/5)'),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isUploading || _isSubmitting
                                ? Colors.black26
                                : AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              const SizedBox(height: 22),

              // Buttons
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton(
                        onPressed: _isSubmitting ? null : () {
                          debugPrint('Cancel button pressed');
                          Navigator.pop(context);
                        },
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFD1D5DB)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          t('cancel', fallback: 'Cancel'),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF374151),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _isSubmitEnabled() && !_isSubmitting
                            ? _sendAdditionalInformation
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.5),
                          elevation: 0,
                          shadowColor: AppColors.primary.withValues(alpha: 0.2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: _isSubmitting
                            ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                            : Text(
                          t('submit', fallback: 'Submit'),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getFileIcon(String fileType) {
    debugPrint('Getting icon for file type: $fileType');
    if (fileType.contains('image')) {
      return Icons.image_rounded;
    } else if (fileType.contains('pdf')) {
      return Icons.picture_as_pdf_rounded;
    } else if (fileType.contains('word') || fileType.contains('doc')) {
      return Icons.description_rounded;
    } else if (fileType.contains('excel') || fileType.contains('sheet')) {
      return Icons.table_chart_rounded;
    } else if (fileType.contains('video')) {
      return Icons.video_file_rounded;
    } else if (fileType.contains('audio')) {
      return Icons.audio_file_rounded;
    } else if (fileType.contains('zip') || fileType.contains('rar')) {
      return Icons.folder_zip_rounded;
    } else {
      return Icons.insert_drive_file_rounded;
    }
  }

  String _truncateFileName(String fileName) {
    if (fileName.length <= 15) return fileName;
    final extension = fileName.split('.').last;
    final nameWithoutExtension = fileName.substring(0, fileName.lastIndexOf('.'));
    final truncatedName = nameWithoutExtension.length > 12
        ? '${nameWithoutExtension.substring(0, 12)}...'
        : nameWithoutExtension;
    return '$truncatedName.$extension';
  }
}