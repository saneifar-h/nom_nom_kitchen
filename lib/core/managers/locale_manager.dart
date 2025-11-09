import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/app_constants.dart';

class LocaleManager extends ChangeNotifier {
  static final LocaleManager _instance = LocaleManager._internal();
  factory LocaleManager() => _instance;
  LocaleManager._internal();

  Locale _currentLocale = AppConstants.defaultLocale;
  Locale get currentLocale => _currentLocale;

  // Set locale and persist to storage
  void setLocale(Locale locale) {
    if (_currentLocale != locale) {
      _currentLocale = locale;
      _persistLocale(locale);
      notifyListeners();
    }
  }

  // Load saved locale from storage (you can implement SharedPreferences later)
  Future<void> loadSavedLocale() async {
    try {
      // For now, use system locale as fallback
      // In future, you can load from SharedPreferences
      final systemLocale = _getSystemLocale();
      if (AppConstants.supportedLocales.contains(systemLocale)) {
        _currentLocale = systemLocale;
      }
    } catch (e) {
      // Use default locale if loading fails
      _currentLocale = AppConstants.defaultLocale;
    }
    notifyListeners();
  }

  // Get system locale
  Locale _getSystemLocale() {
    final systemLocales = WidgetsBinding.instance.platformDispatcher.locales;
    for (final systemLocale in systemLocales) {
      for (final supportedLocale in AppConstants.supportedLocales) {
        if (systemLocale.languageCode == supportedLocale.languageCode) {
          return supportedLocale;
        }
      }
    }
    return AppConstants.defaultLocale;
  }

  // Persist locale to storage (implement SharedPreferences later)
  void _persistLocale(Locale locale) {
    // TODO: Implement SharedPreferences to save locale
    // SharedPreferences.getInstance().then((prefs) {
    //   prefs.setString(AppConstants.localeKey, '${locale.languageCode}_${locale.countryCode}');
    // });
  }

  // Get text direction for current locale
  TextDirection get textDirection {
    const rtlLanguages = ['ar', 'he', 'fa', 'ur'];
    return rtlLanguages.contains(_currentLocale.languageCode)
        ? TextDirection.rtl
        : TextDirection.ltr;
  }

  // Check if current locale is RTL
  bool get isRTL => textDirection == TextDirection.rtl;

  // Get localized app name
  String get localizedAppName {
    switch (_currentLocale.languageCode) {
      case 'ar':
        return 'نوم نوم كيتشن';
      case 'fa':
        return 'نام نام کیچن';
      default:
        return 'Nom Nom Kitchen';
    }
  }
}
