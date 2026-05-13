import 'dart:convert';
import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../../Utils/auth_user.dart';
import '../../../features/job_post/data/models/project_option_models.dart';
import '../../../core/widgets/buttons/full_width_button.dart';
import '../../../core/widgets/textfields/onboarding_dropdown_field.dart';
import '../../../core/widgets/textfields/onboarding_textfield.dart';
import '../../../core/widgets/textfields/pill_description_field.dart';

class ProjectEditDetailsSheet extends StatefulWidget {
  final String title;
  final String description;
  final String categoryName;
  final String subCategoryName;
  final String? attachmentOriginalName;

  const ProjectEditDetailsSheet({
    super.key,
    required this.title,
    required this.description,
    required this.categoryName,
    required this.subCategoryName,
    this.attachmentOriginalName,
  });

  @override
  State<ProjectEditDetailsSheet> createState() =>
      _ProjectEditDetailsSheetState();
}

class _ProjectEditDetailsSheetState extends State<ProjectEditDetailsSheet> {
  final AuthUser _authUser = AuthUser();

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  List<ProjectCategory> categories = [];
  List<ProjectSubCategory> subCategories = [];

  ProjectCategory? selectedCategory;
  ProjectSubCategory? selectedSubCategory;

  File? selectedFile;
  bool isUploading = false;
  String? attachmentOriginalName; // JSON STRING
  String? attachmentDisplayName; // UI NAME

  @override
  void initState() {
    super.initState();

    titleController.text = widget.title;
    descriptionController.text = widget.description;
    attachmentOriginalName = widget.attachmentOriginalName;

    // Initialize with dummy data so it shows instantly while loading API options
    selectedCategory = ProjectCategory(
      id: "",
      name: widget.categoryName,
      subCategories: [],
    );
    categories = [selectedCategory!];

    selectedSubCategory = ProjectSubCategory(
      id: "",
      name: widget.subCategoryName,
    );
    subCategories = [selectedSubCategory!];

    // Parse JSON to get display name (file_name as requested)
    if (widget.attachmentOriginalName != null && widget.attachmentOriginalName!.startsWith('{')) {
      try {
        final Map<String, dynamic> data = jsonDecode(widget.attachmentOriginalName!);
        attachmentDisplayName = data["file_name"];
      } catch (e) {
        attachmentDisplayName = widget.attachmentOriginalName;
      }
    } else {
      attachmentDisplayName = widget.attachmentOriginalName;
    }

    _loadProjectOptions();
  }

  void _setInitialSelection() {
    // 1. Try to find the category in the loaded list
    final existingCategory = categories.cast<ProjectCategory?>().firstWhere(
          (c) => c?.name == widget.categoryName,
      orElse: () => null,
    );

    if (existingCategory != null) {
      selectedCategory = existingCategory;
    } else {
      // If not found in API, re-add the dummy one to the list to prevent dropdown crash
      if (selectedCategory != null && !categories.any((c) => c.name == widget.categoryName)) {
        categories.insert(0, selectedCategory!);
      }
    }

    // 2. Set subcategories based on selected category
    subCategories = selectedCategory?.subCategories ?? [];

    // 3. Try to find the subcategory
    final existingSub = subCategories.cast<ProjectSubCategory?>().firstWhere(
          (s) => s?.name == widget.subCategoryName,
      orElse: () => null,
    );

    if (existingSub != null) {
      selectedSubCategory = existingSub;
    } else {
      // If subcategory not found, ensure it exists in the list for dropdown safety
      if (selectedSubCategory != null && !subCategories.any((s) => s.name == widget.subCategoryName)) {
        subCategories.insert(0, selectedSubCategory!);
      }
    }
  }

