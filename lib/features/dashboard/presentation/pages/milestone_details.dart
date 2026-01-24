import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:upwrkz/Utils/auth_user.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/widgets/buttons/full_width_button.dart';

/// ---------------- MODEL ----------------
class SubmissionLog {
  final String message;
  final String time;
  final bool showActions;
  final bool isRejected;
  final String? rejectReason;

  SubmissionLog({
    required this.message,
    required this.time,
    this.showActions = false,
    this.isRejected = false,
    this.rejectReason,
  });
}

// Define ContractModel if not defined elsewhere
class ContractModel {
  // Add properties as needed
  const ContractModel();
}

/// ---------------- SCREEN ----------------
class MilestoneDetailsScreen extends StatefulWidget {
  const MilestoneDetailsScreen({Key? key}) : super(key: key);

  @override
  State<MilestoneDetailsScreen> createState() =>
      _MilestoneDetailsScreenState();
}

class _MilestoneDetailsScreenState extends State<MilestoneDetailsScreen> {
  // Controllers
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _rejectReasonController = TextEditingController();
  final TextEditingController reason = TextEditingController();
  final TextEditingController workDescription = TextEditingController();
  
  // Data lists
  final List<SubmissionLog> submissions = [
    SubmissionLog(
      message: "Initial work submitted",
      time: "2026-01-24 10:26:37",
    ),
    SubmissionLog(
      message: "Updated design changes",
      time: "2026-01-24 10:26:26",
      showActions: true,
    ),
    SubmissionLog(
      message: "Submission rejected",
      time: "2026-01-24 09:10:11",
      isRejected: true,
      rejectReason: "Auto cancelled",
    ),
  ];
  
  List<String> workFiles = [];
  List<Map<String, dynamic>> uploadedFiles = [];
  
  // Loading state
  bool isUploading = false;
  
  // Auth instance
  final AuthUser _authUser = AuthUser();

  // ---------------- API FUNCTIONS ----------------

  Future<List<ContractModel>> AcceptContracts({
    required int contractId,
    required int projectId,
  }) async {
    final response = await _authUser.callApi(
      method: "CUSTOM_POST",
      api: "/project/accepted_contracts",
      data: {
        "contract_id": contractId.toString(),
        "project_id": projectId.toString(),
      },
      requireAuth: true
    );

    if (response["status"] == 1) {
      // Handle successful acceptance
      _showSuccess("Contract accepted successfully!");
    }

    return [];
  }

  Future<List<ContractModel>> RejectContracts({
    required int contractId,
    required int projectId,
  }) async {
    final response = await _authUser.callApi(
      method: "CUSTOM_POST",
      api: "/project/reject_contracts",
      data: {
        "contract_id": contractId.toString(),
        "project_id": projectId.toString(),
        "reason": reason.text,
      },
      requireAuth: true
    );

    if (response["status"] == 1) {
      _showSuccess("Contract rejected successfully!");
    }

    return [];
  }

