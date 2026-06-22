import 'dart:convert';
import 'dart:io';
import 'package:dotted_border/dotted_border.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:upwrkz/Utils/auth_user.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/localization/t.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AddHourPage extends StatefulWidget {
  final String contractId;

  const AddHourPage({super.key, required this.contractId});

  @override
  _AddHourPageState createState() => _AddHourPageState();
}

class _AddHourPageState extends State<AddHourPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _hoursController = TextEditingController();
  final TextEditingController _minutesController = TextEditingController();

  DateTime? _startDate;
  DateTime? _endDate;
  bool _isLoading = false;
  String _userId = '';
  List<Map<String, dynamic>> uploadedFiles = [];
  bool isUploading = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _startDate = DateTime(now.year, now.month, now.day);
    _endDate = DateTime(now.year, now.month, now.day);
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userId = prefs.getString('user_id') ?? '';
    });
  }

  Future<void> _pickStartDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _startDate) {
      setState(() {
        _startDate = picked;
      });
    }
  }

  Future<void> _pickEndDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _endDate) {
      setState(() {
        _endDate = picked;
      });
    }
  }

  Future<void> pickFiles() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.any,
      );

      if (result != null && result.files.isNotEmpty) {
        final files = result.files
            .where((file) => file.path != null)
            .map((file) => File(file.path!))
            .toList();

        if (uploadedFiles.length + files.length > 10) {
          _showError(
            t(
              'max_files_limit',
              fallback:
                  'Maximum 10 files allowed. You already have ${uploadedFiles.length} files.',
            ),
          );
          return;
        }

        await _autoUploadSelectedFiles(files);
      }
    } catch (e) {
      _showError(t('error_picking_files', fallback: 'Error picking files: $e'));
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

      if (response is Map<String, dynamic> && response["status"] == 1) {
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

          // _showSuccess(
          //   t(
          //     'uploaded_file',
          //     fallback:
          //         "Uploaded: ${uploadResponse["original_name"] ?? file.path.split('/').last}",
          //   ),
          // );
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
        final errorMessage =
            response?["message"] ??
            response?["response"]?["message"] ??
            "Unknown error";
        _showError(
          t('upload_failed', fallback: "Upload failed: $errorMessage"),
        );
        return false;
      }
    } catch (e) {
      _showError(t('upload_error', fallback: "Upload error: $e"));
      return false;
    }
  }

  Future<void> _autoUploadSelectedFiles(List<File> files) async {
    if (files.isEmpty) return;

    setState(() {
      isUploading = true;
    });

    int successCount = 0;
    int failedCount = 0;

    for (var file in files) {
      final success = await _uploadAttachment(file);
      if (success) {
        successCount++;
      } else {
        failedCount++;
      }
    }

    setState(() {
      isUploading = false;
    });

    // if (successCount > 0) {
    //   _showSuccess(
    //     t(
    //       'files_uploaded_success',
    //       fallback: "$successCount file(s) uploaded successfully!",
    //     ),
    //   );
    // }

    if (failedCount > 0) {
      _showError(
        t(
          'files_upload_failed',
          fallback: "$failedCount file(s) failed to upload",
        ),
      );
    }
  }

  void _deleteUploadedFile(int index) {
    if (index >= 0 && index < uploadedFiles.length) {
      final file = uploadedFiles[index];
      final fileName = file["original_name"]?.toString() ?? "file";

      showDialog(
        context: context,
        builder: (context) => Dialog(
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
                // Trash Icon Container
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFFEE2E2)),
                  ),
                  child: const Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.redAccent,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 18),

                // Title
                Text(
                  t('remove_file', fallback: "Remove File?"),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 10),

                // Content Description
                Text(
                  t(
                    'confirm_remove_file',
                    fallback: "Are you sure you want to remove $fileName?",
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black54,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 24),

                // Action Buttons Row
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
                          setState(() {
                            uploadedFiles.removeAt(index);
                          });
                          Navigator.pop(context);
                          _showSuccess(
                            t('file_removed', fallback: "File removed"),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          t('removef', fallback: "Remove"),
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
  }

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
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  String _formatDate(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  String _getDuration() {
    final hours = int.tryParse(_hoursController.text) ?? 0;
    final minutes = int.tryParse(_minutesController.text) ?? 0;
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:00';
  }

  Future<Map<String, dynamic>> _submitManualHoursWithFiles() async {
    try {
      final hours = int.tryParse(_hoursController.text) ?? 0;
      final minutes = int.tryParse(_minutesController.text) ?? 0;

      Map<String, String> formFields = {
        'cid': widget.contractId,
        'title': _titleController.text.trim(),
        'details': _descriptionController.text.trim(),
        'start_date': _formatDate(_startDate!),
        'end_date': _formatDate(_endDate!),
        'duration_hour': hours.toString(),
        'duration_minutes': minutes.toString(),
        'pushtarget': '1',
      };

      if (uploadedFiles.isNotEmpty) {
        List<Map<String, String>> filesData = [];
        for (var file in uploadedFiles) {
          filesData.add({
            'file_name': file['file_name']?.toString() ?? '',
            'original_name': file['original_name']?.toString() ?? '',
            'is_new': file['is_new']?.toString() ?? '1',
          });
        }
        formFields['projectfile'] = json.encode(filesData);
      }

      final response = await AuthUser().callApi(
        method: "CUSTOM_POST",
        api: "/workroom/submittimelog",
        requireAuth: true,
        data: formFields,
      );

      if (response is Map<String, dynamic>) {
        if (response["status"] == 1) {
          return {
            'status': 'success',
            'message':
                response["response"]?["message"] ??
                response["message"] ??
                t(
                  'manual_hours_added',
                  fallback: 'Manual hours added successfully!',
                ),
            'data': response["response"]?["data"] ?? response["data"] ?? {},
          };
        } else {
          return {
            'status': 'error',
            'message':
                response["response"]?["message"] ??
                response["message"] ??
                t(
                  'failed_to_add_hours',
                  fallback: 'Failed to add manual hours',
                ),
            'data': response["response"]?["data"] ?? response["data"] ?? {},
          };
        }
      } else {
        return {
          'status': 'error',
          'message': t(
            'invalid_response_format',
            fallback: 'Invalid response format',
          ),
          'data': {},
        };
      }
    } catch (e) {
      return {
        'status': 'error',
        'message': t('network_error', fallback: 'Network error: $e'),
        'data': {},
      };
    }
  }

  void _validateAndSubmit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final hours = int.tryParse(_hoursController.text) ?? 0;
    final minutes = int.tryParse(_minutesController.text) ?? 0;

    if (hours == 0 && minutes == 0) {
      _showError(
        t(
          'enter_duration',
          fallback: 'Please enter duration (hours or minutes)',
        ),
      );
      return;
    }

    if (_startDate == null || _endDate == null) {
      _showError(
        t('select_dates', fallback: 'Please select both start and end dates'),
      );
      return;
    }

    if (_endDate!.isBefore(_startDate!)) {
      _showError(
        t(
          'end_date_before_start',
          fallback: 'End date cannot be before start date',
        ),
      );
      return;
    }

    if (minutes < 0 || minutes > 59) {
      _showError(
        t('minutes_range', fallback: 'Minutes must be between 0 and 59'),
      );
      return;
    }

    if (hours < 0) {
      _showError(t('hours_negative', fallback: 'Hours cannot be negative'));
      return;
    }

    _submitForm();
  }

  Future<void> _submitForm() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await _submitManualHoursWithFiles();

      if (response['status'] == 'success') {
        // Success message is shown on the contract screen to avoid duplicate messages and clipping during popping transition.
        // _showSuccess(
        //   response['message'] ??
        //       t(
        //         'manual_hours_added',
        //         fallback: 'Manual hours added successfully!',
        //       ),
        // );

        // Wait a bit before navigating to show success message
        await Future.delayed(const Duration(milliseconds: 1500));

        if (mounted) {
          Navigator.pop(context, true);
        }
      } else {
        _showError(
          response['message'] ??
              t('failed_to_add_hours', fallback: 'Failed to add manual hours'),
        );
      }
    } catch (e) {
      _showError(t('error', fallback: 'Error: $e'));
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _hoursController.dispose();
    _minutesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F4F1),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F4F1),
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          t('add_manual_hour', fallback: "Add Manual Hour"),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Colors.green),
              )
            : Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(15),
                      child: Form(
                        key: _formKey,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Start Date Section
                            _buildDateField(
                              label: t('start_date', fallback: "Start Date:"),
                              date: _startDate,
                              onTap: _pickStartDate,
                            ),
                            const SizedBox(height: 16),

                            // End Date Section
                            _buildDateField(
                              label: t('end_date', fallback: "End Date:"),
                              date: _endDate,
                              onTap: _pickEndDate,
                            ),

                            const SizedBox(height: 16),

                            // Duration Section
                            Text(
                              t('duration', fallback: "Duration *"),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                _buildDurationField(
                                  controller: _hoursController,
                                  label: t('hr', fallback: "hr"),
                                  validator: (value) {
                                    if ((value == null || value.isEmpty) &&
                                        (_minutesController.text.isEmpty ||
                                            int.tryParse(
                                                  _minutesController.text,
                                                ) ==
                                                0)) {
                                      return t(
                                        'enter_hours',
                                        fallback: 'Enter hours',
                                      );
                                    }
                                    if (value != null && value.isNotEmpty) {
                                      final hours = int.tryParse(value);
                                      if (hours == null || hours < 0) {
                                        return t(
                                          'enter_valid_hours',
                                          fallback: 'Enter valid hours',
                                        );
                                      }
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(width: 10),
                                _buildDurationField(
                                  controller: _minutesController,
                                  label: t('min', fallback: "min"),
                                  validator: (value) {
                                    if ((value == null || value.isEmpty) &&
                                        (_hoursController.text.isEmpty ||
                                            int.tryParse(
                                                  _hoursController.text,
                                                ) ==
                                                0)) {
                                      return t(
                                        'enter_minutes',
                                        fallback: 'Enter minutes',
                                      );
                                    }
                                    if (value != null && value.isNotEmpty) {
                                      final minutes = int.tryParse(value);
                                      if (minutes == null ||
                                          minutes < 0 ||
                                          minutes > 59) {
                                        return t(
                                          'minutes_0_59',
                                          fallback: '0-59 minutes',
                                        );
                                      }
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            if (_hoursController.text.isNotEmpty ||
                                _minutesController.text.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Text(
                                  "${t('total_duration', fallback: 'Total Duration')}: ${_getTotalDurationDisplay()}",
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.green,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            const SizedBox(height: 16),
                            // Title Field
                            _buildTextField(
                              label: t('add_hour_title', fallback: "Title *"),
                              controller: _titleController,
                              hintText: t(
                                'enter_work_title',
                                fallback: "Enter work title...",
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return t(
                                    'please_enter_title',
                                    fallback: 'Please enter a title',
                                  );
                                }
                                return null;
                              },
                            ),

                            const SizedBox(height: 16),

                            // Description Field
                            _buildTextField(
                              label: t('description', fallback: "Description"),
                              controller: _descriptionController,
                              hintText: t(
                                'describe_work',
                                fallback: "Describe your work...",
                              ),
                              maxLines: 3,
                              validator: null,
                            ),
                            const SizedBox(height: 16),

                            // Attachments Section
                            Text(
                              t('attachments', fallback: "Attachments"),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 8),

                            _buildFilePicker(),

                            // Uploading Indicator
                            if (isUploading)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                child: Row(
                                  children: [
                                    const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      t(
                                        'uploading_files',
                                        fallback: "Uploading files...",
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                            // Uploaded Files List
                            if (uploadedFiles.isNotEmpty) ...[
                              const SizedBox(height: 16),
                              Text(
                                t(
                                  'uploaded_files',
                                  fallback: "Uploaded Files:",
                                ),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ...uploadedFiles.asMap().entries.map((entry) {
                                final index = entry.key;
                                final file = entry.value;
                                return _buildUploadedFileItem(file, index);
                              }),
                            ],
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(15, 8, 15, 15),
                    child: _buildSubmitButton(),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildDateField({
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  date != null
                      ? _formatDate(date)
                      : t('select_date', fallback: "Select Date"),
                  style: TextStyle(fontSize: 16, color: Colors.grey.shade800),
                ),
                Icon(
                  Icons.calendar_today,
                  size: 20,
                  color: Colors.grey.shade600,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String hintText,
    int? maxLines,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines ?? 1,
          validator: validator,
          style: TextStyle(fontSize: 16, color: Colors.grey.shade800),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: TextStyle(color: Colors.grey.shade600),
            contentPadding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Colors.green, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Colors.red),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Colors.red, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDurationField({
    required TextEditingController controller,
    required String label,
    required String? Function(String?)? validator,
  }) {
    return Expanded(
      child: TextFormField(
        controller: controller,
        keyboardType: TextInputType.number,
        validator: validator,
        onChanged: (_) => setState(() {}),
        style: TextStyle(fontSize: 16, color: Colors.grey.shade800),
        decoration: InputDecoration(
          hintText: "0",
          hintStyle: TextStyle(color: Colors.grey.shade600),
          contentPadding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          suffixIcon: Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          suffixIconConstraints: const BoxConstraints(
            minWidth: 0,
            minHeight: 0,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.green, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.red),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.red, width: 1.5),
          ),
        ),
      ),
    );
  }

  Widget _buildFilePicker() {
    return DottedBorder(
      borderType: BorderType.RRect,
      radius: const Radius.circular(12),
      dashPattern: const [6, 4],
      color: Colors.grey.shade400,
      strokeWidth: 1.2,
      child: GestureDetector(
        onTap: pickFiles,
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
              const Icon(
                Icons.cloud_upload_outlined,
                color: Colors.green,
                size: 32,
              ),
              const SizedBox(height: 8),
              Text(
                t('click_to_select_files', fallback: "Click to select files"),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                t(
                  'max_files_info',
                  fallback: "Max 10 files (Images, PDF, Docs)",
                ),
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUploadedFileItem(Map<String, dynamic> file, int index) {
    final fileName =
        file["original_name"]?.toString() ??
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
            color: Colors.green,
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
            icon: const Icon(Icons.close, color: Colors.redAccent, size: 20),
            onPressed: () => _deleteUploadedFile(index),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _validateAndSubmit,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          disabledBackgroundColor: Colors.grey.shade400,
        ),
        child: _isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(
                t('add_hours', fallback: "Add Hours"),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }

  String _getTotalDurationDisplay() {
    final hours = int.tryParse(_hoursController.text) ?? 0;
    final minutes = int.tryParse(_minutesController.text) ?? 0;

    if (hours > 0 && minutes > 0) {
      return t(
        'hours_and_minutes',
        fallback:
            '$hours hour${hours > 1 ? 's' : ''} $minutes minute${minutes > 1 ? 's' : ''}',
      );
    } else if (hours > 0) {
      return t('hours_only', fallback: '$hours hour${hours > 1 ? 's' : ''}');
    } else if (minutes > 0) {
      return t(
        'minutes_only',
        fallback: '$minutes minute${minutes > 1 ? 's' : ''}',
      );
    }
    return t('zero_duration', fallback: '0 hours 0 minutes');
  }

  IconData _getFileIcon(String fileName) {
    final extension = fileName.toLowerCase().split('.').last;
    switch (extension) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'doc':
      case 'docx':
        return Icons.description;
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
      case 'bmp':
        return Icons.image;
      case 'txt':
        return Icons.text_fields;
      default:
        return Icons.insert_drive_file;
    }
  }
}
