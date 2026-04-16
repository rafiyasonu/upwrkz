import 'package:flutter/material.dart';

import '../../../../core/localization/t.dart';
import '../../../../core/localization/translation_service.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../../main.dart';

class Settings extends StatefulWidget {
  const Settings({super.key});

  @override
  State<Settings> createState() => _SettingsState();
}

class _SettingsState extends State<Settings> {
  int selectedIndex = 0; // Profile tab active by default
  final navItems = buildNavItems();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  String _selectedLanguage = TranslationService.currentLang;

  final List<Map<String, dynamic>> _languages = [
    {'code': 'en', 'name': 'English', 'flag': '🇺🇸'},
    {'code': 'fr', 'name': 'Français', 'flag': '🇫🇷'},
    {'code': 'ar', 'name': 'العربية', 'flag': '🇸🇦'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF6F4F1), // Light green background
      drawer: const Sidebar(), // Light green background
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: const Color(0xFFF6F4F1),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          t('settings', fallback: "Settings"),
          style: const TextStyle(color: Colors.black87, fontSize: 20, fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ============================================================
                // ====================== LANGUAGE SELECTION ==================
                // ============================================================
                _languageSelectionCard(),

                const SizedBox(height: 80),

                // ============================================================
                // ====================== ALL CARDS COMMENTED OUT =============
                // ============================================================
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================= LANGUAGE SELECTION CARD ===================
  Widget _languageSelectionCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.language, color: Colors.green, size: 24),
              const SizedBox(width: 10),
              Text(
                t('select_language', fallback: "Select Language"),
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const Divider(height: 20, color: Colors.black12),
          const SizedBox(height: 5),
          ..._languages.map((language) => _languageTile(language)),
        ],
      ),
    );
  }

  // ================= LANGUAGE TILE WITH RADIO BUTTON ===================
// ================= LANGUAGE TILE WITH RADIO BUTTON ===================
  Widget _languageTile(Map<String, dynamic> language) {
    final isSelected = _selectedLanguage == language['code'];

    return RadioListTile<String>(
      value: language['code'],
      groupValue: _selectedLanguage,
      onChanged: (value) async {
        if (value != null) {
          setState(() {
            _selectedLanguage = value;
          });

          // Update language in TranslationService
          await TranslationService.setLanguage(value);

          // Update app locale
          final newLocale = Locale(value);
          MyApp.setLocale(context, newLocale);

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: Colors.green,
                content: Text(
                  t('language_changed', fallback: "Language changed to ${language['name']}"),
                ),
                duration: const Duration(seconds: 2),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        }
      },
      activeColor: Colors.green,
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.trailing,
      title: Row(
        children: [
          Text(
            language['flag'],
            style: const TextStyle(fontSize: 20),
          ),
          const SizedBox(width: 12),
          Text(
            language['name'],
            style: TextStyle(
              fontSize: 16,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              color: isSelected ? Colors.green : Colors.black87,
            ),
          ),
        ],
      ),
      selected: isSelected,
      selectedTileColor: Colors.green.withOpacity(0.05),
      visualDensity: VisualDensity.compact, // This reduces the height
      dense: true, // This makes the tile more compact
    );
  }
}