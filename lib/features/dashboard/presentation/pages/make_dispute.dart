import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:upwrkz/Utils/auth_user.dart';
import 'package:upwrkz/core/constants/colors.dart';

class MakeDispute extends StatefulWidget {
 
  const MakeDispute({
    super.key,
  });
  
  get milestoneId => null;
  
  get projectId => null;
  
  get otherPartyId => null;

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
          
          _showSuccess("File uploaded: ${uploadResponse["original_name"] ?? platformFile.name}");
          return true;
        } else {
          _showError("Invalid upload response format");
          return false;
        }
      } else {
        _showError("Upload failed: ${response?["message"] ?? "Unknown error"}");
        return false;
      }
    } catch (e) {
      _showError("Upload error: $e");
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
      _showSuccess("$successCount file(s) uploaded successfully!");
    }
  }

  void _deleteUploadedFile(int index) {
    if (index >= 0 && index < uploadedFiles.length) {
      final file = uploadedFiles[index];
      
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: AppColors.backgroundColor,
          title: Text("Remove File?", style: TextStyle(color: AppColors.primary)),
          content: Text("Are you sure you want to remove ${file["original_name"]} from this dispute?",
              style: TextStyle(color: AppColors.primary.withOpacity(0.8))),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel", style: TextStyle(color: AppColors.primary)),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  uploadedFiles.removeAt(index);
                });
                Navigator.pop(context);
                _showSuccess("File removed from dispute");
              },
              child: Text("Remove", style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      );
    }
  }

  void _removeAttachment(int index) {
    setState(() {
      _attachments.removeAt(index);
    });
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

      // Prepare attachments data for API
      List<String> attachmentNames = [];
      for (var file in uploadedFiles) {
        if (file["file_name"] != null && file["file_name"].toString().isNotEmpty) {
          attachmentNames.add(file["file_name"].toString());
        }
      }

      // Prepare the dispute data
      final Map<String, dynamic> disputeData = {
        "milestone_id": widget.milestoneId,
        "project_id": widget.projectId,
        "other_party_id": widget.otherPartyId,
        "dispute_reason": _descriptionController.text,
        "attachments": attachmentNames,
      };

      print("Submitting dispute data: $disputeData");

      // Call API to submit dispute
      final response = await AuthUser().callApi(
        method: "POST",
        api: "/submit_dispute", // Update with your actual dispute API endpoint
        requireAuth: true,
        data: disputeData,
      );

      if (response is Map<String, dynamic>) {
        if (response["status"] == 1) {
          // Success
          _showSuccess("Dispute submitted successfully!");
          
          // Show success dialog
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              backgroundColor: AppColors.backgroundColor,
              title: Text('Dispute Submitted', style: TextStyle(color: AppColors.primary)),
              content: Text(
                'Your dispute has been submitted successfully. Our team will review it within 24-48 hours.',
                style: TextStyle(color: AppColors.primary.withOpacity(0.8)),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context); // Close dialog
                    Navigator.pop(context); // Go back to previous screen
                  },
                  child: Text('OK', style: TextStyle(color: AppColors.primary)),
                ),
              ],
            ),
          );
          
        } else {
          // API returned error
          _showError(response["message"] ?? "Failed to submit dispute");
        }
      } else {
        _showError("Invalid response format");
      }
    } catch (e) {
      _showError("Error submitting dispute: $e");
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
      _showError("Please describe the reason for dispute");
      return;
    }

    // Check if files are still uploading
    if (isUploading) {
      _showError("Please wait for files to finish uploading");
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
        title: Text('Dispute', style: TextStyle(color: AppColors.primary)),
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
                        'Important Information',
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
                    '• Please provide clear and detailed explanation\n'
                    '• Include relevant evidence such as screenshots\n'
                    '• Our team will review within 24-48 hours\n'
                    '• Both parties will be notified of the dispute',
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
              'Please Describe the reason',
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
                  hintText: 'Type your reason here...',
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
                'Please describe the reason for dispute',
                style: TextStyle(
                  fontSize: fontSize * 0.8,
                  color: Colors.red,
                ),
              ),
            ],
            
            SizedBox(height: screenHeight * 0.02),
            
            // Attachments Section
            Text(
              'Drag & Drop Attachments',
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
                      isUploading ? 'Uploading...' : 'Drag files here',
                      style: TextStyle(
                        fontSize: fontSize,
                        color: Colors.black.withOpacity(0.7),
                      ),
                    ),
                    if (!isUploading) ...[
                      SizedBox(height: screenHeight * 0.008),
                      Text(
                        'or',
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
                          'Browse Files',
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
                'Supported formats: Images, PDF, Word, Excel (Max 10MB)',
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
                'Uploaded Files (${uploadedFiles.length}):',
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
                            file["original_name"] ?? "Unknown file",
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
                            'Submitting...',
                            style: TextStyle(
                              fontSize: fontSize * 1.1,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      )
                    : Text(
                        'Send Details',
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