import 'dart:convert';
import 'dart:io';
import 'package:dotted_border/dotted_border.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:upwrkz/Utils/auth_user.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/localization/t.dart';
import 'package:upwrkz/core/widgets/buttons/full_width_button.dart';
import '../../../../core/widgets/textfields/onboarding_textfield.dart';
import '../../../../core/widgets/textfields/pill_description_field.dart';

class HireFreelancer extends StatefulWidget {
  final String projectId;
  final String projectTitle;
  final String bidId;
  final String memberId;
  final String memberName;
  final String memberHeading;
  final String logo;

  const HireFreelancer({
    super.key,
    required this.projectId,
    required this.projectTitle,
    required this.bidId,
    required this.memberId,
    required this.memberName,
    required this.memberHeading,
    required this.logo,
  });

  @override
  State<HireFreelancer> createState() => _HireFreelancerState();
}

class _HireFreelancerState extends State<HireFreelancer> {
  bool depositFull = true;
  final TextEditingController totalAmountController = TextEditingController();
  final TextEditingController dueDateController = TextEditingController();
  final TextEditingController hourlyRateController = TextEditingController();
  final TextEditingController contractTitleController = TextEditingController();
  final TextEditingController weeklyLimitController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  DateTime? selectedDueDate;
  bool isHourly = true;
  bool agreed = true;
  bool isUploading = false;
  bool isLoading = false;
  List<File> attachments = [];
  List<Map<String, dynamic>> uploadedFiles = [];

  // Milestone data structure
  List<Map<String, dynamic>> milestones = [
    {
      "desc": TextEditingController(),
      "date": null,
      "amount": TextEditingController(),
    },
  ];

  @override
  void initState() {
    super.initState();
    contractTitleController.text = widget.projectTitle;
  }

