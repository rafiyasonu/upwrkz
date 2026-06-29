import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:upwrkz/Utils/auth_user.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/localization/t.dart';

class CaseChatBottomSheet extends StatefulWidget {
  final String caseId;
  final List<dynamic> submissions;
  final Map<String, dynamic>? contractDetails;
  final String disputeAmount;

  const CaseChatBottomSheet({
    super.key,
    required this.caseId,
    this.submissions = const [],
    this.contractDetails,
    required this.disputeAmount,
  });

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
        data: {"from": "bid", "fileinput": file},
      );

      if (response is Map<String, dynamic> && response["status"] == 1) {
        final uploadResponse = response["response"]?["upload_response"];

        if (uploadResponse != null && uploadResponse is Map<String, dynamic>) {
          final uploadedFileData = {
            "name":
                uploadResponse["original_name"]?.toString() ??
                file.path.split('/').last,
            "file": uploadResponse["file_name"]?.toString() ?? "",
            "file_url": "",
            "is_new": "1",
          };

          setState(() {
            uploadedFiles.add(uploadedFileData);
          });

          _showSuccess(
            t(
              'file_uploaded',
              fallback:
                  "File uploaded: ${uploadResponse["original_name"] ?? file.path.split('/').last}",
            ),
          );
          return true;
        } else {
          _showError(
            t(
              'invalid_upload_response',
              fallback: "Invalid upload response format",
            ),
          );
          return false;
        }
      } else {
        _showError(
          t(
            'upload_failed',
            fallback:
                "Upload failed: ${response?["message"] ?? "Unknown error"}",
          ),
        );
        return false;
      }
    } catch (e) {
      _showError(t('upload_error', fallback: "Upload error: $e"));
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
      _showSuccess(
        t(
          'files_uploaded_success',
          fallback: "$successCount file(s) uploaded successfully!",
        ),
      );
    }
  }

  // ---------------- DELETE UPLOADED FILE ----------------
  void _deleteUploadedFile(int index) {
    if (index >= 0 && index < uploadedFiles.length) {
      final file = uploadedFiles[index];
      setState(() {
        uploadedFiles.removeAt(index);
      });
      _showSuccess(t('file_removed', fallback: "File removed"));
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
  void _addMessageLocally(
    String message,
    List<Map<String, dynamic>> attachments,
  ) {
    final now = DateTime.now();
    final formattedDate =
        "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}";

    final newMessage = {
      "submission_id": "local_${DateTime.now().millisecondsSinceEpoch}",
      "contract_milestone_id":
          widget.contractDetails?['contract_milestone_id']?.toString() ?? "",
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
      _showError(
        t(
          'enter_message_or_attachment',
          fallback: "Please enter a message or attach a file",
        ),
      );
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

      final milestoneId =
          widget.contractDetails?['contract_milestone_id']?.toString() ?? '';
      final contractId =
          widget.contractDetails?['contract_id']?.toString() ?? '';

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
        _showSuccess(
          t('message_sent_success', fallback: "Message sent successfully!"),
        );
        _messageController.clear();
        setState(() {
          uploadedFiles.clear();
          _isSending = false;

          // Update the local message to mark as sent to API
          if (localMessages.isNotEmpty &&
              localMessages[0]['is_local'] == true) {
            localMessages[0]['is_local'] = false;
          }
        });
      } else {
        setState(() {
          _errorMessage =
              response["message"] ??
              t('failed_to_send_message', fallback: 'Failed to send message');
          _isSending = false;

          // Remove the local message if API failed
          if (localMessages.isNotEmpty &&
              localMessages[0]['is_local'] == true) {
            localMessages.removeAt(0);
          }
        });
      }
    } catch (e) {
      print("Error sending message: $e");
      setState(() {
        _errorMessage = t(
          'network_error',
          fallback: 'Network error. Please try again.',
        );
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
      _showError(t('could_not_open_image', fallback: "Could not open image"));
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    }
  }

  void _showSuccess(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.green),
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
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 20,
            spreadRadius: 0,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        children: [
          /// Drag handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 10, bottom: 5),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: isDarkMode
                    ? Colors.grey.shade700
                    : const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          /// Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.gavel_rounded,
                            size: 18,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            t(
                              'resolution_center',
                              fallback: 'Resolution Center',
                            ),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: isDarkMode
                                  ? Colors.grey.shade400
                                  : Colors.black54,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        t('case_hash', fallback: 'Case #${widget.caseId}'),
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: isDarkMode
                              ? Colors.white
                              : const Color(0xFF111827),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: isDarkMode
                          ? Colors.grey.shade800
                          : const Color(0xFFF3F4F6),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDarkMode
                            ? Colors.grey.shade700
                            : const Color(0xFFE5E7EB),
                      ),
                    ),
                    child: Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: isDarkMode ? Colors.grey.shade300 : Colors.black54,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Show other party info
          if (_currentMemberId.isNotEmpty) _buildOtherPartyInfo(isDarkMode),

          // Error message
          if (_errorMessage.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFEE2E2)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: Color(0xFFEF4444),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorMessage,
                        style: const TextStyle(
                          color: Color(0xFFEF4444),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Uploading indicator
          if (isUploading)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: Row(
                children: [
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    t('uploading_files', fallback: 'Uploading files...'),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: isDarkMode ? Colors.grey.shade400 : Colors.black54,
                    ),
                  ),
                ],
              ),
            ),

          // Uploaded files preview
          if (uploadedFiles.isNotEmpty)
            SizedBox(
              height: 75,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 6,
                ),
                itemCount: uploadedFiles.length,
                itemBuilder: (context, index) {
                  final file = uploadedFiles[index];
                  final fileName =
                      file["name"] ?? t('file', fallback: "file_$index");

                  return Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isDarkMode
                          ? Colors.grey.shade50
                          : const Color(0xFFF9FAFB),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isDarkMode
                            ? Colors.grey.shade700
                            : const Color(0xFFE5E7EB),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _getFileIcon(fileName),
                          size: 18,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 8),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 80,
                              child: Text(
                                _truncateFileName(fileName),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: isDarkMode
                                      ? Colors.white
                                      : const Color(0xFF374151),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                maxLines: 1,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: () => _deleteUploadedFile(index),
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              color: Color(0xFFEF4444),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              size: 10,
                              color: Colors.white,
                            ),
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
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: ListView(
                reverse: false,
                children: [
                  ...localMessages.reversed.map((submission) {
                    final submittedById =
                        submission['submitted_by']?.toString() ?? '';
                    final userInfo = _getUserInfo(submittedById);
                    final isFromMe = _isFromMe(submittedById);
                    final message =
                        submission['submission_description']?.toString() ?? '';
                    final date =
                        submission['submission_date']?.toString() ?? '';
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
                  }),
                ],
              ),
            ),
          ),

          /// Message Input Area
          Container(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            decoration: BoxDecoration(
              color: isDarkMode ? Colors.grey.shade50 : const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isDarkMode
                    ? Colors.grey.shade700
                    : const Color(0xFFE5E7EB),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  spreadRadius: 0,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    /// Attachment Button
                    Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: IconButton(
                        onPressed: isUploading || _isSending
                            ? null
                            : _pickFiles,
                        icon: Icon(
                          Icons.add_circle_outline_rounded,
                          color: isUploading || _isSending
                              ? Colors.black26
                              : AppColors.primary,
                          size: 24,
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
                            hintText: t(
                              'type_your_message',
                              fallback: 'Type your message...',
                            ),
                            hintStyle: const TextStyle(
                              color: Colors.black38,
                              fontSize: 15,
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 8,
                            ),
                          ),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: isDarkMode
                                ? Colors.white
                                : const Color(0xFF111827),
                          ),
                          maxLines: 5,
                          minLines: 1,
                        ),
                      ),
                    ),

                    /// Send Button
                    Container(
                      margin: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color:
                            (_messageController.text.isNotEmpty ||
                                    uploadedFiles.isNotEmpty) &&
                                !isUploading &&
                                !_isSending
                            ? AppColors.primary
                            : AppColors.primary.withValues(alpha: 0.5),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        onPressed:
                            (_messageController.text.isNotEmpty ||
                                    uploadedFiles.isNotEmpty) &&
                                !isUploading &&
                                !_isSending
                            ? _sendMessage
                            : null,
                        icon: _isSending
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(
                                Icons.send_rounded,
                                color: Colors.white,
                                size: 18,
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
                : 8,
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
      otherPartyRole = t('freelancer', fallback: 'Freelancer');
    } else if (_currentMemberId == contractorId) {
      otherPartyInfo = widget.contractDetails?['owner'];
      otherPartyRole = t('client', fallback: 'Client');
    }

    if (otherPartyInfo == null) return const SizedBox();

    final otherPartyName =
        otherPartyInfo['member_name']?.toString() ??
        t('unknown_user', fallback: 'Unknown User');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDarkMode ? Colors.grey.shade50 : const Color(0xFFEFF6FF),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDarkMode ? Colors.grey.shade700 : const Color(0xFFDBEAFE),
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: isDarkMode
                  ? Colors.grey.shade700
                  : AppColors.primary.withValues(alpha: 0.15),
              child: Text(
                _getUserInitials(otherPartyName),
                style: TextStyle(
                  fontSize: 12,
                  color: isDarkMode ? Colors.grey.shade300 : AppColors.primary,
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
                    otherPartyName,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isDarkMode
                          ? Colors.white
                          : const Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    otherPartyRole,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isDarkMode ? Colors.grey.shade400 : Colors.black54,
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
                  t('system_message', fallback: 'System Message'),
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
                  color: isDarkMode
                      ? Colors.grey.shade700
                      : Colors.grey.shade200,
                ),
              ),
              child: Text(
                t(
                  'private_chat_disclaimer',
                  fallback:
                      'This is a private chat for dispute resolution. All messages will be recorded as part of the case file.',
                ),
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
    final userName =
        userInfo?['member_name']?.toString() ??
        t('unknown_user', fallback: 'Unknown User');
    final userInitials = _getUserInitials(userName);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: isFromMe
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          // Message Bubble
          Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.8,
            ),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: isFromMe
                  ? LinearGradient(
                      colors: isLocal
                          ? [
                              AppColors.primary.withValues(alpha: 0.6),
                              AppColors.primary.withValues(alpha: 0.7),
                            ]
                          : [const Color(0xFF4F46E5), const Color(0xFF3B82F6)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              color: isFromMe
                  ? null
                  : (isDarkMode
                        ? Colors.grey.shade800
                        : const Color(0xFFF3F4F6)),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(isFromMe ? 16 : 4),
                topRight: Radius.circular(isFromMe ? 4 : 16),
                bottomLeft: const Radius.circular(16),
                bottomRight: const Radius.circular(16),
              ),
              border: isLocal
                  ? Border.all(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      width: 1,
                    )
                  : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Attachments - Images displayed in actual size
                if (attachments != null &&
                    attachments is List &&
                    attachments.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var attachment in attachments)
                        _buildAttachmentWidget(
                          attachment,
                          isFromMe,
                          isDarkMode,
                        ),
                      const SizedBox(height: 8),
                    ],
                  ),

                // Message text
                if (message.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.only(
                      bottom:
                          (attachments != null &&
                              (attachments as List).isNotEmpty)
                          ? 8
                          : 0,
                    ),
                    child: Text(
                      message,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: isFromMe
                            ? Colors.white
                            : (isDarkMode ? Colors.white : Colors.black87),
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
                            t('sending', fallback: 'Sending...'),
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

          // User info (below message)
          Padding(
            padding: EdgeInsets.only(
              top: 4,
              left: isFromMe ? 0 : 8,
              right: isFromMe ? 8 : 0,
            ),
            child: Row(
              mainAxisAlignment: isFromMe
                  ? MainAxisAlignment.end
                  : MainAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 12,
                  backgroundColor: isFromMe
                      ? AppColors.primary.withOpacity(0.3)
                      : (isDarkMode
                            ? Colors.grey.shade700
                            : Colors.grey.shade300),
                  child: Text(
                    userInitials,
                    style: TextStyle(
                      fontSize: 10,
                      color: isFromMe
                          ? Colors.white
                          : (isDarkMode ? Colors.grey.shade300 : Colors.white),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                if (!isFromMe) // Show other user's name
                  Text(
                    userName,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDarkMode
                          ? Colors.grey.shade400
                          : Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  )
                else if (isFromMe) // Show "Me" for current user
                  Text(
                    t('me', fallback: 'Me'),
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

  Widget _buildAttachmentWidget(
    Map<String, dynamic> attachment,
    bool isFromMe,
    bool isDarkMode,
  ) {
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
                        color: isDarkMode
                            ? Colors.grey.shade800
                            : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                              : null,
                        ),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 100,
                      decoration: BoxDecoration(
                        color: isDarkMode
                            ? Colors.grey.shade800
                            : Colors.grey.shade200,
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
          return '${dateParts[2]}/${dateParts[1]}/${dateParts[0].substring(2)} ${timePart.isNotEmpty ? 'at $timePart' : ''}'
              .trim();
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
    final nameWithoutExtension = fileName.substring(
      0,
      fileName.lastIndexOf('.'),
    );
    final truncatedName = nameWithoutExtension.length > 15
        ? '${nameWithoutExtension.substring(0, 15)}...'
        : nameWithoutExtension;
    return '$truncatedName.$extension';
  }
}
