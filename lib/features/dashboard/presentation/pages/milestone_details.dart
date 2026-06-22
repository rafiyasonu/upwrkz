import 'dart:convert';
import 'dart:io';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:upwrkz/Utils/auth_user.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/localization/t.dart';
import 'package:upwrkz/core/widgets/buttons/full_width_button.dart';

/// ---------------- MODELS ----------------
class Attachment {
  final String name;
  final String file;
  final String fileUrl;

  Attachment({required this.name, required this.file, required this.fileUrl});

  factory Attachment.fromJson(Map<String, dynamic> json) {
    return Attachment(
      name: json['name']?.toString() ?? '',
      file: json['file']?.toString() ?? '',
      fileUrl: json['file_url']?.toString() ?? '',
    );
  }
}

class ContractMilestoneDetails {
  final String projectId;
  final String projectUrl;
  final String contractId;
  final String contractTitle;
  final String ownerId;
  final String contractorId;
  final String contractMilestoneId;
  final String milestoneTitle;
  final String isApproved;
  final String milestoneDueDate;
  final String? approvedDate;
  final String isEscrow;
  final List<Submission> submissions;
  final bool isOwner;

  ContractMilestoneDetails({
    required this.projectId,
    required this.projectUrl,
    required this.contractId,
    required this.contractTitle,
    required this.ownerId,
    required this.contractorId,
    required this.contractMilestoneId,
    required this.milestoneTitle,
    required this.isApproved,
    required this.milestoneDueDate,
    this.approvedDate,
    required this.isEscrow,
    required this.submissions,
    required this.isOwner,
  });

  factory ContractMilestoneDetails.fromJson(Map<String, dynamic> json) {
    final details = json['contractMilestoneDetails'];
    final submissions =
        (details['submission'] as List?)
            ?.map((item) => Submission.fromJson(item))
            .toList() ??
        [];

    return ContractMilestoneDetails(
      projectId: details['project_id']?.toString() ?? '',
      projectUrl: details['project_url']?.toString() ?? '',
      contractId: details['contract_id']?.toString() ?? '',
      contractTitle: details['contract_title']?.toString() ?? '',
      ownerId: details['owner_id']?.toString() ?? '',
      contractorId: details['contractor_id']?.toString() ?? '',
      contractMilestoneId: details['contract_milestone_id']?.toString() ?? '',
      milestoneTitle: details['milestone_title']?.toString() ?? '',
      isApproved: details['is_approved']?.toString() ?? '0',
      milestoneDueDate: details['milestone_due_date']?.toString() ?? '',
      approvedDate: details['approved_date']?.toString(),
      isEscrow: details['is_escrow']?.toString() ?? '0',
      submissions: submissions,
      isOwner: (json['is_owner'] ?? 0) == 1,
    );
  }

  // Helper getters
  bool get isApprovedBool => isApproved == '1';
  bool get isRejectedBool => isApproved == '2';
  bool get isPendingBool => isApproved == '0';
  bool get canShowButtons => isPendingBool || isRejectedBool;
  bool get isEscrowBool => isEscrow == '1';
}

class Submission {
  final String submissionId;
  final String contractMilestoneId;
  final String submissionDescription;
  final List<Attachment>? submissionAttachments;
  final String submissionDate;
  final String isApproved;
  final String updateDate;
  final String? changeReason;

  Submission({
    required this.submissionId,
    required this.contractMilestoneId,
    required this.submissionDescription,
    this.submissionAttachments,
    required this.submissionDate,
    required this.isApproved,
    required this.updateDate,
    this.changeReason,
  });

  factory Submission.fromJson(Map<String, dynamic> json) {
    List<Attachment>? attachments;

    if (json['submission_attachment'] != null) {
      if (json['submission_attachment'] is List) {
        final attachmentList = json['submission_attachment'] as List;
        if (attachmentList.isNotEmpty) {
          attachments = attachmentList
              .whereType<Map<String, dynamic>>()
              .map((item) => Attachment.fromJson(item))
              .toList();
        }
      }
    }

    return Submission(
      submissionId: json['submission_id']?.toString() ?? '',
      contractMilestoneId: json['contract_milestone_id']?.toString() ?? '',
      submissionDescription: json['submission_description']?.toString() ?? '',
      submissionAttachments: attachments,
      submissionDate: json['submission_date']?.toString() ?? '',
      isApproved: json['is_approved']?.toString() ?? '0',
      updateDate: json['update_date']?.toString() ?? '',
      changeReason: json['change_reason']?.toString(),
    );
  }

