import 'package:flutter/material.dart';
import '../../../../Utils/auth_user.dart';
import '../../../../core/session/session.dart';
import '../../constants/colors.dart';
import '../buttons/full_width_button.dart';

class AddLanguageSheet extends StatefulWidget {
  final Map<String, dynamic>? profileData;

  const AddLanguageSheet({
    Key? key,
    this.profileData,
  }) : super(key: key);

  @override
  State<AddLanguageSheet> createState() => _AddLanguageSheetState();
}

class _AddLanguageSheetState extends State<AddLanguageSheet> {
  String? selectedLanguage = "Select Language";
  String? selectedProficiency = "Select Proficiency";

  List<Map<String, String>> languageOptions = [];
  List<Map<String, String>> proficiencyOptions = [];

  bool isLoading = true;

  final AuthUser authUser = AuthUser();

  // Language dropdown
  final LayerLink _languageLayerLink = LayerLink();
  OverlayEntry? _languageOverlayEntry;
  final GlobalKey _languageFieldKey = GlobalKey();

  // Proficiency dropdown
  final LayerLink _proficiencyLayerLink = LayerLink();
  OverlayEntry? _proficiencyOverlayEntry;
  final GlobalKey _proficiencyFieldKey = GlobalKey();

  void _toggleLanguageDropdown() {
    if (_languageOverlayEntry == null) {
      _languageOverlayEntry = _createLanguageOverlay();
      Overlay.of(context).insert(_languageOverlayEntry!);
    } else {
      _languageOverlayEntry!.remove();
      _languageOverlayEntry = null;
    }
  }

  void _toggleProficiencyDropdown() {
    if (_proficiencyOverlayEntry == null) {
      _proficiencyOverlayEntry = _createProficiencyOverlay();
      Overlay.of(context).insert(_proficiencyOverlayEntry!);
    } else {
      _proficiencyOverlayEntry!.remove();
      _proficiencyOverlayEntry = null;
    }
  }

