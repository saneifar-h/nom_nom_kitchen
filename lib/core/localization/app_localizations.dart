import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:developer' as developer;

class AppLocalizations {
  final Locale locale;
  late Map<String, dynamic> _localizedStrings;
  
  // Static cache for loaded localization strings
  static final Map<String, Map<String, dynamic>> _localizationCache = {};

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  Future<bool> load() async {
    try {
      final languageCode = locale.languageCode;
      
      // Check cache first
      if (_localizationCache.containsKey(languageCode)) {
        _localizedStrings = _localizationCache[languageCode]!;
        developer.log(
          'Loaded localization from cache for: $languageCode',
          name: 'AppLocalizations.load',
        );
        return true;
      }
      
      final assetPath = 'assets/locales/$languageCode.json';
      developer.log(
        'Loading localization from: $assetPath',
        name: 'AppLocalizations.load',
      );
      
      String jsonString = await rootBundle.loadString(assetPath);
      Map<String, dynamic> jsonMap = json.decode(jsonString);
      
      _localizedStrings = jsonMap;
      
      // Cache the loaded strings
      _localizationCache[languageCode] = jsonMap;
      
      developer.log(
        'Loaded ${_localizedStrings.length} top-level keys for: $languageCode',
        name: 'AppLocalizations.load',
      );
      developer.log(
        'Top-level keys: ${_localizedStrings.keys.join(", ")}',
        name: 'AppLocalizations.load',
      );
      
      // Log image_picker if it exists
      if (_localizedStrings.containsKey('registration')) {
        final registration = _localizedStrings['registration'];
        if (registration is Map && registration.containsKey('image_picker')) {
          final imagePicker = registration['image_picker'];
          developer.log(
            'registration.image_picker keys: ${(imagePicker as Map).keys.join(", ")}',
            name: 'AppLocalizations.load',
          );
        }
      }
      
      return true;
    } catch (e, stackTrace) {
      developer.log(
        'Error loading localization: $e\n$stackTrace',
        name: 'AppLocalizations.load',
        level: 1000,
      );
      rethrow;
    }
  }

  String translate(String key) {
    final value = _getNestedValue(_localizedStrings, key);
    if (value == null) {
      developer.log(
        'Missing translation key: $key',
        name: 'AppLocalizations',
        level: 900, // WARNING level
      );
    }
    return value ?? key;
  }

  String? _getNestedValue(Map<String, dynamic> map, String key) {
    List<String> keys = key.split('.');
    dynamic value = map;

    for (String k in keys) {
      if (value is Map<String, dynamic> && value.containsKey(k)) {
        value = value[k];
      } else {
        developer.log(
          'Key path not found: $key (stopped at: $k in ${keys.join(".")})',
          name: 'AppLocalizations.NestedValue',
          level: 900,
        );
        return null;
      }
    }

    if (value is String) {
      return value;
    } else {
      developer.log(
        'Key exists but not a string: $key = ${value.runtimeType}',
        name: 'AppLocalizations.NestedValue',
        level: 900,
      );
      return null;
    }
  }

  // Helper methods for common translations
  String get appTitle => translate('app_title');

  // Registration translations
  String get registrationTitle => translate('registration.title');
  String registrationTitleWithStep(int step) => translate(
    'registration.title_with_step',
  ).replaceAll('{step}', step.toString());

  // Registration page titles
  String get registrationBasicInformation =>
      translate('registration.page_titles.basic_information');
  String get registrationContactDetails =>
      translate('registration.page_titles.contact_details');
  String get registrationPicturesOptional =>
      translate('registration.page_titles.pictures_optional');
  String get registrationAccountSetup =>
      translate('registration.page_titles.account_setup');
  String get registrationLocation =>
      translate('registration.page_titles.location');
  String get registrationTermsConditions =>
      translate('registration.page_titles.terms_conditions');

  // Registration section titles
  String get tellUsAboutRestaurant =>
      translate('registration.section_titles.tell_us_about_restaurant');

