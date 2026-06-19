import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:upwrkz/Utils/auth_user.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/localization/t.dart';
import 'package:upwrkz/core/widgets/textfields/pill_dropdown_field.dart';

import '../../../../core/widgets/sidebar/sidebar.dart';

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
    "0": t('milestone', fallback: "Milestone"),
    "1": t('project', fallback: "Project"),
  };

  Map<String, String> timelineMap = {
    "0": t('select_timeline', fallback: "Select Timeline"),
  };

  // ---------------- VALUES ----------------
  String jobTypeValue = t('milestone', fallback: "Milestone");
  String jobTypeKey = "0";
  bool isByMilestone = true;

  String timelineValue = t('select_timeline', fallback: "Select Timeline");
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

  // Controllers for bottom sheet
  late TextEditingController _milestoneDescCtrl;
  late TextEditingController _milestoneAmountCtrl;
  DateTime? _milestoneDate;
  int? _editingMilestoneIndex;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // ---------------- INIT ----------------
  @override
  void initState() {
    super.initState();
    _milestoneDescCtrl = TextEditingController();
    _milestoneAmountCtrl = TextEditingController();

    // Add listener to bidAmountCtrl for real-time updates
    bidAmountCtrl.addListener(_onBidAmountChanged);

    _loadProposalOptions();
  }

  @override
  void dispose() {
    _milestoneDescCtrl.dispose();
    _milestoneAmountCtrl.dispose();
    bidAmountCtrl.removeListener(_onBidAmountChanged);
    bidAmountCtrl.dispose();
    super.dispose();
  }

  // ---------------- LISTENER FOR BID AMOUNT CHANGES ----------------
  void _onBidAmountChanged() {
    // Trigger a rebuild when the bid amount changes
    setState(() {
      // Just need to trigger setState to rebuild the UI
    });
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
              timelineMap = {"0": t('select_timeline', fallback: "Select Timeline")};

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
                        (value) => value != t('select_timeline', fallback: "Select Timeline"),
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
                // Don't add initial milestone here - let user add via button
                milestones = [];
              }
            }
          });
        }
      }
    } catch (e) {
      if (!isEditingExistingBid && widget.isHourly != true && isByMilestone) {
        milestones = [];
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
        jobTypeValue = t('project', fallback: "Project");
        jobTypeKey = "1";
        isByMilestone = false;
      } else {
        bidAmountCtrl.text = amount;
        jobTypeValue = t('milestone', fallback: "Milestone");
        jobTypeKey = "0";
        isByMilestone = true;
      }
    }

    if (bidDetails!["bid_attachment"] != null && bidDetails!["bid_attachment"] is List) {
      existingAttachmentsData = List<Map<String, dynamic>>.from(bidDetails!["bid_attachment"]);
      uploadedFiles.clear();

      for (var attachment in existingAttachmentsData) {
        final originalAttachment = Map<String, dynamic>.from(attachment);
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
    } else if (widget.isHourly != true && isByMilestone) {
      milestones = [];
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

          // _showSuccess("File uploaded successfully");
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
      _showSuccess(t('files_uploaded_success', fallback: "File uploaded successfully!"));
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
            title: Text(t('remove_file', fallback: "Remove File?")),
            content: Text(t('confirm_remove_file', fallback: "Are you sure you want to remove ${file["original_name"]} from this proposal?")),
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
                  _showSuccess(t('file_removed_from_proposal', fallback: "File removed from proposal"));
                },
                child: Text(t('remove', fallback: "Remove"), style: const TextStyle(color: Colors.red)),
              ),
            ],
          ),
        );
      } else {
        // For new files, just remove
        setState(() {
          uploadedFiles.removeAt(index);
        });
        _showSuccess(t('file_removed', fallback: "File removed"));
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

  // ---------------- MILESTONE LOGIC ----------------
  void _showMilestoneBottomSheet({int? editIndex}) {
    if (isHired) return;

    // Clear controllers
    _milestoneDescCtrl.clear();
    _milestoneAmountCtrl.clear();
    _milestoneDate = null;
    _editingMilestoneIndex = editIndex;

    // If editing, populate controllers with existing data
    if (editIndex != null && editIndex < milestones.length) {
      final milestone = milestones[editIndex];
      _milestoneDescCtrl.text = milestone["desc"].text;
      _milestoneAmountCtrl.text = milestone["amount"].text;
      _milestoneDate = milestone["date"];
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 16,
            right: 16,
            top: 16,
          ),
          child: StatefulBuilder(
            builder: (context, setSheetState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Color(0xFFF6F4F1),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 0),

                  // Title
                  Text(
                    editIndex != null ? t('edit_milestone', fallback: "Edit Milestone") : t('add_milestone', fallback: "Add Milestone"),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Description Field - "Write about yourself"
                  Container(
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextField(
                      controller: _milestoneDescCtrl,
                      maxLines: 5,
                      textAlignVertical: TextAlignVertical.top,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: t('write_about_yourself', fallback: "Write about yourself"),
                        hintStyle: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),

                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Colors.black12,
                            width: 1,
                          ),
                        ),

                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Colors.black12,
                            width: 1,
                          ),
                        ),

                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),

                        contentPadding: const EdgeInsets.all(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Date and Amount Row
                  Row(
                    children: [
                      // Date Picker
                      Expanded(
                        child: GestureDetector(
                          onTap: () async {
                            final d = await showDatePicker(
                              context: context,
                              firstDate: DateTime.now(),
                              lastDate: DateTime(2035),
                              initialDate: _milestoneDate ?? DateTime.now(),
                            );
                            if (d != null) {
                              setSheetState(() {
                                _milestoneDate = d;
                              });
                            }
                          },
                          child: Container(
                            height: 50,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.black12,
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.calendar_today, size: 18, color: Colors.grey),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _milestoneDate == null
                                        ? t('date', fallback: "Date")
                                        : "${_milestoneDate!.day.toString().padLeft(2, '0')} ${_getMonthAbbr(_milestoneDate!.month)} ${_milestoneDate!.year}",
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Amount Field
                      Expanded(
                        child: Container(
                          height: 50,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.black12,
                              width: 1,
                            ),
                          ),
                          child: TextField(
                            controller: _milestoneAmountCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: InputDecoration(
                              hintText: t('amount', fallback: "Amount"),
                              hintStyle: const TextStyle(    fontWeight: FontWeight.w600,
                                  fontSize: 13),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        if (_milestoneDescCtrl.text.isEmpty) {
                          _showError(t('please_enter_milestone_description', fallback: "Please enter milestone description"));
                          return;
                        }
                        if (_milestoneAmountCtrl.text.isEmpty) {
                          _showError(t('please_enter_milestone_amount', fallback: "Please enter milestone amount"));
                          return;
                        }
                        if (_milestoneDate == null) {
                          _showError(t('please_select_due_date', fallback: "Please select due date"));
                          return;
                        }

                        setState(() {
                          if (editIndex != null) {
                            // Update existing milestone
                            final milestone = milestones[editIndex];
                            milestone["desc"].text = _milestoneDescCtrl.text;
                            milestone["amount"].text = _milestoneAmountCtrl.text;
                            milestone["date"] = _milestoneDate;
                          } else {
                            // Add new milestone
                            milestones.add({
                              "desc": TextEditingController(text: _milestoneDescCtrl.text),
                              "amount": TextEditingController(text: _milestoneAmountCtrl.text),
                              "date": _milestoneDate,
                              "bid_milestone_id": null,
                            });
                          }
                        });

                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF64BE43),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: Text(
                        t('save', fallback: "Save"),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              );
            },
          ),
        );
      },
    );
  }

  String _getMonthAbbr(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month - 1];
  }

  void _removeMilestone(int index) {
    if (milestones.length <= 1) {
      // If it's the last milestone, just clear it instead of removing
      setState(() {
        milestones[index]["desc"].clear();
        milestones[index]["amount"].clear();
        milestones[index]["date"] = null;
      });
    } else {
      setState(() {
        // Dispose controllers before removing
        milestones[index]["desc"].dispose();
        milestones[index]["amount"].dispose();
        milestones.removeAt(index);
      });
    }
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
      backgroundColor: Color(0xFFF6F4F1),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsetsGeometry.fromSTEB(16, 40, 16, 0),
            child: Row(
              children: [
                /// Back
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: const Icon(
                    Icons.arrow_back,
                    size: 24,
                    color: Colors.black,
                  ),
                ),

                const SizedBox(width: 12),

                /// Title
                Text(
                  t('send_proposal', fallback: "Send Proposal"),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),

              ],
            ),
          ),

          Expanded(
            child: Stack(
              children: [
                SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isEditingExistingBid)
                      // Container(
                      //   margin: const EdgeInsets.only(bottom: 20),
                      //   padding: const EdgeInsets.all(16),
                      //   decoration: BoxDecoration(
                      //     color: Colors.blue[50],
                      //     borderRadius: BorderRadius.circular(12),
                      //     border: Border.all(color: Colors.blue[100]!),
                      //   ),
                      //   child: Row(
                      //     children: [
                      //       Icon(Icons.edit, color: Colors.blue[700], size: 20),
                      //       const SizedBox(width: 10),
                      //       Expanded(
                      //         child: Text(
                      //           "Editing existing proposal",
                      //           style: TextStyle(
                      //             color: Colors.blue[800],
                      //             fontWeight: FontWeight.w600,
                      //             fontSize: 14,
                      //           ),
                      //         ),
                      //       ),
                      //     ],
                      //   ),
                      // ),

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
                                    t('congratulations_hired', fallback: "Congratulations! You have been hired for this project."),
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

                      const SizedBox(height: 20),

                      // Hide Payment Type section for hourly projects
                      if (widget.isHourly != true) ...[
                        // Payment Type Section
                        Text(
                          t('payment_type', fallback: "Payment Type"),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Radio Buttons for Milestone/Project
                        Row(
                          children: [
                            Expanded(
                              child: _buildRadioTile(
                                title: t('milestonee', fallback: "Milestone"),
                                value: t('milestone', fallback: "Milestone"),
                                groupValue: jobTypeValue,
                                onChanged: (v) {
                                  setState(() {
                                    jobTypeValue = v!;
                                    jobTypeKey = jobTypeMap.entries
                                        .firstWhere((e) => e.value == v)
                                        .key;
                                    isByMilestone = jobTypeKey == "0";

                                    if (!isByMilestone) {
                                      // Dispose milestone controllers when switching to By Project
                                      for (var milestone in milestones) {
                                        milestone["desc"].dispose();
                                        milestone["amount"].dispose();
                                      }
                                      milestones.clear();
                                    }
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildRadioTile(
                                title: t('project', fallback: "Project"),
                                value: t('project', fallback: "Project"),
                                groupValue: jobTypeValue,
                                onChanged: (v) {
                                  setState(() {
                                    jobTypeValue = v!;
                                    jobTypeKey = jobTypeMap.entries
                                        .firstWhere((e) => e.value == v)
                                        .key;
                                    isByMilestone = jobTypeKey == "0";

                                    if (!isByMilestone) {
                                      // Dispose milestone controllers when switching to By Project
                                      for (var milestone in milestones) {
                                        milestone["desc"].dispose();
                                        milestone["amount"].dispose();
                                      }
                                      milestones.clear();
                                    }
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                      ],

                      // Hourly rate or Bid amount based on selection
                      if (widget.isHourly == true) ...[
                        const SizedBox(height: 15),
                        TextField(
                          controller: bidAmountCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          enabled: !isHired,
                          decoration: InputDecoration(
                            hintText: t('enter_hourly_rate', fallback: "Enter your hourly rate"),
                            hintStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                            filled: true,
                            fillColor: Colors.transparent,
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(13),
                              borderSide: const BorderSide(color: Colors.black12),
                            ),

                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(13),
                              borderSide: const BorderSide(color: Colors.black12),
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          ),
                        ),
                      ] else if (isByMilestone) ...[
                        const SizedBox(height: 15),
                        // Add Milestone Button
                        GestureDetector(
                          onTap: isHired ? null : () => _showMilestoneBottomSheet(),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                            decoration: BoxDecoration(
                              color: Colors.transparent,
                              borderRadius: BorderRadius.circular(13),
                              border: Border.all(
                                color: Colors.grey.shade300,
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.add,
                                  color: isHired ? Colors.grey : Colors.grey.shade700,
                                  size: 22,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  t('add_milestone', fallback: "Add Milestone"),
                                  style: TextStyle(
                                    color: isHired ? Colors.grey : Colors.grey.shade700,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // By Milestone: Show Add Milestone button and list
                        if (milestones.isNotEmpty) ...[
                          const SizedBox(height: 15),
                          ...List.generate(
                            milestones.length,
                                (i) => _milestoneSummaryItem(i),
                          ),
                        ],

                      ] else if (!isByMilestone) ...[
                        // By Project: Show Bid Amount
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey[50],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t('bid_amount', fallback: "Bid Amount"),
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: bidAmountCtrl,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                enabled: !isHired,
                                decoration: InputDecoration(
                                  hintText: t('enter_total_bid_amount', fallback: "Enter total bid amount"),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                  filled: true,
                                  fillColor: Colors.white,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      // Billing Summary Section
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
                            return Container(
                              margin: const EdgeInsets.only(top: 5),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Color(0xFFF4FAF2),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.grey[300]!,
                                  width: 1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    t('billing_summary', fallback: "Billing Summary"),
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 16),

                                  // Project Price / Hourly Rate
                                  if (widget.isHourly == true) ...[
                                    _buildBillingRow(
                                      title: t('hourly_rate', fallback: "Hourly Rate"),
                                      amount: "\$${projectPrice.toStringAsFixed(2)} /hr",
                                    ),
                                  ] else ...[
                                    _buildBillingRow(
                                      title: t('project_price', fallback: "Project Price"),
                                      amount: "\$${projectPrice.toStringAsFixed(2)}",
                                    ),
                                  ],
                                  const SizedBox(height: 4),
                                  if (widget.isHourly == true)
                                    Text(
                                      t('total_amount_client_will_see', fallback: "Total amount the client will see on your proposal"),
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600],
                                          fontWeight: FontWeight.w600
                                      ),
                                    )
                                  else
                                    Text(
                                      t('total_amount_client_will_see_milestone', fallback: "This includes all milestones, and is the amount your client will see"),
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600],
                                          fontWeight: FontWeight.w600
                                      ),
                                    ),

                                  const SizedBox(height: 12),

                                  // Service Fee
                                  _buildBillingRow(
                                    title: t('service_fee', fallback: "10% Service Fee"),
                                    amount: "\$${serviceFee.toStringAsFixed(2)}${widget.isHourly == true ? ' /hr' : ''}",
                                    amountColor: Colors.red,
                                  ),

                                  const SizedBox(height: 12),

                                  // Earnings
                                  _buildBillingRow(
                                    title: widget.isHourly == true ? t('you_will_receive', fallback: "You'll Receive") : t('earnings', fallback: "Earnings"),
                                    amount: "\$${earnings.toStringAsFixed(2)}${widget.isHourly == true ? ' /hr' : ''}",
                                    isBold: true,
                                    amountColor: Colors.green,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    widget.isHourly == true
                                        ? t('estimated_amount_after_service_fee', fallback: "The estimated amount you'll receive after service fees")
                                        : t('estimated_payment_after_service_fee', fallback: "Your estimated payment, after service fees"),
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[600],
                                        fontWeight: FontWeight.w600
                                    ),
                                  ),
                                ],
                              ),
                            );
                          } else {
                            return const SizedBox.shrink();
                          }
                        },
                      ),

                      const SizedBox(height: 15),

                      // Hide Select Timeline field for hourly projects
                      if (widget.isHourly != true) ...[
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
                        const SizedBox(height: 15),
                      ],

                      // Cover Letter
                      Container(
                        height: 100,
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.black12,
                            width: 1,
                          ),
                        ),
                        child: TextField(
                          controller: coverCtrl,
                          maxLines: null,
                          expands: true,
                          enabled: !isHired,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: InputDecoration(
                            hintText: t('describe_proposal', fallback: "Describe your proposal..."),
                            hintStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsetsGeometry.fromSTEB(18, 10, 18, 15),
                          ),
                        ),
                      ),

                      // Project Questions
                      if (projectQuestions.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Color(0xFFF4FAF2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.grey[300]!,
                              width: 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t('questions_answers', fallback: "Questions & Answers"),
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 12),
                              ...projectQuestions.asMap().entries.map((entry) {
                                final index = entry.key;
                                final question = entry.value;
                                final questionText = question["question_title"]?.toString() ?? "${t('question', fallback: "Question")} ${index + 1}";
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
                                          fontSize: 13,
                                          color: Colors.grey[800],
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Container(
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(
                                            color: Colors.grey[300]!,
                                            width: 1,
                                          ),
                                        ),
                                        child: TextField(
                                          controller: questionControllers[questionId] ?? TextEditingController(),
                                          maxLines: 3,
                                          enabled: !isHired,
                                          textCapitalization: TextCapitalization.sentences,
                                          decoration: InputDecoration(
                                            hintText: t('type_answer_here', fallback: "Type your answer here..."),
                                            hintStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                                            border: InputBorder.none,
                                            contentPadding: const EdgeInsets.all(10),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 20),

                      // Project Attachment
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [


                          // Upload Box
                          GestureDetector(
                            onTap: isHired ? null : pickFiles,
                            child: DottedBorder(
                              color: Colors.grey.shade300,
                              dashPattern: const [6, 4],
                              radius: const Radius.circular(12),
                              borderType: BorderType.RRect,
                              child: Container(
                                height: 55,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Padding(
                                  padding: const EdgeInsetsGeometry.fromSTEB(10, 5, 10, 5),
                                  child: Row(
                                    children: [
                                      Image.asset(
                                        "assets/images/dwnld.png",
                                        height: 35,
                                        width: 35,
                                        color: isHired ? Colors.grey : null, // optional tint
                                      ),

                                      const SizedBox(width: 10),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            t('project_attachment', fallback: "Project Attachment"),
                                            style: TextStyle(
                                              color: isHired ? Colors.grey : Colors.black,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          Text(
                                            t('upload_file', fallback: "Upload File"),
                                            style: TextStyle(
                                                color: isHired ? Colors.grey : Colors.black,
                                                fontWeight: FontWeight.w500,
                                                fontSize: 13
                                            ),
                                          ),

                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // Uploaded Files List
                          if (uploadedFiles.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            ...uploadedFiles.asMap().entries.map((entry) {
                              final index = entry.key;
                              final file = entry.value;
                              final isExistingFile = file["is_new"] == "0";

                              return Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.grey[200]!),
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
                                            file["original_name"]?.toString() ?? "${t('file', fallback: "File")} ${index + 1}",
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.grey[800],
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            isExistingFile
                                                ? t('existing_file', fallback: "Existing file")
                                                : t('newly_uploaded', fallback: "Newly uploaded"),
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: Colors.grey[600],
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (!isHired)
                                      IconButton(
                                        icon: Icon(
                                          Icons.close,
                                          size: 16,
                                          color: Colors.black45,
                                        ),
                                        onPressed: () => _deleteUploadedFile(index),
                                      ),
                                  ],
                                ),
                              );
                            }),
                          ],

                          if (isUploading) ...[
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.blue[50],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      t('uploading_files_count', fallback: "Uploading file.."),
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
                      const SizedBox(height: 30),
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

      // Submit/Update Button
      bottomNavigationBar: isHired ? null : Container(
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 16, left: 16, right: 16), // Space outside button at top and bottom
          child: ElevatedButton(
            onPressed: submitProposal,
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF64BE43),
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              elevation: 0,
              shadowColor: Colors.transparent,
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            child: Text(
              isEditingExistingBid ? t('update_proposal', fallback: "Update Proposal") : t('submit_proposal', fallback: "Submit Proposal"),
            ),
          ),
        ),
      ),

    );
  }

  // ---------------- SUBMIT ----------------
// ---------------- SUBMIT ----------------
  Future<void> submitProposal() async {
    // Don't allow submission if hired
    if (isHired) {
      _showError(t('already_hired_error', fallback: "You have already been hired for this project"));
      return;
    }

    print("=== SUBMIT PROPOSAL STARTED ===");
    print("Project ID: ${widget.projectId}");
    print("Is Hourly: ${widget.isHourly}");
    print("Is Editing Existing Bid: $isEditingExistingBid");
    print("Is By Milestone: $isByMilestone");

    // For hourly projects, we only need to validate bid amount
    if (widget.isHourly == true) {
      if (bidAmountCtrl.text.isEmpty) {
        _showError(t('please_enter_hourly_rate', fallback: "Please enter your hourly rate"));
        return;
      }
      print("Hourly Rate: ${bidAmountCtrl.text}");
    } else {
      // Non-hourly projects
      if (isByMilestone) {
        if (milestones.isEmpty) {
          _showError(t('please_add_milestone', fallback: "Please add at least one milestone"));
          return;
        }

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
          _showError(t('please_fill_milestone_details', fallback: "Please fill all milestone details"));
          return;
        }

        print("Number of Milestones: ${milestones.length}");
        for (var i = 0; i < milestones.length; i++) {
          print("Milestone ${i+1}:");
          print("  - Title: ${milestones[i]["desc"].text}");
          print("  - Amount: ${milestones[i]["amount"].text}");
          print("  - Date: ${milestones[i]["date"]}");
        }
      } else {
        // By Project
        if (bidAmountCtrl.text.isEmpty) {
          _showError(t('please_enter_bid_amount', fallback: "Please enter bid amount"));
          return;
        }
        print("Bid Amount: ${bidAmountCtrl.text}");
      }
    }

    if (timelineKey == "0" && (!isEditingExistingBid || bidDetails?["bid_duration"] == null) && widget.isHourly != true) {
      _showError(t('please_select_timeline', fallback: "Please select a timeline"));
      return;
    }
    print("Timeline Key: $timelineKey");
    print("Timeline Value: $timelineValue");

    if ((projectOptions?["project_is_cover_required"] == "1") && coverCtrl.text.isEmpty) {
      _showError(t('cover_letter_required', fallback: "Cover letter is required"));
      return;
    }
    print("Cover Letter Length: ${coverCtrl.text.length}");

    if (isUploading) {
      _showError(t('wait_for_upload', fallback: "Please wait for files to finish uploading"));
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
    print("Questions Data: ${json.encode(questionDataJson)}");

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
    print("Milestone Data JSON: ${json.encode(milestoneDataJson)}");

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
    print("Project Files Data: ${json.encode(projectfileData)}");
    print("Number of Files: ${projectfileData.length}");

    // Prepare payload
    final payload = {
      "pid": widget.projectId,
      "bid_details": coverCtrl.text.isNotEmpty ? coverCtrl.text : (bidDetails?["bid_details"]?.toString() ?? ""),
      "projectfile": json.encode(projectfileData),
      "bid_duration": widget.isHourly == true ? "" : _getTimelineKey(),
      "question_data_json": json.encode(questionDataJson),
      "pushtarget": "1",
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
      print("Bid ID: ${bidDetails!["bid_id"]}");
    }

    if (timelineKey == "0" && bidDetails != null && bidDetails!["bid_duration"] != null && widget.isHourly != true) {
      payload["bid_duration"] = bidDetails!["bid_duration"].toString();
    }

    print("=== FINAL PAYLOAD ===");
    payload.forEach((key, value) {
      if (key == "projectfile" || key == "milestone_data_json" || key == "question_data_json") {
        print("$key: $value");
        // Try to parse to validate JSON
        try {
          final parsed = json.decode(value as String);
          print("  ✓ Valid JSON: $parsed");
        } catch (e) {
          print("  ✗ Invalid JSON: $e");
        }
      } else {
        print("$key: $value");
      }
    });

    try {
      setState(() {
        isLoading = true;
      });

      print("=== MAKING API CALL ===");
      print("API: /projectdetails/applybid");
      print("Method: CUSTOM_POST");

      final response = await AuthUser().callApi(
        method: "CUSTOM_POST",
        api: "/projectdetails/applybid",
        requireAuth: true,
        data: payload,
      );

      setState(() {
        isLoading = false;
      });

      print("=== API RESPONSE ===");
      print("Full response: $response");
      print("Response status: ${response?["status"]}");
      print("Response message: ${response?["message"]}");
      print("Response response: ${response?["response"]}");

      if (response is Map<String, dynamic> && response["status"] == 1) {
        // Show success modal instead of just snackbar
        _showSuccessModal(
          isEditingExistingBid ? t('proposal_updated', fallback: "Proposal Updated!") : t('proposal_submitted', fallback: "Proposal Submitted!"),
          isEditingExistingBid
              ? t('proposal_updated_message', fallback: "Your proposal has been successfully updated.")
              : t('proposal_submitted_message', fallback: "Your proposal has been successfully submitted to the client."),
        );
      } else {
        // Get error message from different possible locations
        String errorMessage = response["message"]?.toString() ??
            response["error"]?.toString() ??
            response["response"]?["message"]?.toString() ??
            response["response"]?["errors"]?.toString() ??
            t('failed_to_submit_proposal', fallback: "Failed to submit proposal");

        // Parse errors array if present
        if (response["response"]?["errors"] != null && response["response"]["errors"] is List) {
          final errors = response["response"]["errors"] as List;
          if (errors.isNotEmpty) {
            errorMessage = errors.map((e) => e["message"]?.toString() ?? "Invalid").join(", ");
          }
        }

        print("Error details: $errorMessage");
        print("Full error response: ${response["response"]}");

        // Show more detailed error message
        _showError("${t('submission_failed', fallback: "Submission Failed")}: $errorMessage");
      }

    } catch (e) {
      setState(() {
        isLoading = false;
      });
      print("Exception in submitProposal: $e");
      print("Stack trace: ${StackTrace.current}");
      _showError("${t('error_submitting_proposal', fallback: "Error submitting proposal")}: $e");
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
  Widget _buildRadioTile({
    required String title,
    required String value,
    required String groupValue,
    required Function(String?) onChanged,
  }) {
    return GestureDetector(
      onTap: () => onChanged(value),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: groupValue == value ? Color(0xFFF4FAF2) : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: groupValue == value ? Color(0xFF7EE05A) : Colors.grey[300]!,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: groupValue == value ? Color(0xFF64BE43) : Colors.grey,
                  width: 2,
                ),
              ),
              child: groupValue == value
                  ? Center(
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF64BE43),
                  ),
                ),
              )
                  : null,
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: groupValue == value ? FontWeight.w600 : FontWeight.normal,
                color: groupValue == value ? Color(0xFF64BE43) : Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _milestoneSummaryItem(int index) {
    final milestone = milestones[index];
    final hasData = milestone["desc"].text.isNotEmpty ||
        milestone["amount"].text.isNotEmpty ||
        milestone["date"] != null;

    if (!hasData && !isEditingExistingBid) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10), // reduced
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [

          /// Title Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                milestone["desc"].text.isNotEmpty
                    ? milestone["desc"].text
                    : "${t('milestone', fallback: "Milestone")} ${index + 1}",
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
              const Spacer(),

              if (!isHired)
                SizedBox(
                  height: 24,
                  width: 24,
                  child: IconButton(
                    icon: const Icon(Icons.edit, size: 18, color: Color(0xFF64BE43)),
                    padding: EdgeInsets.zero,
                    onPressed: () => _showMilestoneBottomSheet(editIndex: index),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 6), // controlled spacing

          /// Date + Amount Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.calendar_today, size: 13),
                  const SizedBox(width: 4),
                  Text(
                    milestone["date"] != null
                        ? "${milestone["date"]!.day.toString().padLeft(2, '0')} ${_getMonthAbbr(milestone["date"]!.month)} ${milestone["date"]!.year}"
                        : t('no_date', fallback: "No date"),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),

              const SizedBox(width: 10),

              if (milestone["amount"].text.isNotEmpty)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.attach_money, size: 13),
                    Text(
                      milestone["amount"].text,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),

              const Spacer(),

              if (!isHired)
                SizedBox(
                  height: 24,
                  width: 24,
                  child: IconButton(
                    icon: const Icon(Icons.delete, size: 18, color: Colors.red),
                    padding: EdgeInsets.zero,
                    onPressed: () => _removeMilestone(index),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBillingRow({
    required String title,
    required String amount,
    Color amountColor = Colors.black,
    bool isBold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          amount,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: amountColor,
          ),
        ),
      ],
    );
  }
}