  Future<void> _pickDate(int milestoneIndex) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date != null) {
      setState(() {
        milestones[milestoneIndex]["date"] = date;
      });
    }
  }

  void _showSuccessModal(String title, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 20),
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.green.shade100,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 50,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              message,
              style: const TextStyle(fontSize: 14, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                onPressed: () {
                  Navigator.pop(context); // close dialog
                  Navigator.pop(context, true); // ✅ return success result
                },
                child: Text(
                  t('ok', fallback: "OK"),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addMilestone() {
    setState(() {
      milestones.add({
        "desc": TextEditingController(),
        "date": null,
        "amount": TextEditingController(),
      });
    });
  }

  void _removeMilestone(int index) {
    if (milestones.length <= 1) return;
    setState(() => milestones.removeAt(index));
  }

  Future<void> saveAndHire() async {
    if (contractTitleController.text.isEmpty) {
      _showError(
        t(
          'please_enter_contract_title',
          fallback: "Please enter contract title",
        ),
      );
      return;
    }

    if (isHourly && hourlyRateController.text.isEmpty) {
      _showError(
        t('please_enter_hourly_rate', fallback: "Please enter hourly rate"),
      );
      return;
    }

    if (!isHourly && totalAmountController.text.isEmpty) {
      _showError(
        t('please_enter_total_amount', fallback: "Please enter total amount"),
      );
      return;
    }

    if (!isHourly && depositFull && selectedDueDate == null) {
      _showError(
        t('please_select_due_date', fallback: "Please select a due date"),
      );
      return;
    }

    if (!isHourly && !depositFull) {
      for (int i = 0; i < milestones.length; i++) {
        final milestone = milestones[i];
        if (milestone["desc"].text.isEmpty) {
          _showError(
            t(
              'please_enter_milestone_description',
              fallback: "Please enter description for milestone ${i + 1}",
            ),
          );
          return;
        }
        if (milestone["date"] == null) {
          _showError(
            t(
              'please_select_milestone_due_date',
              fallback: "Please select due date for milestone ${i + 1}",
            ),
          );
          return;
        }
        if (milestone["amount"].text.isEmpty) {
          _showError(
            t(
              'please_enter_milestone_amount',
              fallback: "Please enter amount for milestone ${i + 1}",
            ),
          );
          return;
        }
      }
    }

    if (descriptionController.text.isEmpty) {
      _showError(
        t('please_enter_description', fallback: "Please enter description"),
      );
      return;
    }

    if (!agreed) {
      _showError(
        t(
          'please_agree_to_terms',
          fallback: "Please agree to terms and conditions",
        ),
      );
      return;
    }

    print('selected freelancer in hire :${widget.memberId}');
    print('selected project in hire :${widget.projectId}');

    final Map<String, dynamic> hireData = {
      "pid": widget.projectId,
      "bid": widget.memberId,
      "title": contractTitleController.text,
      "is_hourly": isHourly ? "1" : "0",
      "bid_details": descriptionController.text,
      "i_agree": "1",
      "bid_by_project": depositFull ? "1" : "0",
      "pushtarget": "1", // ✅ Enable OneSignal Push Notification
      "allow_manual_hour": "1",
    };

    if (isHourly) {
      hireData["bid_amount"] = hourlyRateController.text;
      hireData["max_hour_limit"] = weeklyLimitController.text;
    } else {
      hireData["bid_amount"] = totalAmountController.text;

      if (depositFull) {
        if (selectedDueDate != null) {
          hireData["milestone_due_date"] = DateFormat(
            'yyyy-MM-dd',
          ).format(selectedDueDate!);
        }
      } else {
        final milestoneList = milestones.map((milestone) {
          return {
            "milestone_title": milestone["desc"].text,
            "milestone_due_date": milestone["date"] != null
                ? DateFormat('yyyy-MM-dd').format(milestone["date"] as DateTime)
                : "",
            "milestone_amount": milestone["amount"].text,
          };
        }).toList();
        hireData["milestone_data_json"] = json.encode(milestoneList);
      }
    }

    if (uploadedFiles.isNotEmpty) {
      hireData["projectfile"] = json.encode(uploadedFiles);
    }

    print('Payload :$hireData');

    try {
      setState(() {
        isLoading = true;
      });

      final response = await AuthUser().callApi(
        method: "CUSTOM_POST",
        api: "/project/hire",
        requireAuth: true,
        data: hireData,
      );
      print('Response hire :$response');

      setState(() {
        isLoading = false;
      });

      if (response is Map<String, dynamic> && response["status"] == 1) {
        _showSuccessModal(
          t('hire_successful', fallback: "Hire Successful!"),
          t(
            'hire_success_message',
            fallback:
                "You have successfully hired the freelancer for this project.",
          ),
        );
      } else {
        String errorMessage =
            response?["message"]?.toString() ??
            t(
              'failed_to_submit_proposal',
              fallback: "Failed to submit proposal",
            );

        if (response != null &&
            response["response"] != null &&
            response["response"]["errors"] != null &&
            response["response"]["errors"] is List &&
            (response["response"]["errors"] as List).isNotEmpty) {
          final firstError = (response["response"]["errors"] as List).first;
          if (firstError is Map && firstError["message"] != null) {
            errorMessage = firstError["message"].toString();
          }
        }

        if (errorMessage.toLowerCase().contains("insufficient")) {
          errorMessage = t('insufficient_fund', fallback: "Insufficient fund");
        }

        _showError(errorMessage);
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      _showError(
        t(
          'error_submitting_proposal',
          fallback: "Error submitting proposal: $e",
        ),
      );
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showSuccess(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  Widget _milestoneItem(int index) {
    return Column(
      children: [
        TextField(
          controller: milestones[index]["desc"],
          decoration: InputDecoration(
            hintText: t('description', fallback: "Description"),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => _pickDate(index),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          milestones[index]["date"] != null
                              ? DateFormat(
                                  'dd/MM/yyyy',
                                ).format(milestones[index]["date"] as DateTime)
                              : t('due_date', fallback: "Due date ▼"),
                          style: TextStyle(
                            color: milestones[index]["date"] != null
                                ? Colors.black
                                : Colors.grey,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.calendar_today,
                        size: 16,
                        color: Colors.grey,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: milestones[index]["amount"],
                decoration: InputDecoration(
                  hintText: t('amount', fallback: "Amount"),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                keyboardType: TextInputType.number,
              ),
            ),
            if (milestones.length > 1)
              IconButton(
                icon: const Icon(Icons.close, color: Colors.red),
                onPressed: () => _removeMilestone(index),
              ),
          ],
        ),
        const SizedBox(height: 14),
      ],
    );
  }

  Widget _milestoneSection() {
    return Container(
      padding: const EdgeInsets.all(15),
      margin: const EdgeInsetsGeometry.fromSTEB(0, 15, 0, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t('milestones', fallback: "Milestones"),
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          ),
          const SizedBox(height: 10),
          ...List.generate(milestones.length, _milestoneItem),
          const SizedBox(height: 5),
          GestureDetector(
            onTap: _addMilestone,
            child: Container(
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.green, width: 0.5),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add, color: Colors.green, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    t('add_more_milestone', fallback: "Add More Milestone"),
                    style: const TextStyle(
                      color: Colors.green,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<bool> _uploadAttachment(File file) async {
    try {
      if (!await file.exists()) {
        _showError(
          t('file_not_exist', fallback: "File does not exist: ${file.path}"),
        );
        return false;
      }

      final fileSize = await file.length();
      const maxSize = 10 * 1024 * 1024;

      if (fileSize > maxSize) {
        _showError(
          t(
            'file_size_exceeds',
            fallback:
                "File size exceeds limit (${(maxSize / 1024 / 1024).toStringAsFixed(0)}MB)",
          ),
        );
        return false;
      }

      // if (mounted) {
      //   ScaffoldMessenger.of(context).showSnackBar(
      //     SnackBar(
      //       content: Text(t('uploading_file', fallback: "Uploading ${file.path.split('/').last}...")),
      //       duration: const Duration(seconds: 2),
      //     ),
      //   );
      // }

      final response = await AuthUser().callApi(
        method: "CUSTOM_POST",
        api: "/upload_attachment",
        requireAuth: true,
        data: {"from": "bid", "fileinput": file},
      );

      print('upload file resp $response');

      if (response is Map<String, dynamic> && response["status"] == 1) {
        final uploadResponse = response["response"]?["upload_response"];

        if (uploadResponse != null && uploadResponse is Map<String, dynamic>) {
          if (mounted) {
            setState(() {
              uploadedFiles.add(uploadResponse);
              attachments.removeWhere((f) => f.path == file.path);
            });
          }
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
      _showError(t('upload_error', fallback: "Upload error: ${e.toString()}"));
      return false;
    }
  }

  Future<void> _autoUploadSelectedFiles(List<File> files) async {
    if (files.isEmpty) return;

    if (mounted) {
      setState(() {
        isUploading = true;
      });
    }

    int successCount = 0;
    int totalCount = files.length;

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.green,
          content: Text(
            t('uploading_files_count', fallback: "Uploading file.."),
          ),
          duration: const Duration(seconds: 3),
        ),
      );
    }

    for (int i = 0; i < files.length; i++) {
      final file = files[i];

      if (files.length > 1 && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              t(
                'uploading_file_progress',
                fallback: "Uploading file ${i + 1} of $totalCount...",
              ),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }

      final success = await _uploadAttachment(file);
      if (success) successCount++;
    }

    if (mounted) {
      setState(() {
        isUploading = false;
      });
    }

    if (successCount > 0) {
      if (successCount == totalCount) {
        _showSuccess(
          t('all_files_uploaded', fallback: "File uploaded successfully!"),
        );
      } else {
        _showSuccess(
          t('some_files_uploaded', fallback: "File uploaded successfully!"),
        );
      }
    } else if (totalCount > 0) {
      _showError(
        t(
          'upload_files_failed',
          fallback: "Failed to upload files. Please try again.",
        ),
      );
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

  Future<void> _pickFiles() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.any,
    );

    if (result != null && result.files.isNotEmpty) {
      final files = result.paths
          .where((path) => path != null)
          .map((path) => File(path!))
          .toList();

      if (files.isNotEmpty) {
        setState(() {
          attachments.clear();
          attachments.addAll(files);
        });
        await _autoUploadSelectedFiles(files);
      }
    }
  }

  void _retryFailedUploads() {
    if (attachments.isNotEmpty) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(t('retry_uploads', fallback: "Retry Uploads")),
          content: Text(
            t(
              'retry_uploads_message',
              fallback:
                  "You have ${attachments.length} file(s) that failed to upload. Retry upload?",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(t('cancel', fallback: "Cancel")),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _autoUploadSelectedFiles(attachments);
              },
              child: Text(t('retry', fallback: "Retry")),
            ),
          ],
        ),
      );
    }
  }

  Widget _uploadedFilesList() {
    if (uploadedFiles.isEmpty) return const SizedBox();

    return Column(
      children: List.generate(uploadedFiles.length, (index) {
        final file = uploadedFiles[index];
        final fileName = file["original_name"]?.toString() ??
            t('unknown_file', fallback: "Unknown file");
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(
                Icons.insert_drive_file_outlined,
                color: AppColors.primary,
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  fileName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.delete_outline,
                  color: Colors.redAccent,
                  size: 20,
                ),
                onPressed: () => _deleteUploadedFile(index),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F4F1),
      appBar: AppBar(
        elevation: 0,
        toolbarHeight: 40,
        backgroundColor: const Color(0xFFF6F4F1),
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          t('hire_for', fallback: "Hire for ${widget.projectTitle}"),
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _profileCard(),
                const SizedBox(height: 15),

                OnboardingTextField(
                  controller: contractTitleController,
                  label: t('contract_title', fallback: "Contract Title"),
                ),
                const SizedBox(height: 15),

                _priceTypeToggle(),
                const SizedBox(height: 15),

                if (isHourly) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        OnboardingTextField(
                          controller: hourlyRateController,
                          label: t('hourly_rate', fallback: "Hourly Rate"),
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 15),
                        _infoBox(),
                        const SizedBox(height: 15),
                        OnboardingTextField(
                          controller: weeklyLimitController,
                          label: t(
                            'weekly_limit',
                            fallback: "Weekly Limit (hours)",
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  _fixedPriceSection(),
                  if (!depositFull) _milestoneSection(),
                ],

                const SizedBox(height: 15),
                PillDescriptionField(
                  controller: descriptionController,
                  hintText: t(
                    'write_contract_description',
                    fallback: "Write contract description here...",
                  ),
                ),
                const SizedBox(height: 15),

                if (isUploading)
                  const LinearProgressIndicator(color: AppColors.primary),

                GestureDetector(
                  onTap: isUploading ? null : _pickFiles,
                  child: _uploadBox(),
                ),

                if (attachments.isNotEmpty && !isUploading)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: GestureDetector(
                      onTap: _retryFailedUploads,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.orange),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.refresh, color: Colors.orange, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              t(
                                'retry_uploads_count',
                                fallback:
                                    "Retry ${attachments.length} failed upload(s)",
                              ),
                              style: const TextStyle(
                                color: Colors.orange,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                const SizedBox(height: 10),
                _uploadedFilesList(),

                _termsCheckbox(),
                const SizedBox(height: 30),

                FullWidthButton(
                  title: t('hire_freelancer', fallback: "Hire Freelancer"),
                  onTap: saveAndHire,
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
          if (isLoading)
            Container(
              color: Colors.black.withValues(alpha: 0.3),
              child: const Center(
                child: CircularProgressIndicator(color: Colors.green),
              ),
            ),
        ],
      ),
    );
  }

  Widget _profileCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundImage: widget.logo.isNotEmpty
                ? NetworkImage(widget.logo)
                : const AssetImage("assets/images/profileimg.png")
                      as ImageProvider,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.memberName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  widget.memberHeading,
                  style: const TextStyle(color: Colors.grey, fontSize: 14),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _priceTypeToggle() {
    return Row(
      children: [
        _toggleButton(
          t('hire_fixed_price', fallback: "Fixed Price"),
          !isHourly,
          () {
            setState(() => isHourly = false);
          },
        ),
        const SizedBox(width: 12),
        _toggleButton(
          t('hire_hourly_price', fallback: "Hourly Price"),
          isHourly,
          () {
            setState(() => isHourly = true);
          },
        ),
      ],
    );
  }

  Widget _toggleButton(String text, bool active, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: active ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: AppColors.primary),
          ),
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: active ? Colors.white : AppColors.primary,
                    ),
                    color: active ? Colors.white : Colors.transparent,
                  ),
                  child: active
                      ? Center(
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.primary,
                            ),
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    text,
                    style: TextStyle(
                      color: active ? Colors.white : AppColors.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _fixedPriceSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OnboardingTextField(
            controller: totalAmountController,
            label: t('total_amount', fallback: "Total amount"),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 15),

          Text(
            t('deposit_into_escrow', fallback: "Deposit into Escrow"),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 5),

          _escrowOption(
            title: t(
              'deposit_whole_project',
              fallback: "Deposit for the whole project",
            ),
            value: true,
          ),
          _escrowOption(
            title: t(
              'deposit_lesser_amount',
              fallback: "Deposit a lesser amount for first milestone",
            ),
            value: false,
          ),

          const SizedBox(height: 10),

          if (depositFull)
            GestureDetector(
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (date != null) {
                  setState(() {
                    selectedDueDate = date;
                  });
                }
              },
              child: AbsorbPointer(
                child: OnboardingTextField(
                  controller: TextEditingController(
                    text: selectedDueDate != null
                        ? DateFormat('dd/MM/yyyy').format(selectedDueDate!)
                        : "",
                  ),
                  label: t('due_date', fallback: "Due Date"),
                  suffixIcon: Icons.calendar_today,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _escrowOption({required String title, required bool value}) {
    return GestureDetector(
      onTap: () => setState(() => depositFull = value),
      child: Row(
        children: [
          Radio<bool>(
            value: value,
            groupValue: depositFull,
            activeColor: AppColors.primary,
            onChanged: (v) => setState(() => depositFull = v!),
          ),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 14),
              overflow: TextOverflow.visible,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoBox() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, size: 16),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              t(
                'freelancer_profile_rate',
                fallback: "Freelancer's profile rate is \$25.00 /hr",
              ),
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _uploadBox() {
    return DottedBorder(
      borderType: BorderType.RRect,
      radius: const Radius.circular(12),
      dashPattern: const [6, 4],
      color: Colors.grey.shade400,
      strokeWidth: 1.2,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isUploading) ...[
              const SizedBox(
                height: 32,
                width: 32,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.green,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                t('uploading', fallback: "Uploading..."),
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ] else ...[
              const Icon(
                Icons.cloud_upload_outlined,
                color: AppColors.primary,
                size: 32,
              ),
              const SizedBox(height: 8),
              Text(
                t('upload_attachments', fallback: "Upload Attachments"),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                t('click_to_select_files', fallback: "Click to select files"),
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _termsCheckbox() {
    return Row(
      children: [
        Checkbox(
          value: agreed,
          activeColor: AppColors.primary,
          onChanged: (v) => setState(() => agreed = v!),
        ),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(color: Colors.black, fontSize: 13),
              children: [
                TextSpan(text: t('i_agree_to', fallback: "I agree to the ")),
                TextSpan(
                  text: t('terms_of_service', fallback: "Terms of Service"),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(text: t('including', fallback: ", including the ")),
                TextSpan(
                  text: t(
                    'user_agreement_privacy_policy',
                    fallback: "User Agreement & Privacy Policy",
                  ),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
