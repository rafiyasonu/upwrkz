import 'package:flutter/material.dart';
import 'package:upwrkz/core/localization/t.dart';
import 'package:upwrkz/core/localization/translation_service.dart';

import '../../main.dart';

class LanguageSelector extends StatelessWidget {
  final bool showAsDialog;

  const LanguageSelector({super.key, this.showAsDialog = false});

  @override
  Widget build(BuildContext context) {
    final languages = [
      {'code': 'en', 'name': 'English', 'flag': '🇺🇸'},
      {'code': 'fr', 'name': 'Français', 'flag': '🇫🇷'},
      {'code': 'ar', 'name': 'العربية', 'flag': '🇸🇦'},
    ];

    if (showAsDialog) {
      return _buildDialog(context, languages);
    }
    return _buildMenu(context, languages);
  }

  Widget _buildMenu(BuildContext context, List<Map<String, String>> languages) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.language),
      onSelected: (String code) async {
        await TranslationService.setLanguage(code);

        // Update app locale
        final newLocale = Locale(code);
        MyApp.setLocale(context, newLocale);

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(t('language_changed'))),
          );
        }
      },
      itemBuilder: (context) => languages.map((lang) {
        return PopupMenuItem(
          value: lang['code'],
          child: Row(
            children: [
              Text(lang['flag']!),
              const SizedBox(width: 12),
              Text(lang['name']!),
              if (TranslationService.currentLang == lang['code'])
                const Spacer(),
              if (TranslationService.currentLang == lang['code'])
                const Icon(Icons.check, size: 18, color: Colors.green),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDialog(BuildContext context, List<Map<String, String>> languages) {
    return AlertDialog(
      title: Text(t('select_language')),
      content: SizedBox(
        width: double.minPositive,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: languages.map((lang) {
            return ListTile(
              leading: Text(lang['flag']!),
              title: Text(lang['name']!),
              trailing: TranslationService.currentLang == lang['code']
                  ? const Icon(Icons.check, color: Colors.green)
                  : null,
              onTap: () async {
                await TranslationService.setLanguage(lang['code']!);
                final newLocale = Locale(lang['code']!);
                MyApp.setLocale(context, newLocale);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(t('language_changed'))),
                  );
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }
}