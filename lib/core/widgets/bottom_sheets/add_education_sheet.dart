import 'package:flutter/material.dart';
import '../../localization/t.dart';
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
        SnackBar(content: Text(t('failed_to_save_education', fallback: "Failed to save education"))),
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
          decoration: const BoxDecoration(
            color: Color(0xFFF6F4F1),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  child: Text(
                    t('add_education', fallback: 'Add Education'),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      PillTextField(
                        controller: _schoolCtrl,
                        hintText: t('school_college', fallback: "School / College"),
                      ),
                      const SizedBox(height: 15),
                      PillTextField(
                        controller: _degreeCtrl,
                        hintText: t('degree', fallback: "Degree"),
                      ),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          Expanded(
                            child: PillHalfTextField(
                              value: selectedStartYear,
                              hintText: t('start_year', fallback: "Year"),
                              items: years,
                              onChanged: (v) => setState(() => selectedStartYear = v),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: PillHalfTextField(
                              value: selectedEndYear,
                              hintText: t('end_year', fallback: "Year"),
                              items: years,
                              onChanged: (v) => setState(() => selectedEndYear = v),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      PillTextField(
                        controller: _areaCtrl,
                        hintText: t('enter_area_of_study', fallback: "Enter area of study"),
                      ),
                      const SizedBox(height: 15),
                      PillDescriptionField(
                        controller: _descriptionCtrl,
                        hintText: t('write_description', fallback: "Write description"),
                      ),
                      const SizedBox(height: 30),
                      FullWidthButton(
                        title: t('add_education', fallback: "Add Education"),
                        onTap: _saveEducation,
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
