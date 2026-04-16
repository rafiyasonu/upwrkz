import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../Utils/auth_user.dart';
import '../../constants/colors.dart';
import '../buttons/full_width_button.dart';
import '../textfields/onboarding_dropdown_field.dart';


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

  bool _isLoadingOptions = true;

  Future<void> _loadAvailabilityOptions() async {
    setState(() => _isLoadingOptions = true);

    try {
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

        // 🔥 IMPORTANT: Prefill AFTER data is ready
        _prefillAvailability();

        setState(() {});
      }
    } catch (e) {
      debugPrint("Error loading availability options: $e");
    } finally {
      setState(() => _isLoadingOptions = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _hourlyRateCtrl = TextEditingController(text: widget.hourlyRate);
    _availabilityCtrl = TextEditingController(text: widget.availability);
    _descriptionCtrl = TextEditingController(text: widget.description);
    selectedAvailabilityKey = widget.availability;
    // Parse initial availability status
    _parseInitialAvailability();

    // Load options from API
    _loadAvailabilityOptions();
  }

  void _parseInitialAvailability() {
    debugPrint('📅 Parsing initial availability: ${widget.availability}');

    // Check if it's offline until date
    if (widget.availability.startsWith("Offline till") ||
        widget.availability.startsWith("offline_until:")) {
      availabilityStatus = AvailabilityStatus.notAvailable;
      selectedAvailabilityKey = null;
      selectedAvailabilityName = null;

      // Try to extract date if available
      try {
        String dateStr = widget.availability.contains("offline_until:")
            ? widget.availability.replaceAll("offline_until:", "")
            : widget.availability.replaceAll("Offline till ", "").trim();

        if (dateStr.isNotEmpty && dateStr != "null") {
          // Try to parse the date - handle different formats
          DateTime? parsedDate;

          // Try parsing as ISO format first
          try {
            parsedDate = DateTime.parse(dateStr);
          } catch (e) {
            // Try parsing as "dd MMM yyyy" format
            try {
              parsedDate = DateFormat('dd MMM yyyy').parse(dateStr);
            } catch (e2) {
              // Try parsing as "yyyy-MM-dd" format
              try {
                parsedDate = DateFormat('yyyy-MM-dd').parse(dateStr);
              } catch (e3) {
                debugPrint('Could not parse date: $dateStr');
              }
            }
          }

          if (parsedDate != null) {
            selectedAvailableDate = parsedDate;
            dateController.text = DateFormat('dd MMM yyyy').format(parsedDate);
            debugPrint('📅 Parsed date: ${DateFormat('dd MMM yyyy').format(parsedDate)}');
          }
        }
      } catch (e) {
        debugPrint('Error parsing date in EditAboutSheet: $e');
      }
    } else {
      availabilityStatus = AvailabilityStatus.available;
      selectedAvailableDate = null;
      dateController.clear();

      // This is for available with hours
      if (widget.availability.isNotEmpty &&
          widget.availability != "0" &&
          widget.availability != "null") {
        selectedAvailabilityKey = widget.availability;
        debugPrint('📅 Set selectedAvailabilityKey to: $selectedAvailabilityKey');
      } else {
        selectedAvailabilityKey = null;
        debugPrint('📅 No availability key found');
      }
      selectedAvailabilityName = null;
    }
  }

  @override
  void dispose() {
    _hourlyRateCtrl.dispose();
    _availabilityCtrl.dispose();
    _descriptionCtrl.dispose();
    dateController.dispose();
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

  // Custom date field that matches the styling of other fields
  Widget _buildDateField() {
    return GestureDetector(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: selectedAvailableDate ?? DateTime.now(),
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
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: Colors.black12,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              dateController.text.isEmpty
                  ? "Select Date"
                  : dateController.text,
              style: TextStyle(
                color: dateController.text.isEmpty
                    ? Colors.grey.shade600
                    : Colors.black,
                fontSize: 16,
              ),
            ),
            const Icon(
              Icons.calendar_today,
              size: 18,
              color: Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF6F4F1),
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
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: const Text(
                'Edit About',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),

            // Scrollable content with keyboard handling
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.only(
                  left: 18,
                  right: 18,
                  top: 20,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                ),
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
                        fillColor: Colors.transparent,
                        contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(13),
                          borderSide: const BorderSide(
                            color: Colors.black12,
                            width: 1,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(13),
                          borderSide: BorderSide(
                            color: AppColors.primary,
                            width: 1.5,
                          ),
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
                                      if (value == AvailabilityStatus.available) {
                                        selectedAvailableDate = null;
                                        dateController.clear();
                                      }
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
                                      if (value == AvailabilityStatus.notAvailable) {
                                        selectedAvailabilityKey = null;
                                        selectedAvailabilityName = null;
                                      }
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
                      _isLoadingOptions
                          ? Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(
                            color: Colors.black12,
                            width: 1,
                          ),
                        ),
                        child: const Center(
                          child: SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      )
                          : OnboardingDropdownField(
                        value: availabilityOptions
                            .any((e) => e["name"] == selectedAvailabilityName)
                            ? selectedAvailabilityName
                            : null,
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
                      _buildDateField(),


                    const SizedBox(height: 30),

                    // Submit button
                    // In EditAboutSheet's build method, update the Save button onTap:

                    FullWidthButton(
                      title: "Save",
                      onTap: () {
                        _formatHourlyRate();

                        String availabilityDisplay;
                        String availabilityValue = "";

                        if (availabilityStatus == AvailabilityStatus.available) {
                          availabilityDisplay = selectedAvailabilityName ?? "Available";
                          availabilityValue = selectedAvailabilityKey ?? "";
                        } else {
                          availabilityDisplay = selectedAvailableDate != null
                              ? "Offline till ${DateFormat('dd MMM yyyy').format(selectedAvailableDate!)}"
                              : "Offline";
                          availabilityValue = "offline_until:${selectedAvailableDate?.toIso8601String() ?? ""}";
                        }

                        Navigator.pop(context, {
                          "hourlyRate": _hourlyRateCtrl.text,
                          "availabilityStatus": availabilityStatus,
                          "availabilityDisplay": availabilityDisplay,
                          "availabilityValue": availabilityValue, // This will be either the key or offline_until:date
                          "availableDate": selectedAvailableDate,
                          "description": _descriptionCtrl.text.trim(),
                        });
                      },
                    )
                  ],
                ),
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

// In EditAboutSheet, update the _prefillAvailability method:

  void _prefillAvailability() {
    if (availabilityOptions.isEmpty) return;

    debugPrint('📅 Prefilling availability - selectedAvailabilityKey: $selectedAvailabilityKey');
    debugPrint('📅 Available options: ${availabilityOptions.map((e) => "${e["key"]}=${e["name"]}").toList()}');

    // If we have a selected key, find and set the corresponding name
    if (selectedAvailabilityKey != null && selectedAvailabilityKey!.isNotEmpty) {
      final match = availabilityOptions.firstWhere(
            (e) => e["key"] == selectedAvailabilityKey,
        orElse: () => {},
      );

      if (match.isNotEmpty) {
        selectedAvailabilityName = match["name"];
        debugPrint('📅 Prefilled availability name: $selectedAvailabilityName for key: $selectedAvailabilityKey');
      } else {
        debugPrint('📅 No match found for key: $selectedAvailabilityKey');
        selectedAvailabilityName = null;
      }
    } else {
      selectedAvailabilityName = null;
      debugPrint('📅 No selectedAvailabilityKey to prefill');
    }

    // Trigger UI update
    setState(() {});
  }
}