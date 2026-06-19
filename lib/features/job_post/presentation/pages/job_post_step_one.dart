import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:upwrkz/core/localization/t.dart';
import 'package:upwrkz/features/job_post/presentation/pages/job_post_step_two.dart';

import '../../../../Utils/auth_user.dart';
import '../../../../core/widgets/buttons/full_width_button.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../../core/widgets/textfields/onboarding_dropdown_field.dart';
import '../../../../core/widgets/textfields/onboarding_textfield.dart';
import '../../../../core/widgets/textfields/pill_description_field.dart';
import '../../data/models/project_option_models.dart';

class JobPostStepOne extends StatefulWidget {
  final String? projectId; // 👈 dataid for edit

  const JobPostStepOne({super.key, this.projectId});

  @override
  State<JobPostStepOne> createState() => _JobPostStepOneState();
}

class _JobPostStepOneState extends State<JobPostStepOne> {
  String? selectedCategoryId;
  String? selectedSubCategoryId;

  final AuthUser _authUser = AuthUser();

  List<ProjectCategory> categories = [];
  List<ProjectSubCategory> subCategories = [];

  ProjectCategory? selectedCategory;
  ProjectSubCategory? selectedSubCategory;

  bool isLoading = false;

  final TextEditingController titleController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController descriptionController = TextEditingController();

  String? selectedJobcategory;
  String? selectedSpeciality;

  File? selectedFile;
  bool isUploading = false;
  String? attachmentOriginalName; // BACKEND VALUE (JSON STRING)
  String? attachmentDisplayName; // UI DISPLAY VALUE

  int? projectId;

  @override
  void initState() {
    super.initState();
    _loadProjectOptions();
  }

