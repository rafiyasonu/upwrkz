import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../../Utils/auth_user.dart';
import '../../../features/job_post/data/models/project_option_models.dart';
import '../../constants/colors.dart';
import '../buttons/full_width_button.dart';
import '../textfields/onboarding_dropdown_field.dart';
import '../textfields/onboarding_textfield.dart';
import '../textfields/pill_description_field.dart';
import '../textfields/pill_text_field.dart';

class EditProjectDetailsSheet extends StatefulWidget {
  final String title;
  final String description;
  final String categoryName;
  final String subCategoryName;
  final String? attachmentOriginalName;

  const EditProjectDetailsSheet({
    super.key,
    required this.title,
    required this.description,
    required this.categoryName,
    required this.subCategoryName,
    this.attachmentOriginalName,
  });

  @override
  State<EditProjectDetailsSheet> createState() =>
      _EditProjectDetailsSheetState();
}

class _EditProjectDetailsSheetState extends State<EditProjectDetailsSheet> {
  final AuthUser _authUser = AuthUser();

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  List<ProjectCategory> categories = [];
  List<ProjectSubCategory> subCategories = [];

  ProjectCategory? selectedCategory;
  ProjectSubCategory? selectedSubCategory;

  File? selectedFile;
  bool isUploading = false;
  String? attachmentOriginalName;

  @override
  void initState() {
    super.initState();

    titleController.text = widget.title;
    descriptionController.text = widget.description;
    attachmentOriginalName = widget.attachmentOriginalName;

    _loadProjectOptions();
  }

  void _setInitialSelection() {
    selectedCategory =
        categories.firstWhere((c) => c.name == widget.categoryName);

    subCategories = selectedCategory!.subCategories;

    selectedSubCategory = subCategories
        .firstWhere((s) => s.name == widget.subCategoryName);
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

    if (response != null && response["status"] == 1) {
      setState(() {
        attachmentOriginalName =
        response["response"]["upload_response"]["original_name"];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.only(bottom: 20,),
        decoration: const BoxDecoration(
          color: AppColors.backgroundColor,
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
      SingleChildScrollView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 16,
        ),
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
              child: DottedBorder(
                color: Colors.black38,
                dashPattern: const [6, 4],
                borderType: BorderType.RRect,
                radius: const Radius.circular(20),
                child: Container(
                  height: 110,
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      isUploading
                          ? const CircularProgressIndicator()
                          : const Icon(Icons.cloud_upload,
                          size: 36, color: AppColors.primary),
                      const SizedBox(height: 8),
                      const Text("Project Attachment"),
                      const SizedBox(height: 4),
                      Text(
                        attachmentOriginalName ?? "Upload File",
                        style: const TextStyle(color: Colors.black54),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            FullWidthButton(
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
          ],
        ),
      )
      ],
        ),
      ),
    );
  }
}