  Future<List<ContractModel>> SubmitWork({
    required int contractId,
    required int projectId,
  }) async {
    final response = await _authUser.callApi(
      method: "CUSTOM_POST",
      api: "/project/submit_work",
      data: {
        "contract_id": contractId.toString(),
        "project_id": projectId.toString(),
        "work_description": workDescription.text,
        "work_files": workFiles,
      },
      requireAuth: true
    );

    if (response["status"] == 1) {
      _showSuccess("Work submitted successfully!");
    }

    return [];
  }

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
          // Create new file object with is_new flag
          final uploadedFileData = {
            "file_name": uploadResponse["file_name"]?.toString() ?? "",
            "original_name": uploadResponse["original_name"]?.toString() ?? file.path.split('/').last,
            "is_new": "1", // Mark as newly uploaded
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
      final isExistingFile = file["is_new"] == "0";
      
      if (isExistingFile) {
        // For existing files, show confirmation dialog
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("Remove File?"),
            content: Text("Are you sure you want to remove ${file["original_name"]} from this proposal?"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    uploadedFiles.removeAt(index);
                  });
                  Navigator.pop(context);
                  _showSuccess("File removed from proposal");
                },
                child: const Text("Remove", style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        );
      } else {
        // For new files, just remove
        setState(() {
          uploadedFiles.removeAt(index);
        });
        _showSuccess("File removed");
      }
    }
  }

  // ---------------- UTILITY FUNCTIONS ----------------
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
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: AppColors.backgroundColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.green),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Back to Contract",
          style: TextStyle(color: Colors.green, fontSize: 16),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Great work",
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 15),
            _detailsCard(),
            const SizedBox(height: 20),
            _submissionCard(),
            const SizedBox(height: 16),
            _userProfileCard(),
            const SizedBox(height: 120),
          ],
        ),
      ),

      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
          onPressed: _openSubmitSheet,
          child: const Text(
            "Submit Work",
            style: TextStyle(fontSize: 16, color: Colors.white),
          ),
        ),
      ),
    );
  }

  /// ---------------- DETAILS CARD ----------------
  Widget _detailsCard() {
    return _card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text("Details",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          Divider(height: 25),
          Text("Title: OK I am interested"),
          SizedBox(height: 6),
          Text("Due Date: 2026-01-23"),
        ],
      ),
    );
  }

  /// ---------------- SUBMISSION LIST ----------------
  Widget _submissionCard() {
    return _card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Submission",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const Divider(height: 25),
          for (int i = 0; i < submissions.length; i++) ...[
            _submittedItem(submissions[i]),
            if (i != submissions.length - 1) const Divider(),
          ],
        ],
      ),
    );
  }

  /// ---------------- SINGLE LOG ITEM ----------------
  Widget _submittedItem(SubmissionLog log) {
    if (log.isRejected) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.close, color: Colors.red, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Submission got rejected",
                    style: TextStyle(
                        color: Colors.red, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text("Reason: ${log.rejectReason}"),
              ],
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: const [
            Icon(Icons.arrow_forward, color: Colors.green, size: 18),
            SizedBox(width: 6),
            Text("Work Submitted",
                style: TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 4),
        Text(log.time, style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 6),
        Text(log.message),
        if (log.showActions) ...[
          const SizedBox(height: 14),
          _actionButtons(),
        ],
      ],
    );
  }

  /// ---------------- USER PROFILE CARD ----------------
  Widget _userProfileCard() {
    return _card(
      Row(
        children: const [
          CircleAvatar(
            radius: 22,
            backgroundImage:
                NetworkImage("https://i.pravatar.cc/150?img=3"),
          ),
          SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Ashish Surname",
                  style: TextStyle(fontWeight: FontWeight.w600)),
              Text("Sr. Mobile App Developer",
                  style: TextStyle(color: Colors.grey)),
            ],
          ),
          Spacer(),
          Icon(Icons.star, color: Colors.orange),
          Text("4.0"),
        ],
      ),
    );
  }

  /// ---------------- ACTION BUTTONS ----------------
  Widget _actionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            icon: const Icon(Icons.close, color: Colors.red),
            label: const Text("Reject", style: TextStyle(color: Colors.red)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.red),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              padding: const EdgeInsets.symmetric(vertical: 10),
            ),
            onPressed: () {
              _openRejectReasonSheet();
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            icon: const Icon(Icons.check),
            label: const Text("Accept"),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              padding: const EdgeInsets.symmetric(vertical: 10),
            ),
            onPressed: _confirmAccept,
          ),
        ),
      ],
    );
  }

  /// ---------------- ACCEPT CONFIRM ----------------
  void _confirmAccept() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Confirm Accept"),
        content: const Text("Are you sure you want to accept this submission?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showSuccess("Submission accepted!");
              // You can call AcceptContracts API here if needed
              // AcceptContracts(contractId: 1, projectId: 1);
            },
            child: const Text("Yes, Accept"),
          ),
        ],
      ),
    );
  }

  /// ---------------- REJECT BOTTOM SHEET ----------------
  void _openRejectReasonSheet() {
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
              const Text("Enter Reject Reason", style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              TextField(
                controller: _rejectReasonController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: "Reason for rejection",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            FullWidthButton(
              title: "Submit Reason", 
              onTap: (){
                debugPrint(
                  "❌ Submission Rejected API called with reason: ${_rejectReasonController.text}"
                );
                _showSuccess("Rejection reason submitted!");
                Navigator.pop(context);
              }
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Cancel")),
                  ElevatedButton(
                    onPressed: () {
                      debugPrint(
                          "📤 Submit work API called with description: ${_descController.text}");
                      _showSuccess("Work submitted!");
                      Navigator.pop(context);
                    },
                    child: const Text("Send"),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text("Description"),
              const SizedBox(height: 6),
              TextField(
                controller: _descController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: "Describe your work",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                height: 100,
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.green),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(
                  child: Text(
                    "Drag & Drop file here\nor click to select",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  /// ---------------- CARD DECORATION ----------------
  Widget _card(Widget child) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6),
        ],
      ),
      child: child,
    );
  }
}