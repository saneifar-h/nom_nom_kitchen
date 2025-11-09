import '../../features/contact_verification/data/models/contact_verification_models.dart';

/// Static data for supported country codes
class CountryCodes {
  static const List<CountryCode> supportedCountries = [
    // North America
    CountryCode(
      code: 'US',
      dialCode: '+1',
      name: 'United States',
      flag: '🇺🇸',
    ),
    CountryCode(code: 'CA', dialCode: '+1', name: 'Canada', flag: '🇨🇦'),

    // Middle East
    CountryCode(
      code: 'SA',
      dialCode: '+966',
      name: 'Saudi Arabia',
      flag: '🇸🇦',
    ),
    CountryCode(
      code: 'AE',
      dialCode: '+971',
      name: 'United Arab Emirates',
      flag: '🇦🇪',
    ),
    CountryCode(code: 'QA', dialCode: '+974', name: 'Qatar', flag: '🇶🇦'),
    CountryCode(code: 'KW', dialCode: '+965', name: 'Kuwait', flag: '🇰🇼'),
    CountryCode(code: 'BH', dialCode: '+973', name: 'Bahrain', flag: '🇧🇭'),
    CountryCode(code: 'OM', dialCode: '+968', name: 'Oman', flag: '🇴🇲'),
    CountryCode(code: 'JO', dialCode: '+962', name: 'Jordan', flag: '🇯🇴'),
    CountryCode(code: 'LB', dialCode: '+961', name: 'Lebanon', flag: '🇱🇧'),
    CountryCode(code: 'IQ', dialCode: '+964', name: 'Iraq', flag: '🇮🇶'),
    CountryCode(code: 'IR', dialCode: '+98', name: 'Iran', flag: '🇮🇷'),

    // Europe
    CountryCode(
      code: 'GB',
      dialCode: '+44',
      name: 'United Kingdom',
      flag: '🇬🇧',
    ),
    CountryCode(code: 'DE', dialCode: '+49', name: 'Germany', flag: '🇩🇪'),
    CountryCode(code: 'FR', dialCode: '+33', name: 'France', flag: '🇫🇷'),
    CountryCode(code: 'IT', dialCode: '+39', name: 'Italy', flag: '🇮🇹'),
    CountryCode(code: 'ES', dialCode: '+34', name: 'Spain', flag: '🇪🇸'),
    CountryCode(code: 'NL', dialCode: '+31', name: 'Netherlands', flag: '🇳🇱'),

    // Asia
    CountryCode(code: 'IN', dialCode: '+91', name: 'India', flag: '🇮🇳'),
    CountryCode(code: 'CN', dialCode: '+86', name: 'China', flag: '🇨🇳'),
    CountryCode(code: 'JP', dialCode: '+81', name: 'Japan', flag: '🇯🇵'),
    CountryCode(code: 'KR', dialCode: '+82', name: 'South Korea', flag: '🇰🇷'),
    CountryCode(code: 'SG', dialCode: '+65', name: 'Singapore', flag: '🇸🇬'),
    CountryCode(code: 'MY', dialCode: '+60', name: 'Malaysia', flag: '🇲🇾'),
    CountryCode(code: 'TH', dialCode: '+66', name: 'Thailand', flag: '🇹🇭'),
    CountryCode(code: 'PH', dialCode: '+63', name: 'Philippines', flag: '🇵🇭'),

    // Africa
    CountryCode(code: 'EG', dialCode: '+20', name: 'Egypt', flag: '🇪🇬'),
    CountryCode(
      code: 'ZA',
      dialCode: '+27',
      name: 'South Africa',
      flag: '🇿🇦',
    ),
    CountryCode(code: 'NG', dialCode: '+234', name: 'Nigeria', flag: '🇳🇬'),

    // Oceania
    CountryCode(code: 'AU', dialCode: '+61', name: 'Australia', flag: '🇦🇺'),
    CountryCode(code: 'NZ', dialCode: '+64', name: 'New Zealand', flag: '🇳🇿'),
  ];

  /// Gets country code by country code (e.g., 'US', 'SA')
  static CountryCode? getByCode(String code) {
    try {
      return supportedCountries.firstWhere(
        (country) => country.code.toLowerCase() == code.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }

  /// Gets country code by dial code (e.g., '+1', '+966')
  static CountryCode? getByDialCode(String dialCode) {
    try {
      return supportedCountries.firstWhere(
        (country) => country.dialCode == dialCode,
      );
    } catch (e) {
      return null;
    }
  }

  /// Gets default country based on common usage
  static CountryCode getDefaultCountry() {
    return supportedCountries.first; // US by default
  }

  /// Searches countries by name
  static List<CountryCode> searchByName(String query) {
    if (query.isEmpty) return supportedCountries;

    return supportedCountries
        .where(
          (country) => country.name.toLowerCase().contains(query.toLowerCase()),
        )
        .toList();
  }
}
