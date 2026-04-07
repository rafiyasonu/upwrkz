import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:upwrkz/Utils/auth_user.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AddHourPage extends StatefulWidget {
  final String contractId;

  const AddHourPage({Key? key, required this.contractId}) : super(key: key);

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
        final files = result.files.where((file) => file.path != null).map((file) => File(file.path!)).toList();
        
        if (uploadedFiles.length + files.length > 10) {
          _showError('Maximum 10 files allowed. You already have ${uploadedFiles.length} files.');
          return;
        }
        
        await _autoUploadSelectedFiles(files);
      }
    } catch (e) {
      _showError('Error picking files: $e');
    }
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
          final uploadedFileData = {
            "file_name": uploadResponse["file_name"]?.toString() ?? "",
            "original_name": uploadResponse["original_name"]?.toString() ?? file.path.split('/').last,
            "is_new": "1",
          };
          
          setState(() {
            uploadedFiles.add(uploadedFileData);
          });
          
          _showSuccess("Uploaded: ${uploadResponse["original_name"] ?? file.path.split('/').last}");
          return true;
        } else {
          _showError("Invalid upload response format");
          return false;
        }
      } else {
        final errorMessage = response?["message"] ?? response?["response"]?["message"] ?? "Unknown error";
        _showError("Upload failed: $errorMessage");
        return false;
      }
    } catch (e) {
      _showError("Upload error: $e");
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
    
    if (successCount > 0) {
      _showSuccess("$successCount file(s) uploaded successfully!");
    }
    
    if (failedCount > 0) {
      _showError("$failedCount file(s) failed to upload");
    }
  }

  void _deleteUploadedFile(int index) {
    if (index >= 0 && index < uploadedFiles.length) {
      final file = uploadedFiles[index];
      final fileName = file["original_name"]?.toString() ?? "file";
      
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Remove File?"),
          content: Text("Are you sure you want to remove $fileName?"),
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
                _showSuccess("File removed");
              },
              child: const Text("Remove", style: TextStyle(color: Colors.red)),
            ),
          ],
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
            'message': response["response"]?["message"] ?? response["message"] ?? 'Manual hours added successfully!',
            'data': response["response"]?["data"] ?? response["data"] ?? {},
          };
        } else {
          return {
            'status': 'error',
            'message': response["response"]?["message"] ?? response["message"] ?? 'Failed to add manual hours',
            'data': response["response"]?["data"] ?? response["data"] ?? {},
          };
        }
      } else {
        return {
          'status': 'error',
          'message': 'Invalid response format',
          'data': {},
        };
      }
      
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Network error: $e',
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
      _showError('Please enter duration (hours or minutes)');
      return;
    }
    
    if (_startDate == null || _endDate == null) {
      _showError('Please select both start and end dates');
      return;
    }
    
    if (_endDate!.isBefore(_startDate!)) {
      _showError('End date cannot be before start date');
      return;
    }
    
    if (minutes < 0 || minutes > 59) {
      _showError('Minutes must be between 0 and 59');
      return;
    }
    
    if (hours < 0) {
      _showError('Hours cannot be negative');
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
        _showSuccess(response['message'] ?? 'Manual hours added successfully!');
        
        // Wait a bit before navigating to show success message
        await Future.delayed(const Duration(milliseconds: 1500));
        
        if (mounted) {
          Navigator.pop(context, true);
        }
      } else {
        _showError(response['message'] ?? 'Failed to add manual hours');
      }
    } catch (e) {
      _showError('Error: $e');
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
        title: const Text(
          "Add Manual Hour",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(15),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Start Date Section
                      _buildDateField(
                        label: "Start Date:",
                        date: _startDate,
                        onTap: _pickStartDate,
                      ),
                      const SizedBox(height: 16),
                      
                      // Title Field
                      _buildTextField(
                        label: "Title *",
                        controller: _titleController,
                        hintText: "Enter work title...",
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter a title';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // End Date Section
                      _buildDateField(
                        label: "End Date:",
                        date: _endDate,
                        onTap: _pickEndDate,
                      ),
                      const SizedBox(height: 16),
                      
                      // Description Field
                      _buildTextField(
                        label: "Description",
                        controller: _descriptionController,
                        hintText: "Describe your work...",
                        maxLines: 3,
                        validator: null,
                      ),
                      const SizedBox(height: 16),
                      
                      // Duration Section
                      const Text(
                        "Duration *",
                        style: TextStyle(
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
                            label: "hr",
                            validator: (value) {
                              if ((value == null || value.isEmpty) && 
                                  (_minutesController.text.isEmpty || int.tryParse(_minutesController.text) == 0)) {
                                return 'Enter hours';
                              }
                              if (value != null && value.isNotEmpty) {
                                final hours = int.tryParse(value);
                                if (hours == null || hours < 0) {
                                  return 'Enter valid hours';
                                }
                              }
                              return null;
                            },
                          ),
                          const SizedBox(width: 10),
                          _buildDurationField(
                            controller: _minutesController,
                            label: "min",
                            validator: (value) {
                              if ((value == null || value.isEmpty) && 
                                  (_hoursController.text.isEmpty || int.tryParse(_hoursController.text) == 0)) {
                                return 'Enter minutes';
                              }
                              if (value != null && value.isNotEmpty) {
                                final minutes = int.tryParse(value);
                                if (minutes == null || minutes < 0 || minutes > 59) {
                                  return '0-59 minutes';
                                }
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      
                      // Total Duration Display
                      if (_hoursController.text.isNotEmpty || _minutesController.text.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            'Total: ${_getTotalDurationDisplay()}',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.green,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      
                      // Uploading Indicator
                      if (isUploading)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                              SizedBox(width: 10),
                              Text("Uploading files..."),
                            ],
                          ),
                        ),
                      
                      const SizedBox(height: 16),
                      
                      // Attachments Section
                      const Text(
                        "Attachments",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      
                      _buildFilePicker(),
                      
                      // Uploaded Files List
                      if (uploadedFiles.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        const Text(
                          "Uploaded Files:",
                          style: TextStyle(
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
                        }).toList(),
                      ],
                      
                      const SizedBox(height: 30),
                      
                      // Submit Button
                      _buildSubmitButton(),
                      
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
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
                  date != null ? _formatDate(date) : "Select Date",
                  style: TextStyle(fontSize: 16, color: Colors.grey.shade800),
                ),
                Icon(Icons.calendar_today, size: 20, color: Colors.grey.shade600),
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
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: TextFormField(
            controller: controller,
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: hintText,
              hintStyle: TextStyle(color: Colors.grey.shade600),
            ),
            style: TextStyle(fontSize: 16, color: Colors.grey.shade800),
            maxLines: maxLines ?? 1,
            validator: validator,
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
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: TextFormField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            border: InputBorder.none,
            hintText: "0",
            hintStyle: TextStyle(color: Colors.grey.shade600),
            suffixIcon: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                ),
              ),
            ),
          ),
          style: TextStyle(fontSize: 16, color: Colors.grey.shade800),
          validator: validator,
          onChanged: (_) => setState(() {}),
        ),
      ),
    );
  }
  
  Widget _buildFilePicker() {
    return GestureDetector(
      onTap: pickFiles,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 5),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade300, width: 2),
        ),
        child: Column(
          children: [
            Icon(
              Icons.cloud_upload,
              size: 30,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 6),
            const Text(
              "Click to select files",
              style: TextStyle(fontSize: 14, color: Colors.black54),
            ),
            const SizedBox(height: 2),
            Text(
              "Max 10 files (Images, PDF, Docs)",
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }
  
  Widget _buildUploadedFileItem(Map<String, dynamic> file, int index) {
    final fileName = file["original_name"]?.toString() ?? "Unknown file";
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          Icon(
            _getFileIcon(fileName),
            size: 20,
            color: Colors.blue,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              fileName,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 16, color: Colors.red),
            onPressed: () => _deleteUploadedFile(index),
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
            : const Text(
                "Add Hours",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
      ),
    );
  }
  
  String _getTotalDurationDisplay() {
    final hours = int.tryParse(_hoursController.text) ?? 0;
    final minutes = int.tryParse(_minutesController.text) ?? 0;
    
    if (hours > 0 && minutes > 0) {
      return '$hours hour${hours > 1 ? 's' : ''} $minutes minute${minutes > 1 ? 's' : ''}';
    } else if (hours > 0) {
      return '$hours hour${hours > 1 ? 's' : ''}';
    } else if (minutes > 0) {
      return '$minutes minute${minutes > 1 ? 's' : ''}';
    }
    return '0 hours 0 minutes';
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