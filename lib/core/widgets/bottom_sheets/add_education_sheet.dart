import 'package:flutter/material.dart';
import '../../../Utils/auth_user.dart';
import '../../constants/colors.dart';
import '../buttons/full_width_button.dart';
import '../textfields/pill_description_field.dart';
import '../textfields/pill_text_field.dart';
import '../textfields/pill_half_text_field.dart';

class AddEducationSheet extends StatefulWidget {
  final Map<String, dynamic> profileData;
  const AddEducationSheet({Key? key,  required this.profileData,}) : super(key: key);

  @override
  State<AddEducationSheet> createState() => _AddEducationSheetState();
}

class _AddEducationSheetState extends State<AddEducationSheet> {
  final _schoolCtrl = TextEditingController();
  final _degreeCtrl = TextEditingController();

  final _areaCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();

  String? selectedStartMonth;
  String? selectedStartYear;
  String? selectedEndMonth;
  String? selectedEndYear;

  final List<String> months = [
    "Jan", "Feb", "Mar", "Apr", "May", "Jun",
    "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
  ];

  final List<String> years = [
    "Year",
    ...List.generate(2026 - 1980 + 1,
            (index) => (2026 - index).toString()),
  ];

  Future<void> _saveEducation() async {
    final authUser = AuthUser();

    final payload = {
      "school": _schoolCtrl.text.trim(),
      "degree": _degreeCtrl.text.trim(),
      "area_of_study": _areaCtrl.text.trim(),
      "description": _descriptionCtrl.text.trim(),
      "from_year": selectedStartYear,
      "end_year": selectedEndYear,
    };

    payload.removeWhere((k, v) => v == null || v == "");

    final response = await authUser.callApi(
      method: "POST",
      api: "/user/save_profile",
      data: payload,
      extraQuery: {"for": "education"},
    );

    if (response != null && response["status"] == 1) {
      Navigator.pop(context, true); // ✅ JUST CLOSE
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to save education")),
      );
    }
  }

  @override
  void dispose() {
    _schoolCtrl.dispose();
    _degreeCtrl.dispose();
    _areaCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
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
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        child: Container(
          padding: const EdgeInsets.only(bottom: 20),
          decoration: BoxDecoration(
            color: Color(0xFFF6F4F1), // SAME AS EDIT SHEET
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header UI EXACTLY SAME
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
                    'Add Education',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
            
                const SizedBox(height: 20),
            
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Column(
                    children: [
                      PillTextField(controller: _schoolCtrl, hintText: "School / College"),
                      const SizedBox(height: 15),
            
                      PillTextField(controller: _degreeCtrl, hintText: "Degree"),
                      const SizedBox(height: 15),
            
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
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
                      PillTextField(
                        controller: _areaCtrl,
                        hintText: "Enter area of study",
                      ),
            
                      const SizedBox(height: 15),
            
                      PillDescriptionField(
                        controller: _descriptionCtrl,
                        hintText: "Write description",
                      ),
            
                      const SizedBox(height: 30),
            
                      FullWidthButton(
                        title: "Add Education",
                        onTap: () {
                          _saveEducation();
                        },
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
