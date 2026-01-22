import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:upwrkz/features/job_post/presentation/pages/job_post_step_two.dart';

import '../../../../Utils/auth_user.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/widgets/buttons/full_width_button.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../../core/widgets/textfields/onboarding_dropdown_field.dart';
import '../../../../core/widgets/textfields/onboarding_textfield.dart';
import '../../../../core/widgets/textfields/pill_description_field.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';
import '../../data/models/project_option_models.dart';

class JobPostStepOne extends StatefulWidget {
  final String? projectId; // 👈 dataid for edit

  const JobPostStepOne({
    super.key,
    this.projectId,
  });

  @override
  State<JobPostStepOne> createState() => _JobPostStepOneState();
}

class _JobPostStepOneState extends State<JobPostStepOne> {
  bool get isEdit => widget.projectId != null;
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
  String? attachmentOriginalName; // BACKEND VALUE ONLY

  int? projectId;

  @override
  void initState() {
    super.initState();
    _loadProjectOptions();
  }
  // Future<void> _loadProjectOptions() async {
  //   setState(() => isLoading = true);
  //
  //   final response = await _authUser.callApi(
  //     method: "GET",
  //     api: "/project/postproject_option",
  //     requireAuth: true,
  //   );
  //
  //   setState(() => isLoading = false);
  //
  //   if (response != null && response["status"] == 1) {
  //     final data = response["response"]["data"]["all_category"] as List;
  //
  //     setState(() {
  //       categories = data
  //           .map((e) => ProjectCategory.fromJson(e))
  //           .toList();
  //     });
  //   } else {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text("Failed to load categories")),
  //     );
  //   }
  // }

  Future<void> _loadProjectOptions() async {
    setState(() => isLoading = true);

    final response = await _authUser.callApi(
      method: "GET",
      api: "/project/postproject",
      requireAuth: true,
      extraQuery: {
        "originatesoft_lang": "en",
        "member_id": "6",
        if (isEdit) "dataid": widget.projectId.toString(), // 🔥 KEY
      },
    );

    setState(() => isLoading = false);

    if (response != null && response["status"] == 1) {
      final data = response["response"]["data"];

      /// 1️⃣ LOAD CATEGORY OPTIONS
      final categoryList = data["all_category"] as List;
      categories = categoryList
          .map((e) => ProjectCategory.fromJson(e))
          .toList();

      /// 2️⃣ PREFILL DATA (ONLY IN EDIT MODE)
      if (isEdit) {
        _prefillForm(data["project_details"]);
      }

      setState(() {});
    }
  }

  void _prefillForm(Map<String, dynamic> project) {
    // TEXT FIELDS
    titleController.text = project["title"] ?? "";
    descriptionController.text = project["description"] ?? "";

    attachmentOriginalName = project["attachment"];

    // CATEGORY
    selectedCategory = categories.firstWhere(
          (c) => c.id == project["category_id"],
      orElse: () => categories.first,
    );

    selectedCategoryId = selectedCategory!.id;
    subCategories = selectedCategory!.subCategories;

    // SUB CATEGORY
    selectedSubCategory = subCategories.firstWhere(
          (s) => s.id == project["subcategory_id"],
      orElse: () => subCategories.first,
    );

    selectedSubCategoryId = selectedSubCategory!.id;
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.any,
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        selectedFile = File(result.files.single.path!);
      });

      await _uploadFile();
    }
  }

  Future<void> _uploadFile() async {
    if (selectedFile == null) return;

    setState(() => isUploading = true);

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
        "from": "postjob",           // 👈 Text field
      },
    );

    setState(() => isUploading = false);

    if (response != null && response["status"] == 1) {
      final uploadData = response["response"]["upload_response"];
      print("upload: $uploadData");

      setState(() {
        attachmentOriginalName = uploadData["original_name"]; // ✅ REQUIRED
      });
      print("upload name: $attachmentOriginalName");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("File uploaded successfully")),
      );
    }
    else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response?["response"]?["error"] ?? "File upload failed",
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.backgroundColor, // Light green background
      drawer: const Sidebar(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppHeader(
            onMenuTap: () {
              _scaffoldKey.currentState!.openDrawer(); // <<< OPEN SIDEBAR
            },
            onNotificationTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const NotificationScreen(),
                ),
              );
            },
            onLanguageTap: () {
              // Open language selection popup
            },
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsetsGeometry.fromSTEB(15, 20, 15, 20),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Text(
                            "1",
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Colors.white
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(0, 5, 0, 0),
                          child: const Text(
                            "/",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(0, 10, 0, 0),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Text(
                              "4",
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Center(
                      child: const Text(
                        "Fill the project details",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    SizedBox(height: 20,),
                    OnboardingTextField(
                      controller: titleController,
                      label: "Job Title",
                    ),
                    const SizedBox(height: 15),

                    OnboardingDropdownField(
                      value: selectedCategory?.name,
                      hintText: "Category",
                      items: categories.map((e) => e.name).toList(),
                      onChanged: (value) {
                        final category = categories.firstWhere((e) => e.name == value);

                        setState(() {
                          selectedCategory = category;
                          selectedCategoryId = category.id; // ✅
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
                        hintText: "Speciality",
                        items: subCategories.map((e) => e.name).toList(),
                        onChanged: (value) {
                          final sub = subCategories.firstWhere((e) => e.name == value);

                          setState(() {
                            selectedSubCategory = sub;
                            selectedSubCategoryId = sub.id; // ✅
                          });
                        },

                      ),
                    ],

                    const SizedBox(height: 15),

                    PillDescriptionField(
                      controller: descriptionController,
                      hintText: "Write description here...",
                    ),

                    const SizedBox(height: 15),
                    fileUploadBox(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsetsGeometry.fromSTEB(15, 0, 15, 20),
        child: FullWidthButton(
          title: "Next",
          onTap: () {
            if (titleController.text.isEmpty ||
                selectedCategory == null ||
                selectedSubCategory == null || descriptionController.text.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Please fill all required fields")),
              );
              return;
            }

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => JobPostStepTwo(
                  projectId: widget.projectId, // 🔥 pass forward
                  title: titleController.text,
                  description: descriptionController.text,

                  // 🔑 PASS IDS (REQUIRED)
                  categoryId: selectedCategoryId!,
                  subCategoryId: selectedSubCategoryId!,

                  // 🧠 names optional (UI only)
                  categoryName: selectedCategory!.name,
                  subCategoryName: selectedSubCategory!.name,

                  attachmentOriginalName: attachmentOriginalName,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget fileUploadBox() {
    return InkWell(
      onTap: _pickFile,
      child: DottedBorder(
        color: Colors.black38,
        strokeWidth: 1.2,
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
    );
  }

}