  Future<void> _loadProjectOptions() async {
    setState(() => isLoading = true);

    final response = await _authUser.callApi(
      method: "GET",
      api: "/project/postproject_option",
      requireAuth: true,
    );

    setState(() => isLoading = false);

    if (response != null && response["status"] == 1) {
      final data = response["response"]["data"]["all_category"] as List;

      setState(() {
        categories = data.map((e) => ProjectCategory.fromJson(e)).toList();
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t(
              'failed_to_load_categories',
              fallback: "Failed to load categories",
            ),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.any);

    if (result != null && result.files.single.path != null) {
      setState(() {
        selectedFile = File(result.files.single.path!);
      });

      await _uploadFile();
    }
  }

  Future<void> _uploadFile() async {
    if (selectedFile == null) return;

    setState(() {
      isUploading = true;
      attachmentOriginalName = null;
      attachmentDisplayName = null;
    });

    final response = await _authUser.callApi(
      method: "CUSTOM_POST",
      api: "/upload_attachment",
      requireAuth: true,
      extraQuery: {
        "originatesoft_lang": "en",
        "member_id": "11", // ideally from session
      },
      data: {
        "fileinput": selectedFile!, // 👈 File object
        "from": "postjob", // 👈 Text field
      },
    );

    setState(() => isUploading = false);

    if (response != null && response["status"] == 1) {
      final uploadData = response["response"]["upload_response"];
      print("upload: $uploadData");

      setState(() {
        final String fileName = uploadData["file_name"] ?? "";
        final String originalName = uploadData["original_name"] ?? "";

        // Store as JSON string for backend
        attachmentOriginalName =
            '{"file_name":"$fileName","original_name":"$originalName"}';
        attachmentDisplayName = fileName;
      });
      print("upload name: $attachmentOriginalName");
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            // response?["response"]?["error"] ?? "File upload failed",
            t('file_upload_failed', fallback: "File upload failed"),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Color(0xFFF6F4F1), // Light green background
      resizeToAvoidBottomInset: true,
      drawer: const Sidebar(),
      body: SafeArea(
        child: Column(
          children: [
            /// TOP BAR
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 2),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 0),
                  Text(
                    t('post_a_project', fallback: "Post A Project"),
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),

            /// STEP INDICATOR
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      /// 01 CIRCLE
                      Container(
                        height: 28,
                        width: 28,
                        decoration: const BoxDecoration(
                          color: Color(0xFF4C9C2F),
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Padding(
                            padding: EdgeInsets.all(2),
                            child: Text(
                              "01",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 8),

                      const Text(
                        "/",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF4C9C2F),
                        ),
                      ),

                      const SizedBox(width: 8),

                      /// 04 CIRCLE
                      Container(
                        height: 28,
                        width: 28,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Color(0xFF4C9C2F),
                            width: 1.5,
                          ),
                        ),
                        child: const Center(
                          child: Padding(
                            padding: EdgeInsets.all(2),
                            child: Text(
                              "04",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF4C9C2F),
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  /// PROGRESS BAR
                  ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: SizedBox(
                      height: 5,
                      child: Stack(
                        children: [
                          /// Background
                          Container(
                            width: double.infinity,
                            color: Colors.grey.shade300,
                          ),

                          /// Gradient Progress
                          FractionallySizedBox(
                            widthFactor: 0.25, // progress value
                            child: Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Color(0xFF255812),
                                    Color(0xFF4FBE27),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 35),

            /// FORM
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: Column(
                    children: [
                      OnboardingTextField(
                        controller: titleController,
                        label: t('job_title', fallback: "Job Title*"),
                      ),

                      const SizedBox(height: 15),

                      OnboardingDropdownField(
                        value: selectedCategory?.name,
                        hintText: t('category', fallback: "Category*"),
                        items: categories.map((e) => e.name).toList(),
                        onChanged: (value) {
                          final category = categories.firstWhere(
                            (e) => e.name == value,
                          );

                          setState(() {
                            selectedCategory = category;
                            selectedCategoryId = category.id;
                            subCategories = category.subCategories;
                            selectedSubCategory = null;
                            selectedSubCategoryId = null;
                          });
                        },
                      ),

                      if (selectedCategory != null) ...[
                        const SizedBox(height: 15),

                        OnboardingDropdownField(
                          value: selectedSubCategory?.name,
                          hintText: t('speciality', fallback: "Speciality"),
                          items: subCategories.map((e) => e.name).toList(),
                          onChanged: (value) {
                            final sub = subCategories.firstWhere(
                              (e) => e.name == value,
                            );

                            setState(() {
                              selectedSubCategory = sub;
                              selectedSubCategoryId = sub.id;
                            });
                          },
                        ),
                      ],

                      const SizedBox(height: 15),

                      PillDescriptionField(
                        controller: descriptionController,
                        hintText: t(
                          'write_project_description',
                          fallback: "Write Project Description*",
                        ),
                      ),

                      const SizedBox(height: 15),

                      attachmentBox(),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsGeometry.fromSTEB(15, 10, 15, 20),
              child: FullWidthButton(
                title: t('continue', fallback: "Continue"),
                isLoading: isLoading,
                onTap: () async {
                  // Dismiss keyboard
                  FocusScope.of(context).unfocus();

                  if (titleController.text.isEmpty ||
                      selectedCategory == null ||
                      selectedSubCategory == null ||
                      descriptionController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          t(
                            'fill_all_required_fields',
                            fallback: "Please fill all required fields",
                          ),
                        ),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  /// PRINT DATA IN CONSOLE
                  debugPrint("========= JOB POST STEP 1 DATA =========");

                  debugPrint("Title: ${titleController.text}");
                  debugPrint("Description: ${descriptionController.text}");

                  debugPrint("Category ID: $selectedCategoryId");
                  debugPrint("Category Name: ${selectedCategory?.name}");

                  debugPrint("SubCategory ID: $selectedSubCategoryId");
                  debugPrint("SubCategory Name: ${selectedSubCategory?.name}");

                  debugPrint("Attachment Name: $attachmentOriginalName");

                  debugPrint("=======================================");

                  await Navigator.push(
                    context,
                    PageRouteBuilder(
                      transitionDuration: const Duration(milliseconds: 250),
                      reverseTransitionDuration: const Duration(
                        milliseconds: 120,
                      ),
                      pageBuilder: (_, __, ___) => JobPostStepTwo(
                        title: titleController.text,
                        description: descriptionController.text,
                        categoryId: selectedCategoryId!,
                        subCategoryId: selectedSubCategoryId!,
                        categoryName: selectedCategory!.name,
                        subCategoryName: selectedSubCategory!.name,
                        attachmentOriginalName: attachmentOriginalName,
                      ),
                      transitionsBuilder:
                          (_, animation, secondaryAnimation, child) {
                            final isReverse =
                                animation.status == AnimationStatus.reverse;

                            if (isReverse) {
                              return FadeTransition(
                                opacity: animation,
                                child: child,
                              );
                            }

                            const begin = Offset(1.0, 0.0);
                            const end = Offset.zero;

                            final slideTween = Tween(
                              begin: begin,
                              end: end,
                            ).chain(CurveTween(curve: Curves.easeOut));

                            return SlideTransition(
                              position: animation.drive(slideTween),
                              child: FadeTransition(
                                opacity: animation,
                                child: child,
                              ),
                            );
                          },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget attachmentBox() {
    bool isUploaded = attachmentOriginalName != null;
    return InkWell(
      onTap: _pickFile,
      borderRadius: BorderRadius.circular(12),
      child: DottedBorder(
        borderType: BorderType.RRect,
        radius: const Radius.circular(12),
        dashPattern: const [6, 4],
        color: isUploaded ? Colors.green : Colors.grey.shade300,
        strokeWidth: 1.2,
        child: Container(
          height: 65,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              /// ICON CIRCLE / LOADER
              if (isUploading)
                const SizedBox(
                  height: 32,
                  width: 32,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.green,
                  ),
                )
              else if (isUploaded)
                Container(
                  height: 32,
                  width: 32,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFDBEAFE)),
                  ),
                  child: const Icon(Icons.check_circle_outline, color: Colors.green, size: 20),
                )
              else
                Container(
                  height: 32,
                  width: 32,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.cloud_upload_outlined, color: Colors.grey, size: 20),
                ),
              const SizedBox(width: 12),

              /// TEXT info
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t('project_attachment', fallback: "Project Attachment"),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isUploading
                          ? t('uploading', fallback: "Uploading...")
                          : (attachmentDisplayName ?? t('tap_to_upload_file', fallback: "Tap to upload file")),
                      style: TextStyle(
                        fontSize: 12,
                        color: isUploaded
                            ? Colors.green
                            : Colors.grey.shade500,
                        fontWeight: isUploaded
                            ? FontWeight.w500
                            : FontWeight.normal,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (isUploaded)
                const Icon(Icons.cloud_done_outlined, color: Colors.green, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}
