import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:upwrkz/Utils/auth_user.dart';
import 'package:upwrkz/core/widgets/textfields/pill_dropdown_field.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';

class SendProposal extends StatefulWidget {
  final String? projectId;
  final bool? isHourly;
  const SendProposal({super.key, this.projectId, this.isHourly});

  @override
  State<SendProposal> createState() => _SendProposalState();
}

class _SendProposalState extends State<SendProposal> {
  // ---------------- MAPS ----------------
  Map<String, String> jobTypeMap = {
    "0": "By Milestone",
    "1": "By Project",
  };

  Map<String, String> timelineMap = {
    "0": "Select Timeline",
  };

  // ---------------- VALUES ----------------
  String jobTypeValue = "By Milestone";
  String jobTypeKey = "0";
  bool isByMilestone = true;

  String timelineValue = "Select Timeline";
  String timelineKey = "0";

  DateTime? selectedDate;
  List<File> attachments = [];
  List<Map<String, dynamic>> uploadedFiles = [];

  // ---------------- LOADING STATE ----------------
  bool isLoading = false;
  bool isUploading = false;
  Map<String, dynamic>? projectOptions;
  List<Map<String, dynamic>> projectQuestions = [];
  Map<String, TextEditingController> questionControllers = {};

  // ---------------- BID DETAILS ----------------
  Map<String, dynamic>? bidDetails;
  bool isEditingExistingBid = false;
  bool isHired = false;
  List<Map<String, dynamic>> existingMilestonesData = [];
  List<Map<String, dynamic>> existingAttachmentsData = [];

  // ---------------- CONTROLLERS ----------------
  final TextEditingController bidAmountCtrl = TextEditingController();
  final TextEditingController coverCtrl = TextEditingController();

  List<Map<String, dynamic>> milestones = [];

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // ---------------- INIT ----------------
  @override
  void initState() {
    super.initState();
    _loadProposalOptions();
  }

