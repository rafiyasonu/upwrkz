import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../Utils/auth_user.dart';
import '../../../features/profile_onboarding/presentation/pages/personal_details.dart';
import '../../constants/colors.dart';
import '../buttons/full_width_button.dart';
import '../textfields/onboarding_dropdown_field.dart';
import '../textfields/pill_description_field.dart';
import '../textfields/pill_text_field.dart';

enum AvailabilityStatus { available, notAvailable }
class EditAboutSheet extends StatefulWidget {
  final String hourlyRate;
  final String availability;
  final String description;

  const EditAboutSheet({
    Key? key,
    required this.hourlyRate,
    required this.availability,
    required this.description,
  }) : super(key: key);

  @override
  State<EditAboutSheet> createState() => _EditAboutSheetState();
}

class _EditAboutSheetState extends State<EditAboutSheet> {
  late TextEditingController _hourlyRateCtrl;
  late TextEditingController _availabilityCtrl;
  late TextEditingController _descriptionCtrl;

  AvailabilityStatus availabilityStatus = AvailabilityStatus.available;

  String? selectedAvailabilityKey;
  String? selectedAvailabilityName;
  DateTime? selectedAvailableDate;

  final TextEditingController dateController = TextEditingController();

  List<Map<String, String>> availabilityOptions = [];
  final AuthUser _authUser = AuthUser();

  Future<void> _loadAvailabilityOptions() async {
    final res = await _authUser.callApi(
      method: "GET",
      api: "/project/postproject_option",
    );

    if (res != null &&
        res["status"] == 1 &&
        res["response"]?["data"]?["all_projectDurationTime"] != null) {

      final map = res["response"]["data"]["all_projectDurationTime"] as Map;

      availabilityOptions = map.entries.map<Map<String, String>>((e) {
        return {
          "key": e.key.toString(),
          "name": e.value["name"].toString(),
        };
      }).toList();

      _prefillAvailability(); // 🔥 IMPORTANT
      setState(() {});
    }
  }

  @override
  void initState() {
    super.initState();
    _hourlyRateCtrl = TextEditingController(text: widget.hourlyRate);
    _availabilityCtrl = TextEditingController(text: widget.availability);
    _descriptionCtrl = TextEditingController(text: widget.description);
    _loadAvailabilityOptions();
  }


  @override
  void dispose() {
    _hourlyRateCtrl.dispose();
    _availabilityCtrl.dispose();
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
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: AppColors.backgroundColor,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 17),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: const Text(
                'Edit About',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),

            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                children: [
                  _label('Hourly Rate'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _hourlyRateCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onEditingComplete: _formatHourlyRate,
                    decoration: InputDecoration(
                      hintText: "\$ 5.00",
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  _label('Availability'),
                  const SizedBox(height: 5),

                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              availabilityStatus = AvailabilityStatus.available;
                              selectedAvailableDate = null;
                              dateController.clear();
                            });
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Radio<AvailabilityStatus>(
                                value: AvailabilityStatus.available,
                                groupValue: availabilityStatus,
                                activeColor: AppColors.primary,
                                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                visualDensity: VisualDensity.compact,
                                onChanged: (value) {
                                  setState(() {
                                    availabilityStatus = value!;
                                  });
                                },
                              ),
                              const Text("Available"),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              availabilityStatus = AvailabilityStatus.notAvailable;
                              selectedAvailabilityKey = null;
                              selectedAvailabilityName = null;
                            });
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Radio<AvailabilityStatus>(
                                value: AvailabilityStatus.notAvailable,
                                groupValue: availabilityStatus,
                                activeColor: AppColors.primary,
                                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                visualDensity: VisualDensity.compact,
                                onChanged: (value) {
                                  setState(() {
                                    availabilityStatus = value!;
                                  });
                                },
                              ),
                              const Text("Not available"),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  if (availabilityStatus == AvailabilityStatus.available)
                    OnboardingDropdownField(
                      value: selectedAvailabilityName,
                      hintText: "Select Hours",
                      items: availabilityOptions.map((e) => e["name"]!).toList(),
                      onChanged: (value) {
                        final selected = availabilityOptions.firstWhere(
                              (e) => e["name"] == value,
                        );

                        setState(() {
                          selectedAvailabilityName = selected["name"];
                          selectedAvailabilityKey = selected["key"];
                        });
                      },
                    ),
                  if (availabilityStatus == AvailabilityStatus.notAvailable)
                    DateSelectField(
                      controller: dateController,
                      hint: "Select Date",
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                        );

                        if (picked != null) {
                          setState(() {
                            selectedAvailableDate = picked;
                            dateController.text =
                                DateFormat('dd MMM yyyy').format(picked);
                          });
                        }
                      },
                    ),

                  const SizedBox(height: 18),

                  _label('Description'),
                  const SizedBox(height: 8),
                  PillDescriptionField(
                    controller: _descriptionCtrl,
                    hintText: "Write about yourself...",
                  ),
                  const SizedBox(height: 30),


                  // Submit button
                  FullWidthButton(
                    title: "Save",
                    onTap: () {
                      _formatHourlyRate();

                      Navigator.pop(context, {
                        "hourlyRate": _hourlyRateCtrl.text,
                        "availabilityStatus": availabilityStatus,
                        "availabilityDisplay":
                        availabilityStatus == AvailabilityStatus.available
                            ? selectedAvailabilityName
                            : "Offline until ${DateFormat('dd MMM yyyy').format(selectedAvailableDate!)}",
                        "availabilityKey": selectedAvailabilityKey,
                        "availableDate": selectedAvailableDate,
                        "description": _descriptionCtrl.text.trim(),
                      });

                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _formatHourlyRate() {
    final value = double.tryParse(_hourlyRateCtrl.text);
    if (value != null) {
      _hourlyRateCtrl.text = value.toStringAsFixed(2);
    }
  }
  void _prefillAvailability() {
    // Case 1: Available with hours
    if (widget.availability.isNotEmpty &&
        widget.availability != "not_available") {

      availabilityStatus = AvailabilityStatus.available;

      final match = availabilityOptions.firstWhere(
            (e) => e["name"] == widget.availability,
        orElse: () => {},
      );

      if (match.isNotEmpty) {
        selectedAvailabilityName = match["name"];
        selectedAvailabilityKey = match["key"];
      }
    }

    // Case 2: Not available until date
    if (widget.availability.startsWith("offline_until")) {
      availabilityStatus = AvailabilityStatus.notAvailable;

      final dateStr = widget.availability.replaceAll("offline_until:", "");
      selectedAvailableDate = DateTime.tryParse(dateStr);

      if (selectedAvailableDate != null) {
        dateController.text =
            DateFormat('dd MMM yyyy').format(selectedAvailableDate!);
      }
    }
  }

}
