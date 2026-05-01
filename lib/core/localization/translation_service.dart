import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Utils/auth_user.dart';

// Import your API service class (adjust the path as needed)
// import '../../services/api_service.dart';

class TranslationService {
  static Map<String, String> _translations = {};
  static String _currentLang = "en";
  static final Set<String> _generatedKeys = {};

  static String get currentLang => _currentLang;

  /// Initialize on app start
  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _currentLang = prefs.getString("app_language") ?? "en";
    await loadFromCache(_currentLang);
    await loadFromApi(_currentLang);
  }

  /// Change language
  static Future<void> setLanguage(String langCode) async {
    _currentLang = langCode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("app_language", langCode);
    await loadFromApi(langCode);
  }

  /// Load from API
  static Future<void> loadFromApi(String langCode) async {
    try {
      // REPLACE THIS WITH YOUR ACTUAL API CALL
      // Use your app's API service class here

      // Example using your API service:
      // final response = await YourApiService.get("languages/lists/$langCode");

      // Temporary example - REPLACE WITH YOUR ACTUAL API
      final response = await _callYourApi(langCode);
      debugPrint("📥 Translation API Response ($langCode) = $response");

      if (response != null && response["status"] == 1) {
        // The API returns translations in the "response" field, not "data"
        final data = Map<String, dynamic>.from(response["response"]);
        _translations = data.map(
              (key, value) => MapEntry(key.toLowerCase(), value.toString()),
        );

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(
          "cached_translations_$langCode",
          jsonEncode(_translations),
        );
        debugPrint("✅ Loaded ${_translations.length} translations from API");
        if (_translations.isNotEmpty) {
          debugPrint("📝 Sample translations: ${_translations.entries.take(5).map((e) => "${e.key}: ${e.value}").join(", ")}");
        }
      }
    } catch (e) {
      debugPrint("❌ Error loading translations from API: $e");
    }
  }

  /// REPLACE THIS METHOD WITH YOUR ACTUAL API CALL
  static Future<Map<String, dynamic>?> _callYourApi(String langCode) async {

    final authUser = AuthUser(); // Your auth class
    return await authUser.callApi(
      method: "GET",
      api: "/all_language_key",
      data: {"originatesoft_lang": langCode},
      requireAuth: false,
    );

  }

  /// Load from cache
  static Future<void> loadFromCache(String langCode) async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString("cached_translations_$langCode");

    if (cached != null) {
      _translations = Map<String, String>.from(jsonDecode(cached));
    }
  }

  /// Translate method
  static String translate(String text, {String? fallback}) {
    final key = text
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'\s+'), '_')
        .replaceAll(RegExp(r'[^a-z0-9_&]'), '')
        .replaceAll(RegExp(r'_+'), '_');

    if (_translations.containsKey(key)) {
      return _translations[key]!;
    }

    // Try finding a key that ends with this key (handles prefixes like dashboard_freelancer_)
    try {
      final match = _translations.keys.firstWhere(
        (k) => k.endsWith("_$key"),
        orElse: () => "",
      );
      if (match.isNotEmpty) {
        return _translations[match]!;
      }
    } catch (_) {}

    if (!_generatedKeys.contains(key)) {
      _generatedKeys.add(key);
      debugPrint("⚠️ Missing Translation Key: '$key' (Text: '$text')");
    }

    return fallback ?? text;
  }

  /// Language Name (Dynamic)
  static String get languageName {
    switch (_currentLang) {
      case "fr":
        return "Français";
      case "ar":
        return "العربية";
      default:
        return "English";
    }
  }

  /// Language Flag (Dynamic)
  static String get languageFlag {
    switch (_currentLang) {
      case "fr":
        return "🇫🇷";
      case "ar":
        return "🇸🇦";
      default:
        return "🇺🇸";
    }
  }
}