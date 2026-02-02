import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:upwrkz/Utils/auth_user.dart';
import 'package:upwrkz/core/constants/colors.dart';

class CaseChatBottomSheet extends StatefulWidget {
  final String caseId;
  final List<dynamic> submissions;
  final Map<String, dynamic>? contractDetails;
  final String disputeAmount;

  const CaseChatBottomSheet({
    Key? key,
    required this.caseId,
    this.submissions = const [],
    this.contractDetails,
    required this.disputeAmount,
  }) : super(key: key);

  @override
  State<CaseChatBottomSheet> createState() => _CaseChatBottomSheetState();
}

class _CaseChatBottomSheetState extends State<CaseChatBottomSheet> {
  final TextEditingController _messageController = TextEditingController();
  List<Map<String, dynamic>> uploadedFiles = [];
  List<Map<String, dynamic>> localMessages = [];
  bool isUploading = false;
  bool _isSending = false;
  String _errorMessage = '';
  String _currentMemberId = '';

  @override
  void initState() {
    super.initState();
    _initializeCurrentUser();
    // Initialize with API submissions
    localMessages = List.from(widget.submissions);
  }

  Future<void> _initializeCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final memberId = prefs.getString("member_id") ?? '';
    setState(() {
      _currentMemberId = memberId;
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  // Get user info based on submitted_by
  Map<String, dynamic>? _getUserInfo(String submittedById) {
    final ownerId = widget.contractDetails?['owner_id']?.toString();
    final contractorId = widget.contractDetails?['contractor_id']?.toString();
    
    if (submittedById == ownerId) {
      return widget.contractDetails?['owner'];
    } else if (submittedById == contractorId) {
      return widget.contractDetails?['contractor'];
    }
    return null;
  }

  // Check if message is from current user
  bool _isFromMe(String submittedById) {
    return submittedById == _currentMemberId;
  }

  // ---------------- ATTACHMENT UPLOAD FUNCTION ----------------
  Future<bool> _uploadAttachment(File file) async {
    try {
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
          final uploadedFileData = {
            "name": uploadResponse["original_name"]?.toString() ?? file.path.split('/').last,
            "file": uploadResponse["file_name"]?.toString() ?? "",
            "file_url": "",
            "is_new": "1",
          };
          
          setState(() {
            uploadedFiles.add(uploadedFileData);
          });
          
          _showSuccess("File uploaded: ${uploadResponse["original_name"] ?? file.path.split('/').last}");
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

  // ---------------- AUTO UPLOAD WHEN FILES ARE SELECTED ----------------
  Future<void> _autoUploadSelectedFiles(List<File> files) async {
    if (files.isEmpty) return;
    
    setState(() {
      isUploading = true;
    });
    
    int successCount = 0;
    for (var file in files) {
      final success = await _uploadAttachment(file);
      if (success) successCount++;
    }
    
    setState(() {
      isUploading = false;
    });
    
    if (successCount > 0) {
      _showSuccess("$successCount file(s) uploaded successfully!");
    }
  }

  // ---------------- DELETE UPLOADED FILE ----------------
  void _deleteUploadedFile(int index) {
    if (index >= 0 && index < uploadedFiles.length) {
      final file = uploadedFiles[index];
      setState(() {
        uploadedFiles.removeAt(index);
      });
      _showSuccess("File removed");
    }
  }

  // ---------------- FILE PICKER ----------------
  Future<void> _pickFiles() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.any,
    );
    if (result != null) {
      final files = result.paths.map((e) => File(e!)).toList();
      await _autoUploadSelectedFiles(files);
    }
  }

  // ---------------- ADD MESSAGE LOCALLY ----------------
  void _addMessageLocally(String message, List<Map<String, dynamic>> attachments) {
    final now = DateTime.now();
    final formattedDate = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}";
    
    final newMessage = {
      "submission_id": "local_${DateTime.now().millisecondsSinceEpoch}",
      "contract_milestone_id": widget.contractDetails?['contract_milestone_id']?.toString() ?? "",
      "submission_description": message,
      "submission_attachment": attachments.isNotEmpty ? attachments : null,
      "submission_date": formattedDate,
      "is_approved": "0",
      "commission_amount": "0.00",
      "owner_amount": "0.00",
      "contractor_amount": "0.00",
      "submitted_by": _currentMemberId,
      "is_additional": "0",
      "is_local": true, // Mark as local message
    };
    
    setState(() {
      localMessages.insert(0, newMessage); // Add at beginning
    });
  }

  // ---------------- SEND MESSAGE ----------------
  Future<void> _sendMessage() async {
    final message = _messageController.text.trim();
    
    if (message.isEmpty && uploadedFiles.isEmpty) {
      _showError("Please enter a message or attach a file");
      return;
    }

    // Add message locally first
    _addMessageLocally(message, List.from(uploadedFiles));

    setState(() {
      _isSending = true;
      _errorMessage = '';
    });

    try {
      // Prepare file data
      final fileData = uploadedFiles.map((file) {
        return {
          'name': file['name'],
          'file': file['file'],
          'is_new': file['is_new'] ?? '1',
        };
      }).toList();

      final milestoneId = widget.contractDetails?['contract_milestone_id']?.toString() ?? '';
      final contractId = widget.contractDetails?['contract_id']?.toString() ?? '';

      final response = await AuthUser().callApi(
        method: "CUSTOM_POST",
        api: "/workroom/negotiation_send_request",
        requireAuth: true,
        data: {
          'milestone_id': milestoneId,
          'contract_id': contractId,
          'details': message,
          'projectfile': json.encode(fileData),
          'is_additional': '0',
        },
      );
      
      print('Send Message Response: $response');
      
      if (response is Map<String, dynamic> && response["status"] == 1) {
        _showSuccess("Message sent successfully!");
        _messageController.clear();
        setState(() {
          uploadedFiles.clear();
          _isSending = false;
          
          // Update the local message to mark as sent to API
          if (localMessages.isNotEmpty && localMessages[0]['is_local'] == true) {
            localMessages[0]['is_local'] = false;
          }
        });
        
      } else {
        setState(() {
          _errorMessage = response["message"] ?? 'Failed to send message';
          _isSending = false;
          
          // Remove the local message if API failed
          if (localMessages.isNotEmpty && localMessages[0]['is_local'] == true) {
            localMessages.removeAt(0);
          }
        });
      }
    } catch (e) {
      print("Error sending message: $e");
      setState(() {
        _errorMessage = 'Network error. Please try again.';
        _isSending = false;
        
        // Keep the local message on network error (user can retry)
      });
    }
  }

  // ---------------- OPEN IMAGE IN BROWSER ----------------
  Future<void> _openImageInBrowser(String imageUrl) async {
    if (await canLaunchUrl(Uri.parse(imageUrl))) {
      await launchUrl(
        Uri.parse(imageUrl),
        mode: LaunchMode.externalApplication,
      );
    } else {
      _showError("Could not open image");
    }
  }

  void _showError(String message) {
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
    final screenHeight = MediaQuery.of(context).size.height;
    final maxHeight = screenHeight * 0.85;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.grey.shade900 : Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            spreadRadius: 0,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        children: [
          /// Drag handle
          Container(
            margin: const EdgeInsets.only(top: 8, bottom: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade400,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          /// Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.message_rounded,
                            size: 20,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Resolution Center',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: isDarkMode ? Colors.grey.shade300 : Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Case #${widget.caseId}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDarkMode ? Colors.white : Colors.black,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade100,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close,
                      size: 20,
                      color: isDarkMode ? Colors.grey.shade300 : Colors.grey.shade700,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Show other party info
          if (_currentMemberId.isNotEmpty)
            _buildOtherPartyInfo(isDarkMode),

          // Error message
          if (_errorMessage.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorMessage,
                        style: const TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Uploading indicator
          if (isUploading)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Uploading files...',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),

          // Uploaded files preview
          if (uploadedFiles.isNotEmpty)
            SizedBox(
              height: 80,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                itemCount: uploadedFiles.length,
                itemBuilder: (context, index) {
                  final file = uploadedFiles[index];
                  final fileName = file["name"] ?? "file_$index";
                  
                  return Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _getFileIcon(fileName),
                          size: 16,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(width: 6),
                        SizedBox(
                          width: 80,
                          child: Text(
                            _truncateFileName(fileName),
                            style: TextStyle(
                              fontSize: 10,
                              color: isDarkMode ? Colors.white : Colors.black,
                              overflow: TextOverflow.ellipsis,
                            ),
                            maxLines: 1,
                          ),
                        ),
                        const SizedBox(width: 4),
                        GestureDetector(
                          onTap: () => _deleteUploadedFile(index),
                          child: Icon(
                            Icons.close,
                            size: 12,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: ListView(
                reverse: true, // Show newest messages at bottom
                children: [
                  // Submission messages (reverse order for better UX)
                  ...localMessages.reversed.map((submission) {
                    final submittedById = submission['submitted_by']?.toString() ?? '';
                    final userInfo = _getUserInfo(submittedById);
                    final isFromMe = _isFromMe(submittedById);
                    final message = submission['submission_description']?.toString() ?? '';
                    final date = submission['submission_date']?.toString() ?? '';
                    final attachments = submission['submission_attachment'];
                    final isAdditional = submission['is_additional'] == '1';
                    final isLocal = submission['is_local'] == true;

                    return _buildMessageBubble(
                      context: context,
                      message: message,
                      date: date,
                      attachments: attachments,
                      isFromMe: isFromMe,
                      isAdditional: isAdditional,
                      isLocal: isLocal,
                      userInfo: userInfo,
                      isDarkMode: isDarkMode,
                    );
                  }).toList(),
                  
                  // System Message (at the bottom)
                  _buildSystemMessage(isDarkMode),
                ],
              ),
            ),
          ),

          /// Message Input Area
          Container(
            margin: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: isDarkMode ? Colors.grey.shade800 : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 12,
                  spreadRadius: 0,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                // File attachments preview
                if (uploadedFiles.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isDarkMode ? Colors.grey.shade900 : Colors.grey.shade50,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(16),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.attach_file, size: 14, color: Colors.grey.shade600),
                        const SizedBox(width: 6),
                        Text(
                          '${uploadedFiles.length} file(s) attached',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                
                Row(
                  children: [
                    /// Attachment Button
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: IconButton(
                        onPressed: isUploading || _isSending ? null : _pickFiles,
                        icon: Icon(
                          Icons.attach_file_rounded,
                          color: isUploading || _isSending ? Colors.grey.shade400 : Colors.grey.shade600,
                          size: 22,
                        ),
                      ),
                    ),

                    /// Text Field
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: TextField(
                          controller: _messageController,
                          enabled: !isUploading && !_isSending,
                          decoration: InputDecoration(
                            hintText: 'Type your message...',
                            hintStyle: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 16,
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          style: TextStyle(
                            fontSize: 16,
                            color: isDarkMode ? Colors.white : Colors.black,
                          ),
                          maxLines: 5,
                          minLines: 1,
                        ),
                      ),
                    ),

                    /// Send Button
                    Container(
                      margin: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: (_messageController.text.isNotEmpty || uploadedFiles.isNotEmpty) && !isUploading && !_isSending
                            ? AppColors.primary
                            : AppColors.primary.withOpacity(0.5),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.3),
                            blurRadius: 8,
                            spreadRadius: 0,
                          ),
                        ],
                      ),
                      child: IconButton(
                        onPressed: (_messageController.text.isNotEmpty || uploadedFiles.isNotEmpty) && !isUploading && !_isSending
                            ? _sendMessage
                            : null,
                        icon: _isSending
                            ? SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(
                                Icons.send_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          /// Bottom Safe Area
          SizedBox(
            height: MediaQuery.of(context).padding.bottom > 0
                ? MediaQuery.of(context).padding.bottom
                : 12,
          ),
        ],
      ),
    );
  }

  Widget _buildOtherPartyInfo(bool isDarkMode) {
    final ownerId = widget.contractDetails?['owner_id']?.toString();
    final contractorId = widget.contractDetails?['contractor_id']?.toString();
    
    // Determine who is the other party
    Map<String, dynamic>? otherPartyInfo;
    String otherPartyRole = '';
    
    if (_currentMemberId == ownerId) {
      otherPartyInfo = widget.contractDetails?['contractor'];
      otherPartyRole = 'Freelancer';
    } else if (_currentMemberId == contractorId) {
      otherPartyInfo = widget.contractDetails?['owner'];
      otherPartyRole = 'Client';
    }
    
    if (otherPartyInfo == null) return const SizedBox();
    
    final otherPartyName = otherPartyInfo['member_name']?.toString() ?? 'Unknown User';
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade200,
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300,
              child: Text(
                _getUserInitials(otherPartyName),
                style: TextStyle(
                  fontSize: 14,
                  color: isDarkMode ? Colors.grey.shade300 : Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Chatting with',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade500,
                    ),
                  ),
                  Text(
                    otherPartyName,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDarkMode ? Colors.white : Colors.black,
                    ),
                  ),
                  Text(
                    otherPartyRole,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSystemMessage(bool isDarkMode) {
    return Align(
      alignment: Alignment.center,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.8,
        ),
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 14,
                  color: Colors.grey.shade500,
                ),
                const SizedBox(width: 6),
                Text(
                  'System Message',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade500,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDarkMode ? Colors.grey.shade900 : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade200,
                ),
              ),
              child: Text(
                'This is a private chat for dispute resolution. All messages will be recorded as part of the case file.',
                style: TextStyle(
                  fontSize: 14,
                  color: isDarkMode ? Colors.white : Colors.black87,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble({
    required BuildContext context,
    required String message,
    required String date,
    required dynamic attachments,
    required bool isFromMe,
    required bool isAdditional,
    required bool isLocal,
    required Map<String, dynamic>? userInfo,
    required bool isDarkMode,
  }) {
    final formattedDate = _formatDate(date);
    final userName = userInfo?['member_name']?.toString() ?? 'Unknown User';
    final userInitials = _getUserInitials(userName);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: isFromMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: <Widget>[
          // Message Bubble
          Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.8,
            ),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isFromMe
                  ? (isLocal ? AppColors.primary.withOpacity(0.6) : AppColors.primary.withOpacity(0.9))
                  : (isDarkMode ? Colors.grey.shade800 : Colors.grey.shade100),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(isFromMe ? 16 : 4),
                topRight: Radius.circular(isFromMe ? 4 : 16),
                bottomLeft: const Radius.circular(16),
                bottomRight: const Radius.circular(16),
              ),
              border: isLocal 
                  ? Border.all(color: AppColors.primary.withOpacity(0.3), width: 1)
                  : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Attachments - Images displayed in actual size
                if (attachments != null && attachments is List && attachments.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var attachment in (attachments as List))
                        _buildAttachmentWidget(attachment, isFromMe, isDarkMode),
                      const SizedBox(height: 8),
                    ],
                  ),
                
                // Message text
                if (message.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: (attachments != null && (attachments as List).isNotEmpty) ? 8 : 0,
                    ),
                    child: Text(
                      message,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: isFromMe ? Colors.white : (isDarkMode ? Colors.white : Colors.black87),
                        height: 1.4,
                      ),
                    ),
                  ),
                
                // Date and sending status
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      formattedDate,
                      style: TextStyle(
                        fontSize: 11,
                        color: isFromMe ? Colors.white70 : Colors.grey.shade500,
                      ),
                    ),
                    if (isLocal)
                      Row(
                        children: [
                          SizedBox(
                            width: 10,
                            height: 10,
                            child: CircularProgressIndicator(
                              strokeWidth: 1,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Sending...',
                            style: TextStyle(
                              fontSize: 9,
                              color: Colors.white70,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),

          // User info (below message) - Only show for other party's messages
          if (!isFromMe)
            Padding(
              padding: EdgeInsets.only(
                top: 4,
                left: isFromMe ? 0 : 8,
                right: isFromMe ? 8 : 0,
              ),
              child: Row(
                mainAxisAlignment: isFromMe ? MainAxisAlignment.end : MainAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: isFromMe 
                        ? AppColors.primary.withOpacity(0.3)
                        : (isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300),
                    child: Text(
                      userInitials,
                      style: TextStyle(
                        fontSize: 10,
                        color: isFromMe ? Colors.white : (isDarkMode ? Colors.grey.shade300 : Colors.white),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    userName,
                    style: TextStyle(
                      fontSize: 12,
                      color: isFromMe ? AppColors.primary : (isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          // For my messages, show "Me" label
          else if (isFromMe)
            Padding(
              padding: EdgeInsets.only(
                top: 4,
                left: isFromMe ? 0 : 8,
                right: isFromMe ? 8 : 0,
              ),
              child: Row(
                mainAxisAlignment: isFromMe ? MainAxisAlignment.end : MainAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: AppColors.primary.withOpacity(0.3),
                    child: Text(
                      _getUserInitials(userName),
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Me',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAttachmentWidget(Map<String, dynamic> attachment, bool isFromMe, bool isDarkMode) {
    final fileName = attachment['name']?.toString() ?? '';
    final fileUrl = attachment['file_url']?.toString() ?? '';
    final isImage = _isImageFile(fileName);

    if (isImage && fileUrl.isNotEmpty) {
      // Image attachment - show in actual size
      return GestureDetector(
        onTap: () => _openImageInBrowser(fileUrl),
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image preview
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  fileUrl,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      height: 150,
                      decoration: BoxDecoration(
                        color: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                              : null,
                        ),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 100,
                      decoration: BoxDecoration(
                        color: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.broken_image,
                          color: Colors.grey.shade500,
                          size: 40,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 4),
              // File name
              Text(
                fileName,
                style: TextStyle(
                  fontSize: 12,
                  color: isFromMe ? Colors.white70 : Colors.grey.shade600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      );
    } else {
      // Non-image attachment
      return GestureDetector(
        onTap: fileUrl.isNotEmpty ? () => _openImageInBrowser(fileUrl) : null,
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isFromMe 
                ? Colors.white.withOpacity(0.2) 
                : Colors.grey.shade200,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _getFileIcon(fileName),
                size: 16,
                color: isFromMe ? Colors.white70 : Colors.grey.shade600,
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 150,
                child: Text(
                  fileName,
                  style: TextStyle(
                    fontSize: 12,
                    color: isFromMe ? Colors.white70 : Colors.grey.shade700,
                    overflow: TextOverflow.ellipsis,
                  ),
                  maxLines: 1,
                ),
              ),
              if (fileUrl.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Icon(
                    Icons.open_in_new,
                    size: 12,
                    color: isFromMe ? Colors.white70 : Colors.grey.shade600,
                  ),
                ),
            ],
          ),
        ),
      );
    }
  }

  bool _isImageFile(String fileName) {
    final lowerCaseName = fileName.toLowerCase();
    return lowerCaseName.endsWith('.jpg') ||
           lowerCaseName.endsWith('.jpeg') ||
           lowerCaseName.endsWith('.png') ||
           lowerCaseName.endsWith('.gif') ||
           lowerCaseName.endsWith('.bmp') ||
           lowerCaseName.endsWith('.webp');
  }

  String _getUserInitials(String userName) {
    final parts = userName.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (userName.isNotEmpty) {
      return userName.substring(0, 1).toUpperCase();
    }
    return '?';
  }

  String _formatDate(String dateString) {
    try {
      if (dateString.isEmpty) return '';
      
      final parts = dateString.split(' ');
      if (parts.isNotEmpty) {
        final datePart = parts[0];
        final timePart = parts.length > 1 ? parts[1].substring(0, 5) : '';
        
        final dateParts = datePart.split('-');
        if (dateParts.length >= 3) {
          return '${dateParts[2]}/${dateParts[1]}/${dateParts[0].substring(2)} ${timePart.isNotEmpty ? 'at $timePart' : ''}'.trim();
        }
      }
      
      return dateString;
    } catch (e) {
      return dateString;
    }
  }

  IconData _getFileIcon(String fileName) {
    if (fileName.toLowerCase().endsWith('.pdf')) {
      return Icons.picture_as_pdf;
    } else if (_isImageFile(fileName)) {
      return Icons.image;
    } else if (fileName.toLowerCase().endsWith('.doc') || 
               fileName.toLowerCase().endsWith('.docx')) {
      return Icons.description;
    } else if (fileName.toLowerCase().endsWith('.xls') || 
               fileName.toLowerCase().endsWith('.xlsx')) {
      return Icons.table_chart;
    } else if (fileName.toLowerCase().endsWith('.zip') || 
               fileName.toLowerCase().endsWith('.rar')) {
      return Icons.folder_zip;
    } else {
      return Icons.insert_drive_file;
    }
  }

  String _truncateFileName(String fileName) {
    if (fileName.length <= 20) return fileName;
    final extension = fileName.split('.').last;
    final nameWithoutExtension = fileName.substring(0, fileName.lastIndexOf('.'));
    final truncatedName = nameWithoutExtension.length > 15 
        ? '${nameWithoutExtension.substring(0, 15)}...'
        : nameWithoutExtension;
    return '$truncatedName.$extension';
  }
}