  OverlayEntry _createLanguageOverlay() {
    RenderBox renderBox =
    _languageFieldKey.currentContext!.findRenderObject() as RenderBox;

    final size = renderBox.size;
    final offset = renderBox.localToGlobal(Offset.zero);

    return OverlayEntry(
      builder: (context) => Positioned(
        left: offset.dx,
        top: offset.dy + size.height + 5,
        width: size.width,
        child: Material(
          elevation: 4,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: 170,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                ...languageOptions.map((lang) {
                  return ListTile(
                    title: Text(
                      lang["name"]!,
                      style: const TextStyle(fontSize: 14),
                    ),
                    onTap: () {
                      setState(() {
                        selectedLanguage = lang["name"];
                      });

                      _languageOverlayEntry?.remove();
                      _languageOverlayEntry = null;
                    },
                  );
                }).toList(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  OverlayEntry _createProficiencyOverlay() {
    RenderBox renderBox =
    _proficiencyFieldKey.currentContext!.findRenderObject() as RenderBox;

    final size = renderBox.size;
    final offset = renderBox.localToGlobal(Offset.zero);

    return OverlayEntry(
      builder: (context) => Positioned(
        left: offset.dx,
        top: offset.dy + size.height + 5,
        width: size.width,
        child: Material(
          elevation: 4,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: 170,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                ...proficiencyOptions.map((prof) {
                  return ListTile(
                    title: Text(
                      prof["name"]!,
                      style: const TextStyle(fontSize: 14),
                    ),
                    onTap: () {
                      setState(() {
                        selectedProficiency = prof["name"];
                      });

                      _proficiencyOverlayEntry?.remove();
                      _proficiencyOverlayEntry = null;
                    },
                  );
                }).toList(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _loadLanguageOptions();
  }

  @override
  void dispose() {
    _languageOverlayEntry?.remove();
    _proficiencyOverlayEntry?.remove();
    super.dispose();
  }

  Future<void> _loadLanguageOptions() async {
    // If profileData is passed from parent, use it
    if (widget.profileData != null &&
        widget.profileData!.containsKey('options') &&
        widget.profileData!['options'] != null) {

      final options = widget.profileData!['options'];

      // Load languages
      if (options['all_language'] != null) {
        final languages = (options['all_language'] as List)
            .map<Map<String, String>>((e) => {
          "id": e["language_id"].toString(),
          "name": e["language_name"].toString(),
        })
            .toList();

        languageOptions = languages;
      }

      // Load proficiencies
      if (options['language_preference'] != null) {
        final proficiencies = (options['language_preference'] as List)
            .map<Map<String, String>>((e) => {
          "id": e["language_preference_id"].toString(),
          "name": e["language_preference_name"].toString(),
        })
            .toList();

        proficiencyOptions = proficiencies;
      }

      setState(() {
        isLoading = false;
      });
      return;
    }

    // Otherwise fetch from API
    try {
      final memberId = userSession.memberId;
      final response = await authUser.callApi(
        method: "GET",
        api: "/user/details",
        extraQuery: {
          "member_id": memberId,
          "profile_id": memberId,
          "originatesoft_lang": "en",
        },
      );

      if (response != null && response["status"] == 1) {
        final options = response["response"]["options"];

        // Load languages
        final languages = (options["all_language"] as List)
            .map<Map<String, String>>((e) => {
          "id": e["language_id"].toString(),
          "name": e["language_name"].toString(),
        })
            .toList();

        // Load proficiencies
        final proficiencies = (options["language_preference"] as List)
            .map<Map<String, String>>((e) => {
          "id": e["language_preference_id"].toString(),
          "name": e["language_preference_name"].toString(),
        })
            .toList();

        setState(() {
          languageOptions = languages;
          proficiencyOptions = proficiencies;
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint("❌ Error loading options: $e");
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        height: 520,
        padding: const EdgeInsets.only(bottom: 20),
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
            // ---------- HEADER ----------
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
                'Add Language',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),

            const SizedBox(height: 20),

            // ----------- FORM ----------
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Column(
                  children: [
                    const SizedBox(height: 8),

                    if (isLoading)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: CircularProgressIndicator(
                            color: Colors.green,
                          ),
                        ),
                      )
                    else
                      Column(
                        children: [
                          // Language Dropdown
                          GestureDetector(
                            key: _languageFieldKey,
                            onTap: _toggleLanguageDropdown,
                            child: Container(
                              height: 50,
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              decoration: BoxDecoration(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(13),
                                border: Border.all(color: Colors.black12),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    selectedLanguage ?? "Select Language",
                                    style: TextStyle(
                                      color: selectedLanguage == "Select Language"
                                          ? Colors.black54
                                          : Colors.black,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const Icon(Icons.arrow_drop_down, color: Colors.grey),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 15),

                          // Proficiency Dropdown
                          GestureDetector(
                            key: _proficiencyFieldKey,
                            onTap: _toggleProficiencyDropdown,
                            child: Container(
                              height: 50,
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              decoration: BoxDecoration(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(13),
                                border: Border.all(color: Colors.black12),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    selectedProficiency ?? "Select Proficiency",
                                    style: TextStyle(
                                      color: selectedProficiency == "Select Proficiency"
                                          ? Colors.black54
                                          : Colors.black,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const Icon(Icons.arrow_drop_down, color: Colors.grey),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                    const Spacer(),

                    FullWidthButton(
                      title: "Add Language",
                      onTap: isLoading
                          ? null
                          : () {
                        if (selectedLanguage != null &&
                            selectedLanguage != "Select Language" &&
                            selectedProficiency != null &&
                            selectedProficiency != "Select Proficiency") {

                          // Find the selected language ID
                          final selectedLang = languageOptions.firstWhere(
                                (e) => e["name"] == selectedLanguage,
                            orElse: () => {},
                          );

                          // Find the selected proficiency ID
                          final selectedProf = proficiencyOptions.firstWhere(
                                (e) => e["name"] == selectedProficiency,
                            orElse: () => {},
                          );

                          Navigator.pop(context, {
                            "language": selectedLanguage,
                            "language_id": selectedLang["id"],
                            "proficiency": selectedProficiency,
                            "proficiency_id": selectedProf["id"],
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}