  Future<void> _loadProjectOptions() async {
    final response = await _authUser.callApi(
      method: "GET",
      api: "/project/postproject_option",
      requireAuth: true,
    );

    if (response != null && response["status"] == 1) {
      final data = response["response"]["data"]["all_category"] as List;

      setState(() {
        categories = data
            .map((e) => ProjectCategory.fromJson(e))
            .toList();
      });

      _setInitialSelection();
    }
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles();

    if (result != null && result.files.single.path != null) {
      selectedFile = File(result.files.single.path!);
      await _uploadFile();
    }
  }

  Future<void> _uploadFile() async {
    final response = await _authUser.callApi(
      method: "CUSTOM_POST",
      api: "/upload_attachment",
      requireAuth: true,
      data: {
        "fileinput": selectedFile!,
        "from": "postjob",
      },
    );

    setState(() => isUploading = false);

    if (response != null && response["status"] == 1) {
      final uploadData = response["response"]["upload_response"];
      setState(() {
        final String fileName = uploadData["file_name"] ?? "";
        final String originalName = uploadData["original_name"] ?? "";
        
        attachmentOriginalName = '{"file_name":"$fileName","original_name":"$originalName"}';
        attachmentDisplayName = fileName; // Show file_name as requested
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 10,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFFF6F4F1),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),
            color: Colors.white,
            child: Center(
              child: const Text(
                "Edit Project Details",
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  OnboardingTextField(
                    controller: titleController,
                    label: "Job Title",
                  ),
        
                  const SizedBox(height: 12),
        
                  OnboardingDropdownField(
                    value: selectedCategory?.name,
                    hintText: "Category",
                    items: categories.map((e) => e.name).toList(),
                    onChanged: (value) {
                      final cat = categories.firstWhere((e) => e.name == value);
                      setState(() {
                        selectedCategory = cat;
                        subCategories = cat.subCategories;
                        selectedSubCategory = null;
                      });
                    },
                  ),
        
                  const SizedBox(height: 12),
        
                  if (selectedCategory != null)
                    OnboardingDropdownField(
                      value: selectedSubCategory?.name,
                      hintText: "Speciality",
                      items: subCategories.map((e) => e.name).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedSubCategory =
                              subCategories.firstWhere((e) => e.name == value);
                        });
                      },
                    ),
        
                  const SizedBox(height: 12),
        
                  PillDescriptionField(
                    controller: descriptionController,
                    hintText: "Project description",
                  ),
        
                  const SizedBox(height: 12),
        
                  InkWell(
                    onTap: _pickFile,
                    borderRadius: BorderRadius.circular(16),
                    child: DottedBorder(
                      borderType: BorderType.RRect,
                      radius: const Radius.circular(16),
                      dashPattern: const [4, 4],
                      color: const Color(0xFFE0E0E0),
                      strokeWidth: 1,
                      child: Container(
                        height: 60,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
        
                            /// ICON
                            Image.asset(
                              "assets/images/dwnld.png",
                              height: 35,
                              width: 35,
                              fit: BoxFit.contain,
                            ),
        
                            const SizedBox(width: 12),
        
                            /// TEXT
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "Project Attachment",
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF4A4A4A),
                                    ),
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    attachmentDisplayName ?? "Upload File (Max size: 2MB)",
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF9E9E9E),
                                    ),
                                  ),
                            
                                ],
                              ),
                            ),
             const SizedBox(width: 10),
                            if (isUploading)
                              const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            else if (attachmentDisplayName != null)
                              const Icon(
                                Icons.check_circle,
                                color: Colors.green,
                                size: 20,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: FullWidthButton(
              title: "Save Changes",
              onTap: () {
                if (titleController.text.isEmpty ||
                    selectedCategory == null ||
                    selectedSubCategory == null ||
                    descriptionController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Please fill all required fields")),
                  );
                  return;
                }

                Navigator.pop(context, {
                  "title": titleController.text,
                  "description": descriptionController.text,
                  "categoryName": selectedCategory!.name,
                  "subCategoryName": selectedSubCategory!.name,
                  "attachmentOriginalName": attachmentOriginalName,
                });
              },
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