  // Helper getters
  bool get isRejected => isApproved == '2';
  bool get isApprovedStatus => isApproved == '1';
  bool get isPending => isApproved == '0';
  bool get canShowButtons => isPending || isRejected;

  bool get hasAttachments =>
      submissionAttachments != null && submissionAttachments!.isNotEmpty;
}

class SubmissionLog {
  final String message;
  final String time;
  final bool showActions;
  final bool isRejected;
  final String? rejectReason;
  final String submissionId;
  final List<Attachment>? attachments;

  SubmissionLog({
    required this.message,
    required this.time,
    this.showActions = false,
    this.isRejected = false,
    this.rejectReason,
    required this.submissionId,
    this.attachments,
  });
}

/// ---------------- SCREEN ----------------
class MilestoneDetailsScreen extends StatefulWidget {
  final int contract_milestone_id;

  const MilestoneDetailsScreen({
    super.key,
    required this.contract_milestone_id,
  });

  @override
  State<MilestoneDetailsScreen> createState() => _MilestoneDetailsScreenState();
}

class _MilestoneDetailsScreenState extends State<MilestoneDetailsScreen> {
  // Controllers
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _rejectReasonController = TextEditingController();
  final TextEditingController reason = TextEditingController();
  final TextEditingController workDescription = TextEditingController();

  // Data
  ContractMilestoneDetails? milestoneDetails;
  bool isLoading = true;
  List<SubmissionLog> submissionLogs = [];
  String? memberType;

  List<String> workFiles = [];
  List<Map<String, dynamic>> uploadedFiles = [];

  // Loading state
  bool isUploading = false;

  // Auth instance
  final AuthUser _authUser = AuthUser();

  @override
  void initState() {
    super.initState();
    _loadMemberType();
    _loadMilestoneDetails();
  }