  String get restaurantName => translate('registration.restaurant_name');
  String get restaurantNameHint =>
      translate('registration.restaurant_name_hint');
  String get contactPersonName => translate('registration.contact_person_name');
  String get contactPersonNameHint =>
      translate('registration.contact_person_name_hint');
  String get contactFirstName => translate('registration.contact_first_name');
  String get contactFirstNameHint =>
      translate('registration.contact_first_name_hint');
  String get contactLastName => translate('registration.contact_last_name');
  String get contactLastNameHint =>
      translate('registration.contact_last_name_hint');
  String get emailAddress => translate('registration.email_address');
  String get emailAddressHint => translate('registration.email_address_hint');
  String get phoneNumber => translate('registration.phone_number');
  String get phoneNumberHint => translate('registration.phone_number_hint');
  String get restaurantAddress => translate('registration.restaurant_address');
  String get restaurantAddressHint =>
      translate('registration.restaurant_address_hint');
  String get restaurantType => translate('registration.restaurant_type');
  String get restaurantTypeHint =>
      translate('registration.restaurant_type_hint');
  String get agreeTerms => translate('registration.agree_terms');
  String get submitRegistration =>
      translate('registration.submit_registration');
  String get registrationSuccessTitle =>
      translate('registration.success_title');
  String get registrationSuccessMessage =>
      translate('registration.success_message');
  String registrationId(String id) =>
      translate('registration.registration_id').replaceAll('{id}', id);
  String get unknownError => translate('registration.errors.unknown_error');
  
  // Registration page translations
  String get registrationRestaurantPhotos => translate('registration.pages.restaurant_photos');
  String get registrationCreateAccount => translate('registration.pages.create_account');
  String get registrationRestaurantLocation => translate('registration.pages.restaurant_location');
  String get registrationTermsAndConditions => translate('registration.pages.terms_and_conditions');
  String get registrationUsername => translate('registration.pages.username');
  String get registrationUsernameHint => translate('registration.pages.username_hint');
  String get registrationPassword => translate('registration.pages.password');
  String get registrationPasswordHint => translate('registration.pages.password_hint');
  String get registrationConfirmPassword => translate('registration.pages.confirm_password');
  String get registrationConfirmPasswordHint => translate('registration.pages.confirm_password_hint');
  String get registrationLocationDescription => translate('registration.pages.location_description');
  String get registrationReviewTerms => translate('registration.pages.review_terms');
  String get registrationPasswordsDoNotMatch => translate('registration.pages.passwords_do_not_match');
  String get registrationPhotosDescription => translate('registration.pages.photos_description');
  String get registrationOptionalStepTitle => translate('registration.pages.optional_step_title');
  String get registrationOptionalStepMessage => translate('registration.pages.optional_step_message');
  String get registrationSelectedLocation => translate('registration.pages.selected_location');
  String get registrationTermsAndConditionsDescription => translate('registration.pages.terms_and_conditions_description');
  String get registrationReadFullTerms => translate('registration.pages.read_full_terms');
  String get registrationAgreeToTerms => translate('registration.pages.agree_to_terms');
  String get registrationDemoModeTitle => translate('registration.pages.demo_mode_title');
  String get registrationDemoModeMessage => translate('registration.pages.demo_mode_message');

  // Authentication translations
  String get loginTitle => translate('authentication.login_title');
  String get username => translate('authentication.username');
  String get usernameHint => translate('authentication.username_hint');
  String get password => translate('authentication.password');
  String get passwordHint => translate('authentication.password_hint');
  String get loginButton => translate('authentication.login_button');
  String get forgotPassword => translate('authentication.forgot_password');
  String get authLoginSuccessful => translate('authentication.messages.login_successful');
  String get authUnknownErrorOccurred => translate('authentication.messages.unknown_error_occurred');
  String get authInvalidInput => translate('authentication.messages.invalid_input');
  String get authDemoModeActive => translate('authentication.messages.demo_mode_active');
  String get authDemoModeInstructions => translate('authentication.messages.demo_mode_instructions');
  String get authAppSubtitle => translate('authentication.messages.app_subtitle');

  // Common translations
  String get loading => translate('common.loading');
  String get error => translate('common.error');
  String get success => translate('common.success');
  String get cancel => translate('common.cancel');
  String get ok => translate('common.ok');
  String get retry => translate('common.retry');
  String get save => translate('common.save');
  String get delete => translate('common.delete');
  String get edit => translate('common.edit');
  String get back => translate('common.back');
  String get next => translate('common.next');
  String get settings => translate('common.settings');
  String get languageSettings => translate('common.language_settings');
  String get languageDescription => translate('common.language_description');
  String get languageChanged => translate('common.language_changed');