  // ---------------- LOAD PROPOSAL OPTIONS ----------------
  Future<void> _loadProposalOptions() async {
    setState(() {
      isLoading = true;
    });

    try {
      final response = await AuthUser().callApi(
        method: "GET",
        api: "/projectdetails/options",
        requireAuth: true,
        data: {'pid': widget.projectId},
      );

      if (response is Map<String, dynamic> && response["status"] == 1) {
        final data = response["response"]?["data"];

        if (data != null && data is Map<String, dynamic>) {
          setState(() {
            projectOptions = data;
            bidDetails = data["getBidDetails"];
            isEditingExistingBid = bidDetails != null;
            
            // Check if user is already hired
            if (bidDetails != null && bidDetails!["is_hired"] == 1) {
              isHired = true;
            }

            // Update timeline dropdown from all_duration
            if (data["all_duration"] != null && data["all_duration"] is Map) {
              timelineMap = {"0": "Select Timeline"};

              final durationData = Map<String, dynamic>.from(data["all_duration"]);
              
              // Directly use the keys from API
              durationData.forEach((key, value) {
                if (value is Map && value["name"] != null) {
                  timelineMap[key] = value["name"].toString();
                }
              });

              // Set initial timeline value from bid details if available
              if (bidDetails != null && bidDetails!["bid_duration"] != null) {
                final bidDuration = bidDetails!["bid_duration"].toString();
                
                // Find the exact key match from the map
                if (timelineMap.containsKey(bidDuration)) {
                  timelineValue = timelineMap[bidDuration]!;
                  timelineKey = bidDuration;
                } else {
                  // Fallback: use first available option
                  timelineValue = timelineMap.values.firstWhere(
                    (value) => value != "Select Timeline",
                    orElse: () => timelineMap["0"]!,
                  );
                  timelineKey = timelineMap.entries.firstWhere(
                    (e) => e.value == timelineValue,
                    orElse: () => timelineMap.entries.first,
                  ).key;
                }
              } else {
                timelineValue = timelineMap["0"]!;
                timelineKey = "0";
              }
            }

            // Process project questions from API
            if (data["project_question"] != null && data["project_question"] is List) {
              final questions = List<Map<String, dynamic>>.from(data["project_question"]);
              projectQuestions = questions;

              // Create controllers for each API question
              for (var question in questions) {
                final questionId = question["question_id"]?.toString() ?? "";
                final questionText = question["question_title"]?.toString() ?? "";

                if (questionId.isNotEmpty) {
                  questionControllers[questionId] = TextEditingController(
                    text: question["question_answer"]?.toString() ?? "",
                  );
                }
              }
            }

            if (bidDetails != null) {
              _loadExistingBidDetails();
            } else {
              if (widget.isHourly != true && isByMilestone) {
                _addMilestone();
              }
            }
          });
        }
      }
    } catch (e) {
      if (!isEditingExistingBid && widget.isHourly != true && isByMilestone) {
        _addMilestone();
      }
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  // ---------------- LOAD EXISTING BID DETAILS ----------------
  void _loadExistingBidDetails() {
    if (bidDetails == null) return;

    if (bidDetails!["bid_details"] != null) {
      coverCtrl.text = bidDetails!["bid_details"].toString();
    }
    
    if (bidDetails!["bid_amount"] != null) {
      final amount = bidDetails!["bid_amount"].toString();
      if (bidDetails!["bid_by_project"] == "1") {
        // By Project
        jobTypeValue = "By Project";
        jobTypeKey = "1";
        isByMilestone = false;
      } else {
        // By Milestone or Hourly
        bidAmountCtrl.text = amount;
        jobTypeValue = "By Milestone";
        jobTypeKey = "0";
        isByMilestone = true;
      }
    }

    // FIXED: Preserve original attachment objects from API
    if (bidDetails!["bid_attachment"] != null && bidDetails!["bid_attachment"] is List) {
      existingAttachmentsData = List<Map<String, dynamic>>.from(bidDetails!["bid_attachment"]);
      uploadedFiles.clear();
      
      for (var attachment in existingAttachmentsData) {
        // Preserve the original object structure exactly as it came from API
        final originalAttachment = Map<String, dynamic>.from(attachment);
        
        // Add is_new flag to identify it as existing file
        originalAttachment["is_new"] = "0";
        
        uploadedFiles.add(originalAttachment);
      }
    }
    
    if (bidDetails!["milestone"] != null && bidDetails!["milestone"] is List && widget.isHourly != true && isByMilestone) {
      final List<dynamic> milestoneList = bidDetails!["milestone"];
      milestones.clear();
      
      for (var milestone in milestoneList) {
        final Map<String, dynamic> milestoneData = Map<String, dynamic>.from(milestone);
        
        final descCtrl = TextEditingController(
          text: milestoneData["bid_milestone_title"]?.toString() ?? "",
        );
        
        final amountCtrl = TextEditingController(
          text: milestoneData["bid_milestone_amount"]?.toString() ?? "",
        );
        
        DateTime? date;
        if (milestoneData["bid_milestone_due_date"] != null) {
          final dateStr = milestoneData["bid_milestone_due_date"].toString();
          try {
            date = DateTime.parse(dateStr);
          } catch (e) {
            print('Error parsing date: $dateStr, error: $e');
          }
        }
        
        milestones.add({
          "desc": descCtrl,
          "amount": amountCtrl,
          "date": date,
          "bid_milestone_id": milestoneData["bid_milestone_id"]?.toString(),
        });
      }
    } else if (widget.isHourly != true && isByMilestone && milestones.isEmpty) {
      _addMilestone();
    }
  }

  // ---------------- ATTACHMENT UPLOAD FUNCTION WITH AUTO-UPLOAD ----------------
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

  // ---------------- SHOW SUCCESS MODAL ----------------
  void _showSuccessModal(String title, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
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
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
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
                  if (mounted) {
                    Navigator.pop(context);
                  }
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
        "amount": TextEditingController(),
        "date": null,
        "bid_milestone_id": null,
      });
    });
  }

  void _removeMilestone(int index) {
    if (milestones.length <= 1) return;
    setState(() => milestones.removeAt(index));
  }

  // ---------------- FILE PICKER WITH AUTO UPLOAD ----------------
  Future<void> pickFiles() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.any,
    );
    if (result != null) {
      final files = result.paths.map((e) => File(e!)).toList();
      setState(() {
        attachments.addAll(files);
      });
      
      _autoUploadSelectedFiles(files);
    }
  }

  // ---------------- BUILD ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: const Sidebar(),
      backgroundColor: Colors.white,
      body: Column(
        children: [
          AppHeader(
            onMenuTap: () => _scaffoldKey.currentState!.openDrawer(),
            onNotificationTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificationScreen()),
              );
            },
            onLanguageTap: () {},
          ),

          Expanded(
            child: Stack(
              children: [
                SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      if (isEditingExistingBid)
                        Container(
                          margin: const EdgeInsets.only(bottom: 20),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.blue[50],
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.blue[100]!),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.edit, color: Colors.blue[700], size: 20),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  "Editing existing proposal",
                                  style: TextStyle(
                                    color: Colors.blue[800],
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Show hired message if user is already hired
                      if (isHired)
                        Container(
                          margin: const EdgeInsets.only(bottom: 20),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.green[50],
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.green[100]!),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.check_circle, color: Colors.green[700], size: 20),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  "Congratulations! You have been hired for this project.",
                                  style: TextStyle(
                                    color: Colors.green[800],
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      _card(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Hourly project: Show only hourly rate
                            if (widget.isHourly == true) ...[
                              _title("Hourly Rate"),
                              const SizedBox(height: 8),
                              _input(bidAmountCtrl, 52, hint: "Enter your hourly rate"),
                              Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Text(
                                  "This is an hourly project. Enter your hourly rate above.",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                            ] else ...[
                              // Non-hourly project: Show payment type
                              _title("Payment type"),
                              const SizedBox(height: 8),
                              PillDropdownField(
                                value: jobTypeValue,
                                options: jobTypeMap.values.toList(),
                                onChanged: (v) {
                                  setState(() {
                                    jobTypeValue = v!;
                                    jobTypeKey = jobTypeMap.entries
                                        .firstWhere((e) => e.value == v)
                                        .key;
                                    isByMilestone = jobTypeKey == "0";
                                    
                                    if (!isByMilestone) {
                                      milestones.clear();
                                    } else if (milestones.isEmpty) {
                                      _addMilestone();
                                    }
                                  });
                                },
                              ),

                              // By Milestone: Show milestones
                              if (isByMilestone) ...[
                                const SizedBox(height: 16),
                                _title("Add milestones"),
                                ...List.generate(
                                  milestones.length,
                                  (i) => _milestoneItem(i),
                                ),
                                const SizedBox(height: 10),
                                if (isEditingExistingBid || milestones.length > 0)
                                  GestureDetector(
                                    onTap: _addMilestone,
                                    child: _addMoreBtn(),
                                  ),
                              ],

                              // By Project: Show bid amount
                              if (!isByMilestone) ...[
                                const SizedBox(height: 16),
                                _title("Bid Amount"),
                                _input(bidAmountCtrl, 52, hint: "Enter total bid amount"),
                              ],
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      _card(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _title("Project timeline"),
                            const SizedBox(height: 8),
                            PillDropdownField(
                              value: timelineValue,
                              options: timelineMap.values.toList(),
                              onChanged: (v) {
                                setState(() {
                                  timelineValue = v!;
                                  timelineKey = timelineMap.entries
                                      .firstWhere((e) => e.value == v)
                                      .key;
                                });
                              },
                            ),

                            // PRICING SUMMARY CARD - Added here
                            Builder(
                              builder: (context) {
                                // Calculate dynamic pricing
                                double projectPrice = 0;
                                double serviceFee = 0;
                                double earnings = 0;
                                
                                try {
                                  if (widget.isHourly == true) {
                                    projectPrice = double.tryParse(bidAmountCtrl.text) ?? 0;
                                  } else if (isByMilestone) {
                                    // Calculate total from milestones
                                    for (var milestone in milestones) {
                                      projectPrice += double.tryParse(milestone["amount"].text) ?? 0;
                                    }
                                  } else {
                                    // By Project
                                    projectPrice = double.tryParse(bidAmountCtrl.text) ?? 0;
                                  }
                                  
                                  // Calculate service fee (10%)
                                  serviceFee = projectPrice * 0.10;
                                  earnings = projectPrice - serviceFee;
                                } catch (e) {
                                  // Handle any parsing errors
                                  projectPrice = 0;
                                  serviceFee = 0;
                                  earnings = 0;
                                }

                                // Only show pricing summary if there's a valid amount
                                if (projectPrice > 0) {
                                  return Column(
                                    children: [
                                      const SizedBox(height: 20),
                                      _title("Pricing Summary"),
                                      const SizedBox(height: 16),
                                      
                                      // Project Price
                                      _priceRow(
                                        title: "Project price",
                                        amount: "\$${projectPrice.toStringAsFixed(1)}",
                                        description: "This includes all milestones, and is the amount your client will see",
                                      ),
                                      
                                      const SizedBox(height: 12),
                                      
                                      // Service Fee
                                      _priceRow(
                                        title: "10% Service fee",
                                        amount: "-\$${serviceFee.toStringAsFixed(1)}",
                                        description: "",
                                        isServiceFee: true,
                                      ),
                                      
                                      const Divider(height: 20, thickness: 1),
                                      const SizedBox(height: 8),
                                      
                                      // Earnings
                                      _priceRow(
                                        title: "Earnings",
                                        amount: "\$${earnings.toStringAsFixed(1)}",
                                        description: "Your estimated payment, after service fees",
                                        isEarnings: true,
                                      ),
                                    ],
                                  );
                                } else {
                                  return const SizedBox.shrink();
                                }
                              },
                            ),

                            if (projectQuestions.isNotEmpty) ...[
                              const SizedBox(height: 20),
                              _title("Questions & Answers"),
                              const SizedBox(height: 12),

                              ...projectQuestions.asMap().entries.map((entry) {
                                final index = entry.key;
                                final question = entry.value;
                                final questionText = question["question_title"]?.toString() ?? "Question ${index + 1}";
                                final questionId = question["question_id"]?.toString() ?? questionText;

                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 16.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Q${index + 1}: $questionText",
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14,
                                          color: Colors.grey[800],
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      _questionAnswerInput(
                                        questionControllers[questionId] ?? TextEditingController(),
                                        60,
                                        hint: "Type your answer here...",
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ],

                            const SizedBox(height: 20),
                            _title("Cover Letter${projectOptions?["project_is_cover_required"] == "1" ? " *" : ""}"),
                            _input(coverCtrl, 120, hint: "Describe your proposal...", isRequired: projectOptions?["project_is_cover_required"] == "1"),

                            const SizedBox(height: 16),
                            _title("Attachment"),
                            GestureDetector(
                              onTap: isHired ? null : pickFiles, // Disable if hired
                              child: _uploadBox(),
                            ),
                            
                            if (uploadedFiles.isNotEmpty) ...[
                              const SizedBox(height: 16),
                              _title("Uploaded Files"),
                              const SizedBox(height: 8),
                              ...uploadedFiles.asMap().entries.map((entry) {
                                final index = entry.key;
                                final file = entry.value;
                                final isExistingFile = file["is_new"] == "0";
                                
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: isExistingFile ? Colors.amber[50] : Colors.grey[50],
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: isExistingFile ? Colors.amber[100]! : Colors.grey[200]!,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        isExistingFile ? Icons.attach_file : Icons.cloud_done,
                                        size: 16,
                                        color: isExistingFile ? Colors.amber[700] : Colors.green,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              file["original_name"]?.toString() ?? "File ${index + 1}",
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: isExistingFile ? Colors.amber[800] : Colors.grey[800],
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              isExistingFile 
                                                ? "Existing file" 
                                                : "Newly uploaded",
                                              style: TextStyle(
                                                fontSize: 10,
                                                color: isExistingFile ? Colors.amber[600] : Colors.grey[600],
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (!isHired) // Only show delete button if not hired
                                      IconButton(
                                        icon: Icon(
                                          Icons.close,
                                          size: 16,
                                          color: isExistingFile ? Colors.amber[700] : Colors.red,
                                        ),
                                        onPressed: () => _deleteUploadedFile(index),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ],
                            
                            if (isUploading) ...[
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.blue[50],
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.blue[100]!),
                                ),
                                child: Row(
                                  children: [
                                    const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        "Uploading ${attachments.length} file(s)...",
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.blue[800],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 80),
                    ],
                  ),
                ),
                
                if (isLoading)
                  Container(
                    color: Colors.black.withOpacity(0.3),
                    child: const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(color: Colors.green),
                          SizedBox(height: 16),
                          Text(
                            "Loading...",
                            style: TextStyle(color: Colors.white, fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),

      // Only show submit button if user is not hired
      bottomNavigationBar: isHired ? null : Container(
        height: 60,
        color: Colors.green,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: submitProposal,
            child: Center(
              child: Text(
                isEditingExistingBid ? "Update Proposal" : "Submit Proposal",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------- SUBMIT ----------------
  Future<void> submitProposal() async {
    // Don't allow submission if hired
    if (isHired) {
      _showError("You have already been hired for this project");
      return;
    }

    // For hourly projects, we only need to validate bid amount
    if (widget.isHourly == true) {
      if (bidAmountCtrl.text.isEmpty) {
        _showError("Please enter your hourly rate");
        return;
      }
    } else {
      // Non-hourly projects
      if (isByMilestone) {
        bool hasEmptyMilestone = false;
        for (var milestone in milestones) {
          if (milestone["desc"].text.isEmpty ||
              milestone["amount"].text.isEmpty ||
              milestone["date"] == null) {
            hasEmptyMilestone = true;
            break;
          }
        }

        if (hasEmptyMilestone) {
          _showError("Please fill all milestone details");
          return;
        }
      } else {
        // By Project
        if (bidAmountCtrl.text.isEmpty) {
          _showError("Please enter bid amount");
          return;
        }
      }
    }

    if (timelineKey == "0" && (!isEditingExistingBid || bidDetails?["bid_duration"] == null)) {
      _showError("Please select a timeline");
      return;
    }

    if ((projectOptions?["project_is_cover_required"] == "1") && coverCtrl.text.isEmpty) {
      _showError("Cover letter is required");
      return;
    }

    if (isUploading) {
      _showError("Please wait for files to finish uploading");
      return;
    }

    // Prepare question data
    List<Map<String, dynamic>> questionDataJson = [];
    for (var question in projectQuestions) {
      final questionId = question["question_id"]?.toString() ?? "";
      final controller = questionControllers[questionId];

      if (controller != null) {
        questionDataJson.add({
          "question_id": questionId,
          "question_answer": controller.text.isNotEmpty ? controller.text : "",
        });
      }
    }

    // Prepare milestone data (not applicable for hourly projects or By Project)
    List<Map<String, dynamic>> milestoneDataJson = [];
    if (isByMilestone && widget.isHourly != true) {
      for (var milestone in milestones) {
        if (milestone["date"] != null) {
          final date = milestone["date"] as DateTime;
          final formattedDate = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";

          final milestoneData = {
            "milestone_title": milestone["desc"].text,
            "milestone_due_date": formattedDate,
            "milestone_amount": milestone["amount"].text,
          };

          if (milestone["bid_milestone_id"] != null) {
            milestoneData["bid_milestone_id"] = milestone["bid_milestone_id"];
          }

          milestoneDataJson.add(milestoneData);
        }
      }
    }

    List<Map<String, dynamic>> projectfileData = [];

    for (var file in uploadedFiles) {
      if (file["is_new"] == "0") {
        final originalFile = Map<String, dynamic>.from(file);
        originalFile.remove("is_new");
        projectfileData.add(originalFile);
      } else {
        projectfileData.add({
          "file_name": file["file_name"]?.toString() ?? "",
          "original_name": file["original_name"]?.toString() ?? "",
          "is_new": "1",
        });
      }
    }

    // Prepare payload
    final payload = {
      "pid": widget.projectId,
      "bid_details": coverCtrl.text.isNotEmpty ? coverCtrl.text : (bidDetails?["bid_details"]?.toString() ?? ""),
      "projectfile": json.encode(projectfileData),
      "bid_duration": _getTimelineKey(),
      "question_data_json": json.encode(questionDataJson),
    };

    // Handle bid_by_project
    if (widget.isHourly == true) {
      // For hourly projects
      payload["bid_by_project"] = "0";
      payload["bid_amount"] = bidAmountCtrl.text.isNotEmpty 
          ? bidAmountCtrl.text 
          : (bidDetails?["bid_amount"]?.toString() ?? "");
      payload["milestone_data_json"] = "[]";
    } else {
      // For non-hourly projects
      payload["bid_by_project"] = isByMilestone ? "0" : "1";
      payload["bid_amount"] = bidAmountCtrl.text.isNotEmpty 
          ? bidAmountCtrl.text 
          : (bidDetails?["bid_amount"]?.toString() ?? "");
      
      // Handle milestone data
      if (isByMilestone) {
        payload["milestone_data_json"] = milestoneDataJson.isNotEmpty 
            ? json.encode(milestoneDataJson) 
            : "[]";
      } else {
        payload["milestone_data_json"] = "[]";
      }
    }
    
    if (isEditingExistingBid && bidDetails != null && bidDetails!["bid_id"] != null) {
      payload["bid_id"] = bidDetails!["bid_id"].toString();
    }
    
    if (timelineKey == "0" && bidDetails != null && bidDetails!["bid_duration"] != null) {
      payload["bid_duration"] = bidDetails!["bid_duration"].toString();
    }
    
    try {
      setState(() {
        isLoading = true;
      });

      final response = await AuthUser().callApi(
        method: "CUSTOM_POST",
        api: "/projectdetails/applybid",
        requireAuth: true,
        data: payload,
      );
      setState(() {
        isLoading = false;
      });

      if (response is Map<String, dynamic> && response["status"] == 1) {
        // Show success modal instead of just snackbar
        _showSuccessModal(
          isEditingExistingBid ? "Proposal Updated!" : "Proposal Submitted!",
          isEditingExistingBid 
            ? "Your proposal has been successfully updated."
            : "Your proposal has been successfully submitted to the client.",
        );
      } else {
        _showError(response?["message"]?.toString() ?? "Failed to submit proposal");
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      _showError("Error submitting proposal: $e");
    }
  }

  // ---------------- HELPER FUNCTIONS ----------------
  String _getTimelineKey() {
    final entry = timelineMap.entries.firstWhere(
      (e) => e.value == timelineValue,
      orElse: () => timelineMap.entries.first,
    );
    return entry.key == "0" ? "" : entry.key;
  }

  // ---------------- UI PARTS ----------------
  Widget _milestoneItem(int i) {
    return Column(
      children: [
        _input(milestones[i]["desc"], 90, hint: "Milestone description"),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: isHired ? null : () async { // Disable if hired
                  final d = await showDatePicker(
                    context: context,
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2035),
                    initialDate: DateTime.now(),
                  );
                  if (d != null) setState(() => milestones[i]["date"] = d);
                },
                child: _dateBox(milestones[i]["date"]),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _input(milestones[i]["amount"], 52, hint: "Amount"),
            ),
            if (milestones.length > 1 && !isHired) // Only show remove if not hired
              IconButton(
                icon: const Icon(Icons.close, color: Colors.red),
                onPressed: () => _removeMilestone(i),
              ),
          ],
        ),
        const SizedBox(height: 14),
      ],
    );
  }

  Widget _card(Widget child) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.backgroundColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: child,
      );

  Widget _title(String t) => Text(
        t,
        style: const TextStyle(fontWeight: FontWeight.w600),
      );

  Widget _input(
    TextEditingController c,
    double h, {
    String hint = "",
    bool isRequired = false,
  }) =>
      Container(
        height: h,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: isHired ? Colors.grey[100] : Colors.white, // Grey background if hired
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.black12),
        ),
        child: TextField(
          controller: c,
          maxLines: null,
          expands: h > 60,
          enabled: !isHired, // Disable if hired
          keyboardType: hint.toLowerCase().contains("amount")
              ? const TextInputType.numberWithOptions(decimal: true)
              : TextInputType.text,
          decoration: InputDecoration(
            hintText: isRequired ? "$hint *" : hint,
            border: InputBorder.none,
          ),
        ),
      );

  Widget _questionAnswerInput(
    TextEditingController c,
    double h, {
    String hint = "",
  }) =>
      Container(
        height: h,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isHired ? Colors.grey[100] : Colors.white, // Grey background if hired
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: TextField(
          controller: c,
          maxLines: null,
          expands: h > 60,
          enabled: !isHired, // Disable if hired
          decoration: InputDecoration(
            hintText: hint,
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
          ),
        ),
      );

  Widget _dateBox(DateTime? d) => Container(
        height: 52,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: isHired ? Colors.grey[100] : Colors.white, // Grey background if hired
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.black12),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today, size: 18, color: Colors.grey),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                d == null ? "Due date" : "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}",
                style: TextStyle(
                  color: d == null ? Colors.grey[600] : Colors.black,
                ),
              ),
            ),
          ],
        ),
      );

  Widget _addMoreBtn() => Container(
        height: 48,
        width: double.infinity,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border.all(color: isHired ? Colors.grey : Colors.green, width: 1.5), // Grey if hired
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add, color: isHired ? Colors.grey : Colors.green, size: 18), // Grey if hired
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                "Add More Milestone",
                style: TextStyle(
                  color: isHired ? Colors.grey : Colors.green, // Grey if hired
                  fontSize: 14,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );

  Widget _uploadBox() => DottedBorder(
        color: isHired ? Colors.grey : Colors.black45, // Grey if hired
        dashPattern: const [6, 4],
        radius: const Radius.circular(14),
        child: Container(
          height: 120,
          width: double.infinity,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.cloud_upload, color: isHired ? Colors.grey : Colors.green, size: 36), // Grey if hired
                const SizedBox(height: 8),
                Text("Upload File", style: TextStyle(color: isHired ? Colors.grey : Colors.black)), // Grey if hired
                if (attachments.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      "${attachments.length} file(s) selected",
                      style: TextStyle(fontSize: 12, color: isHired ? Colors.grey : Colors.green), // Grey if hired
                    ),
                  ),
              ],
            ),
          ),
        ),
      );

  Widget _priceRow({
    required String title,
    required String amount,
    required String description,
    bool isServiceFee = false,
    bool isEarnings = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isEarnings ? FontWeight.bold : FontWeight.normal,
                color: isEarnings ? Colors.green : Colors.black,
              ),
            ),
            Text(
              amount,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isEarnings ? FontWeight.bold : FontWeight.normal,
                color: isServiceFee ? Colors.red : (isEarnings ? Colors.green : Colors.black),
              ),
            ),
          ],
        ),
        if (description.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4.0),
            child: Text(
              description,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ),
      ],
    );
  }
}