  Future<void> _loadMemberType() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      memberType = prefs.getString('member_type');
    });
  }

  // ---------------- API FUNCTIONS ----------------

  Future<void> _loadMilestoneDetails() async {
    setState(() {
      isLoading = true;
    });

    try {
      final response = await _authUser.callApi(
        method: "GET",
        api: "/workroom/view_request",
        data: {"milestone_id": widget.contract_milestone_id.toString()},
        requireAuth: true,
      );
      if (response["status"] == 1) {
        final data = response["response"]["data"];

        milestoneDetails = ContractMilestoneDetails.fromJson(data);

        submissionLogs = _convertSubmissionsToLogs(
          milestoneDetails!.submissions,
        );
      } else {
        _showError(
          t(
            'failed_to_load_details',
            fallback:
                "Failed to load milestone details: ${response['message']}",
          ),
        );
      }
    } catch (e) {
      _showError(t('error_loading_data', fallback: "Error loading data: $e"));
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  List<SubmissionLog> _convertSubmissionsToLogs(List<Submission> submissions) {
    final logs = <SubmissionLog>[];

    submissions.sort((a, b) => b.submissionDate.compareTo(a.submissionDate));

    for (var submission in submissions) {
      final isRejected = submission.isRejected;
      final isApproved = submission.isApprovedStatus;

      final isNewest = submission == submissions.first;

      final showActions =
          memberType == 'C' &&
          isNewest &&
          submission.canShowButtons &&
          milestoneDetails!.canShowButtons;

      logs.add(
        SubmissionLog(
          message: submission.submissionDescription,
          time: submission.submissionDate,
          isRejected: isRejected,
          rejectReason: submission.changeReason,
          showActions: showActions,
          submissionId: submission.submissionId,
          attachments: submission.submissionAttachments,
        ),
      );
    }

    return logs;
  }

  Future<void> acceptSubmission(String submissionId) async {
    try {
      final response = await _authUser.callApi(
        method: "CUSTOM_POST",
        api: "/workroom/workaction",
        data: {
          "sid": submissionId,
          "mid": widget.contract_milestone_id,
          "action_type": 'accept',
        },
        requireAuth: true,
      );

      if (response["status"] == 1) {
        _showSuccess(
          t(
            'submission_accepted',
            fallback: "Submission accepted successfully!",
          ),
        );
        _loadMilestoneDetails();
      } else {
        _showError(
          t(
            'failed_to_accept',
            fallback: "Failed to accept submission: ${response['message']}",
          ),
        );
      }
    } catch (e) {
      _showError(
        t('error_accepting', fallback: "Error accepting submission: $e"),
      );
    }
  }

  Future<void> rejectSubmission(String submissionId, String reason) async {
    try {
      final response = await _authUser.callApi(
        method: "CUSTOM_POST",
        api: "/workroom/workaction",
        data: {
          "sid": submissionId,
          "mid": widget.contract_milestone_id,
          "reason": reason,
          "action_type": "deny",
        },
        requireAuth: true,
      );
      if (response["status"] == 1) {
        _showSuccess(
          t(
            'submission_rejected',
            fallback: "Submission rejected successfully!",
          ),
        );
        _loadMilestoneDetails();
      } else {
        _showError(
          t(
            'failed_to_reject',
            fallback: "Failed to reject submission: ${response['message']}",
          ),
        );
      }
    } catch (e) {
      _showError(
        t('error_rejecting', fallback: "Error rejecting submission: $e"),
      );
    }
  }

  Future<void> submitWork() async {
    if (_descController.text.isEmpty) {
      _showError(
        t('enter_work_description', fallback: "Please enter work description"),
      );
      return;
    }

    try {
      final response = await _authUser.callApi(
        method: "CUSTOM_POST",
        api: "/workroom/submitwork",
        data: {
          "mid": widget.contract_milestone_id,
          "details": _descController.text,
          "projectfile": json.encode(uploadedFiles),
        },
        requireAuth: true,
      );
      if (response["status"] == 1) {
        _showSuccess(
          t('work_submitted_success', fallback: "Work submitted successfully!"),
        );
        _descController.clear();
        setState(() {
          uploadedFiles.clear();
        });
        _loadMilestoneDetails();
        Navigator.pop(context);
      } else {
        _showError(
          t(
            'failed_to_submit_work',
            fallback: "Failed to submit work: ${response['message']}",
          ),
        );
      }
    } catch (e) {
      _showError(
        t('error_submitting_work', fallback: "Error submitting work: $e"),
      );
    }
  }

  Future<bool> _uploadAttachment(File file) async {
    try {
      final response = await AuthUser().callApi(
        method: "CUSTOM_POST",
        api: "/upload_attachment",
        requireAuth: true,
        data: {"from": "bid", "fileinput": file},
      );
      if (response["status"] == 1) {
        final uploadResponse = response["response"]?["upload_response"];

        if (uploadResponse != null && uploadResponse is Map<String, dynamic>) {
          final uploadedFileData = {
            "file_name": uploadResponse["file_name"]?.toString() ?? "",
            "original_name":
                uploadResponse["original_name"]?.toString() ??
                file.path.split('/').last,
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

  Future<void> _selectFiles({VoidCallback? onStateChanged}) async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: [
        'jpg',
        'jpeg',
        'png',
        'pdf',
        'doc',
        'docx',
        'xls',
        'xlsx',
      ],
    );

    if (result != null && result.files.isNotEmpty) {
      setState(() {
        isUploading = true;
      });
      if (onStateChanged != null) onStateChanged();

      int successCount = 0;
      for (var platformFile in result.files) {
        if (platformFile.path != null) {
          final file = File(platformFile.path!);
          final success = await _uploadAttachment(file);
          if (success) successCount++;
        }
      }

      setState(() {
        isUploading = false;
      });
      if (onStateChanged != null) onStateChanged();

      if (successCount > 0) {
        _showSuccess(
          t(
            'files_uploaded_success',
            fallback: "$successCount file(s) uploaded successfully!",
          ),
        );
      }
    }
  }

  void _deleteUploadedFile(int index) {
    if (index >= 0 && index < uploadedFiles.length) {
      final file = uploadedFiles[index];
      final isExistingFile = file["is_new"] == "0";

      if (isExistingFile) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(t('remove_file', fallback: "Remove File?")),
            content: Text(
              t(
                'confirm_remove_file',
                fallback:
                    "Are you sure you want to remove ${file["original_name"]} from this proposal?",
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(t('cancel', fallback: "Cancel")),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    uploadedFiles.removeAt(index);
                  });
                  Navigator.pop(context);
                  _showSuccess(
                    t(
                      'file_removed_from_proposal',
                      fallback: "File removed from proposal",
                    ),
                  );
                },
                child: Text(
                  t('remove', fallback: "Remove"),
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
        );
      } else {
        setState(() {
          uploadedFiles.removeAt(index);
        });
        _showSuccess(t('file_removed', fallback: "File removed"));
      }
    }
  }

  // Function to open file in browser
  Future<void> _openFileInBrowser(String url) async {
    if (await canLaunchUrl(Uri.parse(url))) {
      try {
        await launchUrl(
          Uri.parse(url),
          mode: LaunchMode.externalApplication,
          webOnlyWindowName: '_blank',
        );
      } catch (e) {
        _showError(
          t(
            'cannot_open_file',
            fallback: 'Could not open the file. Please try again.',
          ),
        );
      }
    } else {
      _showError(
        t('invalid_url', fallback: 'Could not open the file. Invalid URL.'),
      );
    }
  }

  // ---------------- UTILITY FUNCTIONS ----------------
  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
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
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateString;
    }
  }

  String _formatDateTime(String dateTimeString) {
    try {
      final date = DateTime.parse(dateTimeString);
      return '${_formatDate(dateTimeString)} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateTimeString;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading || memberType == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF6F4F1),
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (milestoneDetails == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF6F4F1),
        appBar: AppBar(
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: const Color(0xFFF6F4F1),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black87),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            t('back_to_contract', fallback: "Back to Contract"),
            style: const TextStyle(color: Colors.black87, fontSize: 16),
          ),
        ),
        body: Center(
          child: Text(
            t(
              'failed_to_load_milestone_details',
              fallback: 'Failed to load milestone details',
            ),
          ),
        ),
      );
    }

    final canSubmitWork =
        memberType == 'F' &&
        milestoneDetails!.canShowButtons &&
        milestoneDetails!.isEscrowBool;

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 254, 253, 251),
      appBar: AppBar(
        toolbarHeight: 50,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: const Color.fromARGB(255, 254, 253, 251),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              t('submit_work', fallback: "Submit Work"),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            if (milestoneDetails!.milestoneTitle.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2.0),
                child: Text(
                  milestoneDetails!.milestoneTitle[0].toUpperCase() +
                      milestoneDetails!.milestoneTitle.substring(1),
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black87,
                    fontWeight: FontWeight.w400,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.fromSTEB(15, 10, 15, 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 5),
            if (canSubmitWork) ...[
              _buildSubmitWorkBanner(),
              const SizedBox(height: 15),
            ],
            _detailsCard(),
            const SizedBox(height: 15),
            _submissionCard(),
            if (memberType == 'C') ...[
              const SizedBox(height: 15),
              _userProfileCard(),
            ],
            const SizedBox(height: 30),
          ],
        ),
      ),
      bottomNavigationBar: canSubmitWork
          ? Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: ElevatedButton.icon(
                icon: const Icon(
                  Icons.send_rounded,
                  color: Colors.white,
                  size: 18,
                ),
                label: Text(
                  t('submit_work', fallback: "Submit Work"),
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: _openSubmitSheet,
              ),
            )
          : null,
    );
  }

  /// ---------------- DETAILS CARD ----------------
  Widget _detailsCard() {
    return _card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t('milestone_details', fallback: "Milestone Details"),
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 12),
          _buildDetailRow(
            icon: Icons.business_center_outlined,
            label: t('contract', fallback: "Contract"),
            valueWidget: _buildValueText(milestoneDetails!.contractTitle),
          ),
          _buildDetailRow(
            icon: Icons.flag_outlined,
            label: t('milestone', fallback: "Milestone"),
            valueWidget: _buildValueText(milestoneDetails!.milestoneTitle),
          ),
          _buildDetailRow(
            icon: Icons.calendar_today_outlined,
            label: t('due_date', fallback: "Due Date"),
            valueWidget: _buildValueText(
              _formatDate(milestoneDetails!.milestoneDueDate),
            ),
          ),
          if (milestoneDetails!.approvedDate != null &&
              milestoneDetails!.approvedDate!.isNotEmpty)
            _buildDetailRow(
              icon: Icons.calendar_today_outlined,
              label: t('approved_date', fallback: "Approved Date"),
              valueWidget: _buildValueText(
                _formatDateTime(milestoneDetails!.approvedDate!),
              ),
            ),
          _buildDetailRow(
            icon: Icons.hub_outlined,
            label: t('status', fallback: "Status"),
            valueWidget: _buildStatusBadge(
              milestoneDetails!.isApprovedBool,
              milestoneDetails!.isRejectedBool,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required Widget valueWidget,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: const Color.fromARGB(255, 81, 184, 86),
                size: 16,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF475569),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          Flexible(
            child: Align(alignment: Alignment.centerRight, child: valueWidget),
          ),
        ],
      ),
    );
  }

  Widget _buildValueText(String text) {
    return Text(
      text,
      textAlign: TextAlign.end,
      style: const TextStyle(
        color: Color(0xFF1E293B),
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildStatusBadge(bool isApproved, bool isRejected) {
    final String statusText = isApproved
        ? t('approved', fallback: 'Approved')
        : isRejected
        ? t('rejected', fallback: 'Rejected')
        : t('pending', fallback: 'Pending');

    final Color bgColor = isApproved
        ? const Color(0xFFD1FAE5)
        : isRejected
        ? const Color(0xFFFEE2E2)
        : const Color.fromARGB(255, 255, 246, 209);

    final Color textColor = isApproved
        ? const Color(0xFF059669)
        : isRejected
        ? const Color(0xFFDC2626)
        : const Color.fromARGB(255, 235, 146, 45);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        statusText,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  /// ---------------- SUBMISSION LIST ----------------
  Widget _submissionCard() {
    if (submissionLogs.isEmpty) {
      return _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t('submission', fallback: "Submission"),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            const Divider(
              height: 15,
              color: Color.fromARGB(255, 240, 240, 240),
            ),
            Text(t('no_submissions_yet', fallback: "No submissions yet")),
            if (memberType == 'F' && milestoneDetails!.canShowButtons) ...[
              const SizedBox(height: 16),
              Text(
                t(
                  'submit_work_hint',
                  fallback:
                      "You can submit your work using the 'Submit Work' button below",
                ),
                style: const TextStyle(color: Colors.grey, fontSize: 14),
              ),
            ],
          ],
        ),
      );
    }

    return _card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t('submission', fallback: "Submission"),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const Divider(height: 15, color: Color.fromARGB(255, 240, 240, 240)),
          for (int i = 0; i < submissionLogs.length; i++) ...[
            _submittedItem(submissionLogs[i]),
            if (i != submissionLogs.length - 1)
              const Divider(
                height: 15,
                color: Color.fromARGB(255, 240, 240, 240),
              ),
          ],
        ],
      ),
    );
  }

  /// ---------------- SINGLE LOG ITEM ----------------
  Widget _submittedItem(SubmissionLog log) {
    final formattedTime = _formatDateTime(log.time);

    if (log.isRejected) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 5),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.close, color: Colors.red, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t(
                        'submission_rejected_label',
                        fallback: "Submission got rejected",
                      ),
                      style: const TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (log.rejectReason != null &&
                        log.rejectReason!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        "${t('reason', fallback: "Reason")}: ${log.rejectReason}",
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      formattedTime,
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    Text(log.message),
                    // Show attachments if available
                    if (log.attachments != null &&
                        log.attachments!.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      _buildAttachmentsList(log.attachments!),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 5),
        Row(
          children: [
            Icon(
              log.showActions ? Icons.hourglass_empty : Icons.check_circle,
              color: log.showActions ? Colors.orange : Colors.green,
              size: 18,
            ),
            const SizedBox(width: 6),
            Text(
              log.showActions
                  ? t('pending_review', fallback: "Pending Review")
                  : t('work_submitted', fallback: "Work Submitted"),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(formattedTime, style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 4),
        Text(log.message),
        const SizedBox(height: 5),
        // Show attachments if available
        if (log.attachments != null && log.attachments!.isNotEmpty) ...[
          const SizedBox(height: 12),
          _buildAttachmentsList(log.attachments!),
        ],
        // Show action buttons for clients when milestone can show buttons (0 or 2)
        if (log.showActions &&
            memberType == 'C' &&
            milestoneDetails!.canShowButtons) ...[
          const SizedBox(height: 16),
          _actionButtons(log),
        ],
      ],
    );
  }

  /// ---------------- ATTACHMENTS LIST ----------------
  Widget _buildAttachmentsList(List<Attachment> attachments) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t('attachments', fallback: "Attachments:"),
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        ...attachments.map((attachment) {
          return Card(
            elevation: 0.25,
            color: AppColors.backgroundColor,
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: Icon(
                _getFileIcon(attachment.name),
                color: AppColors.primary,
              ),
              title: Text(
                attachment.name,
                style: const TextStyle(fontSize: 14),
                overflow: TextOverflow.ellipsis,
              ),
              trailing: const Icon(Icons.open_in_new, size: 18),
              onTap: () => _openFileInBrowser(attachment.fileUrl),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 4,
              ),
              dense: true,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          );
        }),
      ],
    );
  }

  // Helper function to get file icon based on extension
  IconData _getFileIcon(String fileName) {
    final ext = fileName.toLowerCase().split('.').last;

    if (ext == 'pdf') {
      return Icons.picture_as_pdf;
    } else if (['jpg', 'jpeg', 'png', 'gif', 'bmp'].contains(ext)) {
      return Icons.image;
    } else if (['doc', 'docx'].contains(ext)) {
      return Icons.description;
    } else if (['xls', 'xlsx'].contains(ext)) {
      return Icons.table_chart;
    } else {
      return Icons.insert_drive_file;
    }
  }

  /// ---------------- ACTION BUTTONS ----------------
  Widget _actionButtons(SubmissionLog log) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            icon: const Icon(Icons.close, color: Colors.red),
            label: Text(
              t('reject', fallback: "Reject"),
              style: const TextStyle(color: Colors.red),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.red),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              padding: const EdgeInsets.symmetric(vertical: 10),
            ),
            onPressed: () {
              _openRejectReasonSheet(log.submissionId);
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            icon: const Icon(Icons.check),
            label: Text(t('accept', fallback: "Accept")),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              padding: const EdgeInsets.symmetric(vertical: 10),
            ),
            onPressed: () => _confirmAccept(log.submissionId),
          ),
        ),
      ],
    );
  }

  /// ---------------- ACCEPT CONFIRM ----------------
  void _confirmAccept(String submissionId) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.0),
        ),
        elevation: 8,
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon Container
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFDCFCE7)),
                ),
                child: const Icon(
                  Icons.check_circle_outline,
                  color: AppColors.primary,
                  size: 32,
                ),
              ),
              const SizedBox(height: 18),

              // Title
              Text(
                t('confirm_accept', fallback: "Confirm Accept"),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 10),

              // Subtitle/Message
              Text(
                t(
                  'accept_confirmation_message',
                  fallback: "Are you sure you want to accept this submission?",
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textColor,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),

              // Actions
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: BorderSide(color: Colors.grey.shade300),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        t('cancel', fallback: "Cancel"),
                        style: const TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        acceptSubmission(submissionId);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        t('yes_accept', fallback: "Yes, Accept"),
                        style: const TextStyle(fontWeight: FontWeight.bold),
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

  /// ---------------- REJECT BOTTOM SHEET ----------------
  void _openRejectReasonSheet(String submissionId) {
    _rejectReasonController.clear();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t('enter_reject_reason', fallback: "Enter Reject Reason"),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _rejectReasonController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: t(
                    'reason_for_rejection',
                    fallback: "Reason for rejection",
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FullWidthButton(
                title: t('submit_reason', fallback: "Submit Reason"),
                onTap: () {
                  if (_rejectReasonController.text.isEmpty) {
                    _showError(
                      t(
                        'please_enter_reject_reason',
                        fallback: "Please enter reject reason",
                      ),
                    );
                    return;
                  }
                  rejectSubmission(submissionId, _rejectReasonController.text);
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  /// ---------------- SUBMIT WORK BOTTOM SHEET ----------------
  void _openSubmitSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(15, 15, 15, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Drag Handle
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),

                    // Title Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          t('submit_work', fallback: "Submit Work"),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close, color: Colors.black54),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),

                    // Description Label with red asterisk
                    RichText(
                      text: TextSpan(
                        text: t('description', fallback: "Description"),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                        children: const [
                          TextSpan(
                            text: " *",
                            style: TextStyle(color: Colors.red),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Description Text Field with embedded character counter
                    Stack(
                      children: [
                        TextField(
                          controller: _descController,
                          maxLines: 3,
                          maxLength: 1000,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                          onChanged: (val) {
                            setModalState(() {});
                          },
                          decoration: InputDecoration(
                            hintText: t(
                              'describe_your_work_hint',
                              fallback:
                                  "Write a summary of the work you have completed...",
                            ),
                            hintStyle: TextStyle(
                              color: Colors.grey.shade400,
                              fontSize: 13,
                            ),
                            fillColor: Colors.white,
                            filled: true,
                            contentPadding: const EdgeInsets.fromLTRB(
                              10,
                              10,
                              10,
                              5,
                            ),
                            counterText: "",
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Colors.grey.shade300,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: AppColors.primary,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 10,
                          right: 12,
                          child: Text(
                            "${_descController.text.length}/1000",
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),

                    // Attachments Section
                    RichText(
                      text: TextSpan(
                        text: t('attachments', fallback: "Attachments"),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                        children: const [
                          TextSpan(
                            text: " *",
                            style: TextStyle(color: Colors.red),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      t(
                        'upload_files_hint',
                        fallback: "Upload files related to this milestone",
                      ),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Horizontal Wrap for Attachments
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        ...uploadedFiles.asMap().entries.map((entry) {
                          final index = entry.key;
                          final file = entry.value;
                          final fileName =
                              file["original_name"]?.toString() ??
                              "Unknown file";

                          // Determine file properties based on extension
                          final ext = fileName.toLowerCase().split('.').last;
                          Color bgColor = const Color(0xFFF1F5F9);
                          Color iconColor = const Color(0xFF475569);
                          IconData iconData = Icons.insert_drive_file_rounded;

                          if ([
                            'png',
                            'jpg',
                            'jpeg',
                            'gif',
                            'webp',
                          ].contains(ext)) {
                            bgColor = const Color(0xFFEFFDF4); // light green
                            iconColor = const Color(0xFF16A34A);
                            iconData = Icons.image_rounded;
                          } else if (['pdf'].contains(ext)) {
                            bgColor = const Color(0xFFEFF6FF); // light blue
                            iconColor = const Color(0xFF2563EB);
                            iconData = Icons.description_rounded;
                          } else if ([
                            'zip',
                            'rar',
                            'tar',
                            'gz',
                          ].contains(ext)) {
                            bgColor = const Color(0xFFFAF5FF); // light purple
                            iconColor = const Color(0xFF9333EA);
                            iconData = Icons.archive_rounded;
                          } else if (['doc', 'docx'].contains(ext)) {
                            bgColor = const Color(0xFFEFF6FF);
                            iconColor = const Color(0xFF1D4ED8);
                            iconData = Icons.article_rounded;
                          }

                          // Mock size based on filename
                          final mockSize =
                              "${((fileName.hashCode.abs() % 40) + 10) / 10} MB";

                          return Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: 95,
                                height: 95,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: bgColor,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(iconData, color: iconColor, size: 24),
                                    const SizedBox(height: 6),
                                    Text(
                                      fileName,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF1E293B),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      mockSize,
                                      style: const TextStyle(
                                        fontSize: 9,
                                        color: Color(0xFF64748B),
                                        fontWeight: FontWeight.w400,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                              Positioned(
                                top: 4,
                                right: 4,
                                child: GestureDetector(
                                  onTap: () {
                                    _deleteUploadedFile(index);
                                    setModalState(() {});
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.1),
                                          blurRadius: 2,
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.close,
                                      size: 10,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        }),
                        // Add File Button at the end
                        GestureDetector(
                          onTap: () async {
                            await _selectFiles(
                              onStateChanged: () {
                                setModalState(() {});
                              },
                            );
                          },
                          child: DottedBorder(
                            borderType: BorderType.RRect,
                            radius: const Radius.circular(12),
                            dashPattern: const [4, 4],
                            color: const Color(0xFFCBD5E1),
                            strokeWidth: 1.2,
                            child: Container(
                              width: 93,
                              height: 93,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (isUploading)
                                    const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Color(0xFF2E7D32),
                                      ),
                                    )
                                  else ...[
                                    const Icon(
                                      Icons.add,
                                      color: Color(0xFF2E7D32),
                                      size: 28,
                                    ),
                                    const SizedBox(height: 4),
                                    const Text(
                                      "Add File",
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF2E7D32),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),

                    // Submit Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2E7D32),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: submitWork,
                        child: Text(
                          t('submitw', fallback: "Submit"),
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  /// ---------------- USER PROFILE CARD ----------------
  Widget _userProfileCard() {
    return _card(
      Row(
        children: [
          const CircleAvatar(
            radius: 22,
            backgroundImage: NetworkImage("https://i.pravatar.cc/150?img=3"),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${t('contractor_id', fallback: "Contractor ID")}: ${milestoneDetails!.contractorId}",
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  t('contractor', fallback: "Contractor"),
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
          const Icon(Icons.star, color: Colors.orange),
          const Text("4.0"),
        ],
      ),
    );
  }

  /// ---------------- CARD DECORATION ----------------
  Widget _card(Widget child) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
      ),
      child: child,
    );
  }

  /// ---------------- SUBMIT WORK BANNER ----------------
  Widget _buildSubmitWorkBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFDCFCE7), width: 1),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFDCFCE7), width: 1.5),
            ),
            child: const Icon(
              Icons.assignment_turned_in_rounded,
              color: Color(0xFF4CAF50),
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t(
                    'ready_to_submit_title',
                    fallback:
                        "Great! You're ready to submit your work for this milestone.",
                  ),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  t(
                    'ready_to_submit_subtitle',
                    fallback: "Client will be notified once you submit.",
                  ),
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 55,
            height: 45,
            child: CustomPaint(
              painter: _DottedFlightPainter(),
              child: Align(
                alignment: const Alignment(0.8, -0.6),
                child: Transform.rotate(
                  angle: -0.5,
                  child: const Icon(
                    Icons.send_rounded,
                    color: Color(0xFF4CAF50),
                    size: 22,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DottedFlightPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF81C784).withOpacity(0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final path = Path();
    path.moveTo(size.width * 0.1, size.height * 0.9);
    path.quadraticBezierTo(
      size.width * 0.4,
      size.height * 0.8,
      size.width * 0.7,
      size.height * 0.3,
    );

    const double dashWidth = 3;
    const double dashSpace = 3;
    double distance = 0.0;

    for (var pathMetric in path.computeMetrics()) {
      while (distance < pathMetric.length) {
        canvas.drawPath(
          pathMetric.extractPath(distance, distance + dashWidth),
          paint,
        );
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