  // Contact Verification (replacing phone verification)
  String get contactVerificationTitle =>
      translate('contact_verification.title');
  String get contactVerificationSubtitle =>
      translate('contact_verification.subtitle');
  String get contactPhoneNumber =>
      translate('contact_verification.phone_number');
  String get contactPhoneHint =>
      translate('contact_verification.phone_hint');
  String get contactEmailAddress =>
      translate('contact_verification.email_address');
  String get contactEmailHint =>
      translate('contact_verification.email_hint');
  String get contactSendCode => translate('contact_verification.send_code');
  String get contactVerifyCode => translate('contact_verification.verify_code');
  String get contactResendCode => translate('contact_verification.resend_code');
  String get contactCodeSent => translate('contact_verification.code_sent');
  String get contactCodeVerified =>
      translate('contact_verification.code_verified');
  String get contactInvalidPhone =>
      translate('contact_verification.invalid_phone');
  String get contactInvalidEmail =>
      translate('contact_verification.invalid_email');
  String get contactInvalidOtp => translate('contact_verification.invalid_otp');
  String get contactVerificationFailed =>
      translate('contact_verification.verification_failed');
  String get contactVerifyPhoneNumber =>
      translate('contact_verification.verify_phone_number');
  String get contactVerifyEmailAddress =>
      translate('contact_verification.verify_email_address');
  String get contactVerificationCode =>
      translate('contact_verification.verification_code');
  String get contactEmailVerificationCode =>
      translate('contact_verification.email_verification_code');
  String get contactVerifyEmailCode =>
      translate('contact_verification.verify_email_code');
  String get contactCompleteTitle =>
      translate('contact_verification.complete_title');
  String get contactCompleteMessage =>
      translate('contact_verification.complete_message');
  String get contactCheckingStatus =>
      translate('contact_verification.checking_status');
  String get contactSendEmailCode =>
      translate('contact_verification.send_email_code');
  String get contactResendEmailCode =>
      translate('contact_verification.resend_email_code');
  String get contactVerificationComplete =>
      translate('contact_verification.complete_title');
  String get contactVerificationSuccessMessage =>
      translate('contact_verification.complete_message');
  String get contactCheckingRegistrationStatus =>
      translate('contact_verification.checking_status');
  String get contactEnterVerificationCodeSent =>
      translate('contact_verification.enter_verification_code_sent');
  String get contactEnterEmailVerificationCodeSent =>
      translate('contact_verification.enter_email_verification_code_sent');
  String get contactEnterCode =>
      translate('contact_verification.enter_code');
  String get contactNextVerifyEmail =>
      translate('contact_verification.next_verify_email');
  String get contactSending =>
      translate('contact_verification.sending');
  String get contactVerifying =>
      translate('contact_verification.verifying');
  String get contactLoading =>
      translate('contact_verification.loading');
  String get contactChangePhoneNumber =>
      translate('contact_verification.change_phone_number');
  String get contactChangeEmailAddress =>
      translate('contact_verification.change_email_address');
  String get welcomeBack => translate('phone_verification.welcome_back');
  String get newUserWelcome => translate('phone_verification.new_user_welcome');
  String get completeRegistration =>
      translate('phone_verification.complete_registration');
  String get accountSuspended =>
      translate('phone_verification.account_suspended');
  String get continueRegistration =>
      translate('phone_verification.continue_registration');
  String get continueToLogin =>
      translate('phone_verification.continue_to_login');
  String get contactCompleteProfile =>
      translate('phone_verification.complete_profile');

  // Contact Verification Success Messages
  String get otpSentSuccessfully =>
      translate('contact_verification.otp_sent_successfully');
  String get phoneVerifiedSuccessfully =>
      translate('contact_verification.phone_verified_successfully');
  String get newOtpSentSuccessfully =>
      translate('contact_verification.new_otp_sent_successfully');
  String get emailVerifiedSuccessfully =>
      translate('contact_verification.email_verified_successfully');
  String get newVerificationCodeSent =>
      translate('contact_verification.new_verification_code_sent');
  String get welcomeBackLoginSuccessful =>
      translate('contact_verification.welcome_back_login_successful');
  String get verificationCodeSentToEmail =>
      translate('contact_verification.verification_code_sent_to_email');

  /// Translates success messages from presenter to localized strings
  String translateSuccessMessage(String message) {
    final messageMap = {
      'OTP sent successfully': otpSentSuccessfully,
      'Phone verified successfully': phoneVerifiedSuccessfully,
      'New OTP sent successfully': newOtpSentSuccessfully,
      'Email verified successfully': emailVerifiedSuccessfully,
      'New verification code sent to your email': newVerificationCodeSent,
      'Welcome back! Login successful.': welcomeBackLoginSuccessful,
      'Verification code sent to your email': verificationCodeSentToEmail,
    };
    return messageMap[message] ?? message;
  }

  // Restaurant types
  String getRestaurantType(String type) =>
      translate('registration.restaurant_types.$type');

  // Validation messages
  String getValidationMessage(String key) =>
      translate('registration.validation.$key');
  String getAuthValidationMessage(String key) =>
      translate('authentication.validation.$key');
  String get contactFirstNameRequired =>
      translate('registration.validation.contact_first_name_required');
  String get contactLastNameRequired =>
      translate('registration.validation.contact_last_name_required');
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'ar', 'fa'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    AppLocalizations localizations = AppLocalizations(locale);
    await localizations.load();
    return localizations;
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) {
    return false;
  }
}
