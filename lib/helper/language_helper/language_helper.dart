import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../service/api_client.dart';
import '../../service/api_url.dart';
import '../../utils/app_const/app_const.dart';
import '../shared_prefe/shared_prefe.dart';

class LanguageHelper {
  /// Changes language locally and syncs preferred_language with backend if user is logged in
  static Future<void> changeLanguage(String langCode) async {
    final isBn = langCode == 'bn';
    final locale = isBn ? const Locale('bn', 'BD') : const Locale('en', 'US');

    // 1. Update GetX active locale
    await Get.updateLocale(locale);

    // 2. Persist in SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('languageCode', isBn ? 'bn' : 'en');
    await prefs.setString('countryCode', isBn ? 'BD' : 'US');

    // 3. Sync with backend /api/v1/users/me/toggle_preferred_language if logged in
    await syncPreferredLanguageWithBackend(isBn ? 'bn' : 'en');
  }

  /// Sends PATCH /api/v1/users/me/toggle_preferred_language with {"preferred_language": "en" | "bn"}
  static Future<void> syncPreferredLanguageWithBackend(String langCode) async {
    try {
      final bearerToken =
          await SharePrefsHelper.getString(AppConstants.bearerToken);
      if (bearerToken.isEmpty) {
        debugPrint(
            "User not logged in; skipping backend preferred language sync.");
        return;
      }

      final preferredLang = langCode == 'bn' ? 'bn' : 'en';
      final body = {
        "preferred_language": preferredLang,
      };

      final response = await ApiClient.patchData(
        ApiUrl.togglePreferredLanguage,
        body,
      );

      debugPrint(
        "====> Sync preferred language [${response.statusCode}]: $body",
      );
    } catch (e) {
      debugPrint("Error syncing preferred language with backend: $e");
    }
  }

  /// Formats a rejection reason string from API to display in current language.
  /// If the API returns bilingual text separated by '/', '\n', or '|' (e.g. 'বাংলা / English'),
  /// it picks the portion matching the current locale.
  static String formatRejectionReason(String? rawReason, {bool? isBn}) {
    final bool isBengali = isBn ?? (Get.locale?.languageCode == 'bn');
    if (rawReason == null || rawReason.trim().isEmpty) {
      return 'The uploaded photo was blurry. Please ensure all details are clearly visible.'.tr;
    }

    final trimmed = rawReason.trim();

    // Check common bilingual delimiters: '/', '\n', '|'
    for (final delimiter in ['/', '\n', '|']) {
      if (trimmed.contains(delimiter)) {
        final parts = trimmed.split(delimiter);
        if (parts.length >= 2) {
          final part1 = parts[0].trim();
          final part2 = parts[1].trim();

          final bool part1HasBangla = RegExp(r'[\u0980-\u09FF]').hasMatch(part1);
          final bool part2HasBangla = RegExp(r'[\u0980-\u09FF]').hasMatch(part2);

          if (part1HasBangla && !part2HasBangla) {
            return isBengali ? part1 : part2;
          } else if (!part1HasBangla && part2HasBangla) {
            return isBengali ? part2 : part1;
          }
        }
      }
    }

    // Check if there is an exact translation in app_translate
    final trVal = trimmed.tr;
    if (trVal != trimmed) {
      return trVal;
    }

    // Fallback translations based on content if only one language is present
    final bool hasBangla = RegExp(r'[\u0980-\u09FF]').hasMatch(trimmed);
    if (hasBangla && !isBengali) {
      if (trimmed.contains('ছবি') || trimmed.contains('ফটো')) {
        return 'National ID photo is not visible or clear. Please upload again.';
      } else if (trimmed.contains('লেখা') || trimmed.contains('নম্বর')) {
        return 'Card name or number cannot be read.';
      }
    } else if (!hasBangla && isBengali) {
      final lower = trimmed.toLowerCase();
      if (lower.contains('photo') || lower.contains('image') || lower.contains('blurry')) {
        return 'জাতীয় পরিচয়পত্রের ছবি দেখা যাচ্ছে না। দয়া করে আবার আপলোড করুন।';
      } else if (lower.contains('name') || lower.contains('number') || lower.contains('read')) {
        return 'কার্ডের নাম বা নম্বর পড়া যাচ্ছে না।';
      }
    }

    return trimmed;
  }
}
