# Persian (Farsi) Localization Setup

This document explains the Persian localization setup for the Nom Nom Kitchen app.

## Files Added/Modified

### 1. Persian Locale File
- **File**: `assets/locales/fa.json`
- **Content**: Complete Persian translations for all app strings
- **Language**: فارسی (Persian/Farsi)
- **Country**: Iran (IR)

### 2. Updated Configuration Files

#### AppConstants (`lib/core/constants/app_constants.dart`)
```dart
static const List<Locale> supportedLocales = [
  Locale('en', 'US'),  // English
  Locale('ar', 'SA'),  // Arabic  
  Locale('fa', 'IR'),  // Persian (NEW)
];
```

#### App Localizations (`lib/core/localization/app_localizations.dart`)
```dart
bool isSupported(Locale locale) {
  return ['en', 'ar', 'fa'].contains(locale.languageCode);
}
```

#### Utils (`lib/core/utils/utils.dart`)
- Added Persian to RTL languages list
- Added `isPersian()` utility method
- Added Persian language name: 'فارسی'
- Added Iran flag emoji: 🇮🇷

## How to Use Persian Locale

### 1. System Language Detection
The app automatically detects the device's language. If Persian is set as the system language, the app will use Persian locale.

### 2. Manual Locale Setting (if implemented)
```dart
// To programmatically set Persian locale
MaterialApp(
  locale: Locale('fa', 'IR'),
  // ... other properties
)
```

### 3. Testing Persian Locale
To test the Persian locale:
1. Change your device/emulator language to Persian/Farsi
2. Or modify `AppConstants.defaultLocale` to `Locale('fa', 'IR')`
3. Run the app to see Persian text

## RTL Support

Persian is a right-to-left (RTL) language. The app automatically:
- Switches text direction to RTL
- Mirrors UI elements appropriately  
- Applies proper text alignment
- Uses directional padding/margins

## Persian Translation Keys

All translation keys match the English and Arabic versions:

### Common Translations
- App Title: "نام نام کیچن"
- Loading: "در حال بارگذاری..."
- Success: "موفقیت"
- Error: "خطا"

### Registration Form
- Restaurant Name: "نام رستوران"
- Contact Person: "نام شخص تماس"
- Email Address: "آدرس ایمیل"
- Phone Number: "شماره تلفن"

### Restaurant Types
- Cafe: "کافه"
- Restaurant: "رستوران"
- Food Truck: "غذای متحرک"
- Fast Food: "فست فود"
- Fine Dining: "رستوران لوکس"

### Authentication
- Login: "ورود"
- Username: "نام کاربری"
- Password: "رمز عبور"

## Cultural Considerations

The Persian translations use:
- Formal Persian language appropriate for business applications
- Standard Persian terminology for technical terms
- Cultural adaptations where appropriate

## Testing Checklist

- [ ] Persian text displays correctly
- [ ] RTL layout works properly
- [ ] Form validation messages appear in Persian
- [ ] All UI elements are properly mirrored
- [ ] Text input works correctly in Persian
- [ ] Navigation flows work with RTL layout

## File Structure
```
assets/
  locales/
    en.json     # English
    ar.json     # Arabic
    fa.json     # Persian (NEW)
```

## Maintenance

When adding new strings to the app:
1. Add to `en.json` first
2. Translate and add to `ar.json`
3. Translate and add to `fa.json`
4. Update helper methods in `app_localizations.dart` if needed

## Notes

- Persian uses Persian numerals (۰۱۲۳۴۵۶۷۸۹) in some contexts, but Arabic numerals (0123456789) are also widely accepted
- Date formats may need special consideration for Persian calendar (Jalali)
- Phone number formats for Iran should use +98 country code
- Consider Iranian cultural preferences for UI/UX elements