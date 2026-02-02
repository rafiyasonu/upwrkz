import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:upwrkz/Utils/auth_user.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/widgets/buttons/full_width_button.dart';
import '../../../../core/widgets/textfields/onboarding_textfield.dart';
import '../../../../core/widgets/textfields/pill_description_field.dart';

class HireFreelancer extends StatefulWidget {
  final String projectId;
  final String projectTitle;
  final String bidId;
  final String memberId;

  const HireFreelancer({
    super.key,
    required this.projectId,
    required this.projectTitle,
    required this.bidId,
    required this.memberId,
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
  bool isLoading = false; // Added missing isLoading variable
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
    // Set default contract title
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

  // ---------------- SHOW SUCCESS MODAL ----------------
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
                  Navigator.pop(context);
                  Navigator.pop(context); // Close the hire screen too
                },
                child: const Text(
                  "OK",
                  style: TextStyle(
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

  // ---------------- MILESTONE LOGIC ----------------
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

  // ---------------- HIRE FUNCTION ----------------
  Future<void> saveAndHire() async {
    // Validate required fields
    if (contractTitleController.text.isEmpty) {
      _showError("Please enter contract title");
      return;
    }

    if (isHourly && hourlyRateController.text.isEmpty) {
      _showError("Please enter hourly rate");
      return;
    }

    if (!isHourly && totalAmountController.text.isEmpty) {
      _showError("Please enter total amount");
      return;
    }

    if (!isHourly && !depositFull) {
      // Validate milestones if deposit is not full
      for (int i = 0; i < milestones.length; i++) {
        final milestone = milestones[i];
        if (milestone["desc"].text.isEmpty) {
          _showError("Please enter description for milestone ${i + 1}");
          return;
        }
        if (milestone["date"] == null) {
          _showError("Please select due date for milestone ${i + 1}");
          return;
        }
        if (milestone["amount"].text.isEmpty) {
          _showError("Please enter amount for milestone ${i + 1}");
          return;
        }
      }
    }

    if (descriptionController.text.isEmpty) {
      _showError("Please enter description");
      return;
    }

    if (!agreed) {
      _showError("Please agree to terms and conditions");
      return;
    }
     print('seleceted freelnacer in hire :${ widget.memberId}');
     print('seleceted freelnacer in hire :${ widget.projectId}');
    // Prepare data for API
    final Map<String, dynamic> hireData = {
      "pid": widget.projectId,
      "bid": widget.memberId,
      "title": contractTitleController.text,
      "is_hourly": isHourly ? "1" : "0",
      "bid_details": descriptionController.text,
      "i_agree": "1",
      "bid_by_project": depositFull ? "1" : "0",
    };

    if (isHourly) {
      hireData["bid_amount"] = hourlyRateController.text;
      hireData["max_hour_limit"] = weeklyLimitController.text;
    } else {
      hireData["bid_amount"] = totalAmountController.text;

      if (depositFull) {
        // Full deposit - use due_date
        if (selectedDueDate != null) {
          hireData["milestone_due_date"] = DateFormat('yyyy-MM-dd').format(selectedDueDate!);
        }
      } else {
        // Milestone deposit - send milestones array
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

    // Add uploaded files if any
    if (uploadedFiles.isNotEmpty) {
      hireData["projectfile"] = json.encode(uploadedFiles);
    }

    print('Payload :${hireData}');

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
      print('Response hire :${response}');

      setState(() {
        isLoading = false;
      });

      if (response is Map<String, dynamic> && response["status"] == 1) {
        _showSuccessModal(
          "Hire Successful!",
          "You have successfully hired the freelancer for this project.",
        );
      } else {
        _showError(
          response?["message"]?.toString() ?? "Failed to submit proposal",
        );
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      _showError("Error submitting proposal: $e");
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showSuccess(String message) {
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
            hintText: "Description",
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8),
            ),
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
                              ? DateFormat('dd/MM/yyyy').format(milestones[index]["date"] as DateTime)
                              : "Due date ▼",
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
                  hintText: "Amount",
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
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Milestones",
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          ),
          const SizedBox(height: 10),

          /// ✅ RENDER ALL MILESTONES
          ...List.generate(milestones.length, _milestoneItem),

          const SizedBox(height: 5),

          /// ✅ ADD MORE BUTTON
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
                children: const [
                  Icon(Icons.add, color: Colors.green, size: 18),
                  SizedBox(width: 6),
                  Text(
                    "Add More Milestone",
                    style: TextStyle(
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
        _showError("File does not exist: ${file.path}");
        return false;
      }

      final fileSize = await file.length();
      const maxSize = 10 * 1024 * 1024; // 10MB limit
      
      if (fileSize > maxSize) {
        _showError("File size exceeds limit (${(maxSize / 1024 / 1024).toStringAsFixed(0)}MB)");
        return false;
      }

      // Show uploading status for individual file
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Uploading ${file.path.split('/').last}..."),
          duration: const Duration(seconds: 2),
        ),
      );

      final response = await AuthUser().callApi(
        method: "CUSTOM_POST",
        api: "/upload_attachment",
        requireAuth: true,
        data: {
          "from": "bid",
          "fileinput": file,
        },
      );
      
      print('upload file resp ${response}');
      
      if (response is Map<String, dynamic> && response["status"] == 1) {
        final uploadResponse = response["response"]?["upload_response"];
        
        if (uploadResponse != null && uploadResponse is Map<String, dynamic>) {
          setState(() {
            uploadedFiles.add(uploadResponse);
          });
          setState(() {
            attachments.removeWhere((f) => f.path == file.path);
          });
          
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
      _showError("Upload error: ${e.toString()}");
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
    int totalCount = files.length;
    
    // Show initial progress
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Uploading $totalCount file(s)..."),
        duration: const Duration(seconds: 3),
      ),
    );
    
    // Upload files sequentially to avoid overwhelming the server
    for (int i = 0; i < files.length; i++) {
      final file = files[i];
      
      // Show progress for each file
      if (files.length > 1) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Uploading file ${i + 1} of $totalCount..."),
            duration: const Duration(seconds: 2),
          ),
        );
      }
      
      final success = await _uploadAttachment(file);
      if (success) successCount++;
    }

    setState(() {
      isUploading = false;
    });

    if (successCount > 0) {
      if (successCount == totalCount) {
        _showSuccess("All $successCount file(s) uploaded successfully!");
      } else {
        _showSuccess("$successCount of $totalCount file(s) uploaded successfully!");
      }
    } else if (totalCount > 0) {
      _showError("Failed to upload files. Please try again.");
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
            content: Text(
              "Are you sure you want to remove ${file["original_name"]} from this proposal?",
            ),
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
                child: const Text(
                  "Remove",
                  style: TextStyle(color: Colors.red),
                ),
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

  // ---------------- FILE PICKER WITH AUTO UPLOAD ----------------
  Future<void> _pickFiles() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.any,
    );
    
    if (result != null && result.files.isNotEmpty) {
      final files = result.paths.where((path) => path != null).map((path) => File(path!)).toList();
      
      if (files.isNotEmpty) {
        // Clear any previously selected files that weren't uploaded yet
        setState(() {
          attachments.clear();
          attachments.addAll(files);
        });
        
        // Auto upload all selected files
        await _autoUploadSelectedFiles(files);
      }
    }
  }

  // ---------------- RETRY FAILED UPLOADS ----------------
  void _retryFailedUploads() {
    if (attachments.isNotEmpty) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Retry Uploads"),
          content: Text("You have ${attachments.length} file(s) that failed to upload. Retry upload?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _autoUploadSelectedFiles(attachments);
              },
              child: const Text("Retry"),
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
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Row(
            children: [
              const Icon(Icons.insert_drive_file, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  file["original_name"]?.toString() ?? "Unknown file",
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.red),
                onPressed: () => _deleteUploadedFile(index),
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
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        elevation: 0,
        toolbarHeight: 40,
        backgroundColor: AppColors.backgroundColor,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Hire for ${widget.projectTitle}",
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
                  label: "Contract Title",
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
                          color: Colors.black.withOpacity(0.05),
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
                          label: "Hourly Rate",
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 15),
                        _infoBox(),
                        const SizedBox(height: 15),
                        OnboardingTextField(
                          controller: weeklyLimitController,
                          label: "Weekly Limit (hours)",
                          keyboardType: TextInputType.number,
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  _fixedPriceSection(),
                  const SizedBox(height: 15),

                  // Show milestone section only when "Deposit a lesser amount" is selected
                  if (!depositFull) _milestoneSection(),
                ],

                const SizedBox(height: 15),
                PillDescriptionField(
                  controller: descriptionController,
                  hintText: "Write contract description here...",
                ),
                const SizedBox(height: 15),

                if (isUploading) const LinearProgressIndicator(),

                GestureDetector(
                  onTap: isUploading ? null : _pickFiles,
                  child: _uploadBox(),
                ),
                
                // Show retry button if there are failed uploads
                if (attachments.isNotEmpty && !isUploading)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: GestureDetector(
                      onTap: _retryFailedUploads,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.orange),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.refresh, color: Colors.orange, size: 16),
                            SizedBox(width: 4),
                            Text(
                              "Retry ${attachments.length} failed upload(s)",
                              style: TextStyle(color: Colors.orange, fontSize: 12),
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
                  title: "Hire Freelancer",
                  onTap: saveAndHire,
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
          if (isLoading)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: const Center(
                child: CircularProgressIndicator(),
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
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 22,
            backgroundImage: NetworkImage("https://i.pravatar.cc/150?img=3"),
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
                        "Ashish Surname",
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      children: const [
                        Icon(Icons.star, color: Colors.orange, size: 16),
                        SizedBox(width: 4),
                        Text("4.0", style: TextStyle(fontSize: 12)),
                        Text(
                          " (14)",
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  "Sr. Mobile App Developer",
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
        _toggleButton("Fixed Price", !isHourly, () {
          setState(() => isHourly = false);
        }),
        const SizedBox(width: 12),
        _toggleButton("Hourly Price", isHourly, () {
          setState(() => isHourly = true);
        }),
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
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OnboardingTextField(
            controller: totalAmountController,
            label: "Total amount",
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 15),

          const Text(
            "Deposit into Escrow",
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 5),

          _escrowOption(title: "Deposit for the whole project", value: true),
          _escrowOption(
            title: "Deposit a lesser amount for first milestone",
            value: false,
          ),

          const SizedBox(height: 10),

          // Show due date only when full deposit is selected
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
                  label: "Due Date",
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
        children: const [
          Icon(Icons.info_outline, size: 16),
          SizedBox(width: 4),
          Expanded(
            child: Text(
              "Freelancer's profile rate is \$25.00 /hr",
              style: TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _uploadBox() {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary, width: 1.2),
      ),
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.upload_file, color: AppColors.primary),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                isUploading ? "Uploading..." : "Upload Attachments",
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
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
            text: const TextSpan(
              style: TextStyle(color: Colors.black, fontSize: 13),
              children: [
                TextSpan(text: "I agree to the "),
                TextSpan(
                  text: "Terms of Service",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(text: ", including the "),
                TextSpan(
                  text: "User Agreement & Privacy Policy",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}