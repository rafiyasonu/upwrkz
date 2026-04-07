import 'package:flutter/material.dart';
import '../../../Utils/auth_user.dart';
import '../../constants/colors.dart';
import '../buttons/full_width_button.dart';
import '../textfields/pill_description_field.dart';
import '../textfields/pill_half_text_field.dart';
import '../textfields/pill_text_field.dart';
class EditEducationSheet extends StatefulWidget {
  final Map<String, dynamic> educationData;
  const EditEducationSheet({Key? key, required this.educationData,}) : super(key: key);

  @override
  State<EditEducationSheet> createState() => _EditEducationSheetState();
}

class _EditEducationSheetState extends State<EditEducationSheet> {
  // --- Text Fields ---
  late TextEditingController _schoolCtrl;
  late TextEditingController _degreeCtrl;
  late TextEditingController _areaCtrl;
  late TextEditingController _descriptionCtrl;

  final AuthUser authUser = AuthUser();
  bool isSaving = false;

  String? selectedStartYear;
  String? selectedEndYear;
  final List<String> years = [
    "Year",
    ...List.generate(
      DateTime.now().year - 1970,
          (i) => (1970 + i).toString(),
    ).reversed
  ];

  @override
  void initState() {
    super.initState();

    _schoolCtrl = TextEditingController(
      text: widget.educationData["education_school"] ?? "",
    );

    _degreeCtrl = TextEditingController(
      text: widget.educationData["education_degree"] ?? "",
    );

    _areaCtrl = TextEditingController(
      text: widget.educationData["area_of_study"]
          ?? widget.educationData["education_area_of_study"]
          ?? "",
    );

    _descriptionCtrl = TextEditingController(
      text: widget.educationData["description"]
          ?? widget.educationData["education_description"]
          ?? "",
    );

    selectedStartYear =
        widget.educationData["education_from_year"]?.toString() ?? "Year";

    selectedEndYear =
        widget.educationData["education_end_year"]?.toString() ?? "Year";
  }


  @override
  void dispose() {
    _schoolCtrl.dispose();
    _degreeCtrl.dispose();
    _areaCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }
  Future<void> _saveEducation() async {
    if (isSaving) return;

    setState(() => isSaving = true);

    debugPrint("📤 Saving education...");

    final response = await authUser.callApi(
      method: "POST",
      api: "/user/save_profile",
      extraQuery: {
        "for": "education",
      },
      data: {
        "id": widget.educationData["education_id"].toString(),
        "school": _schoolCtrl.text.trim(),
        "degree": _degreeCtrl.text.trim(),
        "area_of_study": _areaCtrl.text.trim(),
        "description": _descriptionCtrl.text.trim(),
        "from_year": selectedStartYear != "Year" ? selectedStartYear : null,
        "end_year": selectedEndYear != "Year" ? selectedEndYear : null,
      }..removeWhere((k, v) => v == null || v == ""),
    );

    debugPrint("📥 Response => $response");

    if (!mounted) return;

    setState(() => isSaving = false);

// Treat status 0 as failure, show message
    if (response != null && response["status"] == 1) {
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to update education")),
      );
    }
  }

  Widget _label(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 2),
        child: Text(
          text,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,),
      child: SafeArea(
        child: Container(
          padding: const EdgeInsets.only(bottom: 20),
          decoration: BoxDecoration(
            color: Color(0xFFF6F4F1),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: const Text(
                    'Edit Education',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
            
                const SizedBox(height: 20),
            
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: Column(
                    children: [
                      _label("School / University"),
                      const SizedBox(height: 8),
                      PillTextField(controller: _schoolCtrl, hintText: "Enter University"),
                      const SizedBox(height: 15),
            
                      _label("Degree / Course"),
                      const SizedBox(height: 8),
                      PillTextField(controller: _degreeCtrl, hintText: "Enter Degree"),
                      const SizedBox(height: 15),
            
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _label("Start Year"),
                                const SizedBox(height: 8),
                                PillHalfTextField(
                                  value: selectedStartYear,
                                  hintText: "Year",
                                  items: years,
                                  onChanged: (v) => setState(() => selectedStartYear = v),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _label("End Year"),
                                const SizedBox(height: 8),
                                PillHalfTextField(
                                  value: selectedEndYear,
                                  hintText: "Year",
                                  items: years,
                                  onChanged: (v) => setState(() => selectedEndYear = v),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
            
                      const SizedBox(height: 15),
                      _label("Area of Study (Optional)"),
                      const SizedBox(height: 8),
                      PillTextField(
                        controller: _areaCtrl,
                        hintText: "Enter area of study",
                      ),
                      const SizedBox(height: 15),
                      _label("Description (Optional)"),
                      const SizedBox(height: 8),
                      PillDescriptionField(
                        controller: _descriptionCtrl,
                        hintText: "Write description",
                      ),
                      const SizedBox(height: 30),
            
                      FullWidthButton(
                        title: isSaving ? "Saving..." : "Save",
                        onTap: isSaving ? null : _saveEducation,
                      )
            
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
