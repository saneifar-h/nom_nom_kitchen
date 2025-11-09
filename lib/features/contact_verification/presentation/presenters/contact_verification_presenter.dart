import 'package:flutter/foundation.dart';
import '../../domain/services/contact_verification_service.dart';
import '../../data/models/contact_verification_models.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/navigation/navigation_service.dart';

/// MVP Presenter for handling contact verification workflow
///
/// This presenter manages the complete dual contact verification flow including:
/// - Phone number validation and OTP verification
/// - Email address validation and OTP verification
/// - User registration status checking after both verifications
/// - Navigation decisions based on user status
/// - State management for UI updates
///
/// Uses Clean Architecture pattern with proper separation of concerns
class ContactVerificationPresenter extends ChangeNotifier {
  final ContactVerificationService _contactVerificationService;

  ContactVerificationPresenter()
    : _contactVerificationService = getIt<ContactVerificationService>();

  // === State Management ===
  /// Current verification workflow state
  ContactVerificationState _state = ContactVerificationState.initial;

  /// Error message to display to user
  String? _errorMessage;

  /// Success message to display to user
  String? _successMessage;

  /// Indicates if operation is in progress (for loading states)
  bool _isLoading = false;

  // === Phone Verification Data ===
  /// Currently selected country code
  CountryCode _selectedCountryCode = const CountryCode(
    code: 'US',
    dialCode: '+1',
    name: 'United States',
    flag: '🇺🇸',
  );

  /// Current verification session ID
  String? _verificationId;

  /// Timeout in seconds before allowing resend
  int _resendTimeoutSeconds = 60;

  /// Current phone number being verified
  String? _currentPhoneNumber;

  // === Email Verification Data ===
  /// Current email being verified
  String? _currentEmail;

  /// Email verification session ID
  String? _emailVerificationId;

  // === Verification Tokens ===
  /// Token from successful phone verification
  String? _phoneVerificationToken;

  /// Token from successful email verification
  String? _emailVerificationToken;

  // === Getters ===
  ContactVerificationState get state => _state;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  bool get isLoading => _isLoading;
  CountryCode get selectedCountryCode => _selectedCountryCode;
  int get resendTimeoutSeconds => _resendTimeoutSeconds;
  String? get currentPhoneNumber => _currentPhoneNumber;
  String? get currentEmail => _currentEmail;

  // === Country Code Selection ===
  void updateCountryCode(CountryCode countryCode) {
    _selectedCountryCode = countryCode;
    notifyListeners();
  }

  // === Phone Verification Methods ===

  /// Sends OTP to the provided phone number
  ///
  /// Validates the phone number format before sending OTP.
  /// Updates state to reflect sending progress and result.
  ///
  /// Returns true if OTP was sent successfully, false otherwise.
  Future<bool> sendOtp(String phoneNumber) async {
    _clearMessages();
    _currentPhoneNumber = phoneNumber;
    _setState(ContactVerificationState.sendingOtp);

    try {
      final response = await _contactVerificationService.sendOtp(
        phoneNumber: phoneNumber.trim(),
        countryCode: _selectedCountryCode.dialCode,
      );

      if (response.success) {
        _verificationId = response.verificationId;
        _resendTimeoutSeconds = response.resendTimeoutSeconds ?? 60;
        _setState(ContactVerificationState.otpSent);
        _setSuccessMessage(response.message ?? 'OTP sent successfully');
        return true;
      } else {
        _setErrorMessage(response.message ?? 'Failed to send OTP');
        _setState(ContactVerificationState.initial);
        return false;
      }
    } catch (e, stackTrace) {
      debugPrint('Error sending OTP: $e');
      debugPrint('Stack trace: $stackTrace');
      _setErrorMessage('Network error occurred. Please try again.');
      _setState(ContactVerificationState.initial);
      return false;
    }
  }

  /// Verifies the OTP code entered by user
  ///
  /// Checks the provided OTP against the verification session.
  /// On success, transitions to email verification step.
  /// On failure, remains in OTP verification state for retry.
  ///
  /// Returns true if OTP was verified successfully, false otherwise.
  Future<bool> verifyOtp(String otpCode) async {
    if (_verificationId == null) {
      _setErrorMessage(
        'No verification session found. Please request a new code.',
      );
      return false;
    }

    _clearMessages();
    _setState(ContactVerificationState.verifyingOtp);

    try {
      final response = await _contactVerificationService.verifyOtp(
        phoneNumber: _currentPhoneNumber!,
        countryCode: _selectedCountryCode.dialCode,
        otpCode: otpCode.trim(),
        verificationId: _verificationId!,
      );

      if (response.success) {
        _phoneVerificationToken = response.verificationToken;
        _setState(ContactVerificationState.phoneVerified);
        _setSuccessMessage(response.message ?? 'Phone verified successfully');

        // Automatically transition to email verification
        _setState(ContactVerificationState.emailInputRequired);
        return true;
      } else {
        _setErrorMessage(response.message ?? 'Invalid OTP code');
        // Stay in OTP verification state for retry
        _setState(ContactVerificationState.otpSent);
        return false;
      }
    } catch (e, stackTrace) {
      debugPrint('Error verifying OTP: $e');
      debugPrint('Stack trace: $stackTrace');
      _setErrorMessage('Network error occurred. Please try again.');
      _setState(ContactVerificationState.otpSent);
      return false;
    }
  }

  /// Requests a new OTP to be sent (resend functionality)
  ///
  /// Can be called when user doesn't receive the initial OTP.
  /// Generates a new verification session.
  ///
  /// Returns true if new OTP was sent successfully, false otherwise.
  Future<bool> resendOtp() async {
    if (_currentPhoneNumber == null) {
      _setErrorMessage(
        'No phone number found. Please start verification again.',
      );
      return false;
    }

    _clearMessages();
    // Keep state as otpSent while loading, don't change to sendingOtp
    // This ensures the user stays on the OTP input screen

    try {
      final response = await _contactVerificationService.resendOtp(
        phoneNumber: _currentPhoneNumber!,
        countryCode: _selectedCountryCode.dialCode,
      );

      if (response.success) {
        _verificationId = response.verificationId;
        _resendTimeoutSeconds = response.resendTimeoutSeconds ?? 60;
        _setState(ContactVerificationState.otpSent);
        _setSuccessMessage(response.message ?? 'New OTP sent successfully');
        return true;
      } else {
        _setErrorMessage(response.message ?? 'Failed to resend OTP');
        _setState(ContactVerificationState.otpSent);
        return false;
      }
    } catch (e) {
      _setErrorMessage('Network error occurred. Please try again.');
      _setState(ContactVerificationState.otpSent);
      return false;
    }
  }

  /// Validates phone number format
  ///
  /// Checks if the provided phone number is valid for the selected country.
  /// Used for real-time validation in the UI.
  ///
  /// Returns validation result with success/failure and message.
  Future<PhoneValidationResponse> validatePhone(String phoneNumber) async {
    try {
      final response = await _contactVerificationService.validatePhoneNumber(
        phoneNumber: phoneNumber.trim(),
        countryCode: _selectedCountryCode.dialCode,
      );
      return response;
    } catch (e) {
      return PhoneValidationResponse.invalid(
        message: 'Validation error occurred',
      );
    }
  }

  // === Email Verification Methods ===

  /// Sends OTP to the provided email address
  ///
  /// Validates the email format before sending OTP.
  /// Updates state to reflect sending progress and result.
  ///
  /// Returns true if OTP was sent successfully, false otherwise.
  Future<bool> sendEmailOtp(String email) async {
    _clearMessages();
    _currentEmail = email;
    _setState(ContactVerificationState.sendingEmailOtp);

    try {
      // Validate email format first
      final isValid = await _contactVerificationService.validateEmailAddress(
        email: email.trim(),
      );

      if (!isValid) {
        _setErrorMessage('Please enter a valid email address');
        _setState(ContactVerificationState.emailInputRequired);
        return false;
      }

      final response = await _contactVerificationService.sendEmailOtp(
        email: email.trim(),
      );

      if (response.success) {
        _emailVerificationId = response.verificationId;
        _setState(ContactVerificationState.emailOtpSent);
        _setSuccessMessage(
          response.message ?? 'Verification code sent to your email',
        );
        return true;
      } else {
        _setErrorMessage(
          response.message ?? 'Failed to send verification code',
        );
        _setState(ContactVerificationState.emailInputRequired);
        return false;
      }
    } catch (e, stackTrace) {
      debugPrint('Error sending email OTP: $e');
      debugPrint('Stack trace: $stackTrace');
      _setErrorMessage('Network error occurred. Please try again.');
      _setState(ContactVerificationState.emailInputRequired);
      return false;
    }
  }

  /// Verifies the email OTP code entered by user
  ///
  /// Checks the provided OTP against the email verification session.
  /// On success, transitions to checking registration status with both verifications.
  /// On failure, remains in email OTP verification state for retry.
  ///
  /// Returns true if email OTP was verified successfully, false otherwise.
  Future<bool> verifyEmailOtp(String otpCode) async {
    if (_emailVerificationId == null) {
      _setErrorMessage(
        'No email verification session found. Please request a new code.',
      );
      return false;
    }

    _clearMessages();
    _setState(ContactVerificationState.verifyingEmailOtp);

    try {
      final response = await _contactVerificationService.verifyEmailOtp(
        email: _currentEmail!,
        otpCode: otpCode.trim(),
        verificationId: _emailVerificationId!,
      );

      if (response.success) {
        _emailVerificationToken = response.verificationToken;
        _setState(ContactVerificationState.emailVerified);
        _setSuccessMessage(response.message ?? 'Email verified successfully');

        // Both phone and email verified - check registration status
        await _checkRegistrationStatusBoth();
        return true;
      } else {
        _setErrorMessage(response.message ?? 'Invalid verification code');
        _setState(ContactVerificationState.emailOtpSent);
        return false;
      }
    } catch (e, stackTrace) {
      debugPrint('Error verifying email OTP: $e');
      debugPrint('Stack trace: $stackTrace');
      _setErrorMessage('Network error occurred. Please try again.');
      _setState(ContactVerificationState.emailOtpSent);
      return false;
    }
  }

  /// Requests a new email OTP to be sent (resend functionality)
  ///
  /// Can be called when user doesn't receive the initial email OTP.
  ///
  /// Returns true if new OTP was sent successfully, false otherwise.
  Future<bool> resendEmailOtp() async {
    if (_currentEmail == null) {
      _setErrorMessage('No email found. Please enter email again.');
      return false;
    }

    _clearMessages();
    // Keep state as emailOtpSent while loading, don't change to sendingEmailOtp
    // This ensures the user stays on the email OTP input screen

    try {
      final response = await _contactVerificationService.resendEmailOtp(
        email: _currentEmail!,
      );

      if (response.success) {
        _emailVerificationId = response.verificationId;
        _setSuccessMessage(response.message ?? 'New verification code sent to your email');
        return true;
      } else {
        _setErrorMessage(response.message ?? 'Failed to resend verification code');
        return false;
      }
    } catch (e) {
      _setErrorMessage('Network error occurred. Please try again.');
      return false;
    }
  }

  /// Checks user registration status after both verifications complete
  ///
  /// Uses both phone and email verification tokens to check if user is already registered.
  /// Navigates to appropriate screen based on registration status.
  Future<void> _checkRegistrationStatusBoth() async {
    if (_phoneVerificationToken == null || _emailVerificationToken == null) {
      _setErrorMessage(
        'Verification incomplete. Please complete both phone and email verification.',
      );
      return;
    }

    _setState(ContactVerificationState.checkingRegistration);

    try {
      final response = await _contactVerificationService
          .checkRegistrationStatus(
            phoneNumber: _currentPhoneNumber!,
            countryCode: _selectedCountryCode.dialCode,
            email: _currentEmail!,
            phoneVerificationToken: _phoneVerificationToken!,
            emailVerificationToken: _emailVerificationToken!,
          );

      if (response.success) {
        _setState(ContactVerificationState.bothVerified);
        await _navigateBasedOnRegistrationStatus(response);
      } else {
        _setErrorMessage(
          response.message ?? 'Failed to check registration status',
        );
        _setState(ContactVerificationState.emailVerified);
      }
    } catch (e) {
      _setErrorMessage('Network error occurred. Please try again.');
      _setState(ContactVerificationState.emailVerified);
    }
  }

  /// Navigates to appropriate screen based on user registration status
  Future<void> _navigateBasedOnRegistrationStatus(
    RegistrationStatusResponse response,
  ) async {
    final navigationService = getIt<NavigationService>();

    switch (response.userStatus) {
      case UserRegistrationStatus.newUser:
        // User is not registered - go to registration
        await navigationService.navigateToRegistration();
        break;
      case UserRegistrationStatus.existingUser:
        // User exists and is active - go to main app (placeholder navigation)
        _setSuccessMessage('Welcome back! Login successful.');
        break;
      case UserRegistrationStatus.incompleteRegistration:
        // User started registration but didn't complete - resume registration
        await navigationService.navigateToRegistration();
        break;
      case UserRegistrationStatus.suspendedAccount:
        // Account is suspended - show appropriate message/screen
        _setErrorMessage(
          'Your account has been suspended. Please contact support.',
        );
        break;
      case null:
        // Unknown status
        _setErrorMessage(
          'Unable to determine account status. Please try again.',
        );
        break;
    }
  }

  // === Reset/Clear Methods ===

  /// Resets all verification data (for starting fresh)
  void resetVerification() {
    _state = ContactVerificationState.initial;
    _clearMessages();
    _verificationId = null;
    _emailVerificationId = null;
    _phoneVerificationToken = null;
    _emailVerificationToken = null;
    _currentPhoneNumber = null;
    _currentEmail = null;
    _resendTimeoutSeconds = 60;
    notifyListeners();
  }

  /// Resets phone verification to allow user to enter a different phone number
  void resetPhoneNumber() {
    _state = ContactVerificationState.initial;
    _clearMessages();
    _verificationId = null;
    _phoneVerificationToken = null;
    _currentPhoneNumber = null;
    _resendTimeoutSeconds = 60;
    notifyListeners();
  }

  /// Resets email verification to allow user to enter a different email address
  void resetEmailAddress() {
    _state = ContactVerificationState.emailInputRequired;
    _clearMessages();
    _emailVerificationId = null;
    _emailVerificationToken = null;
    _currentEmail = null;
    _resendTimeoutSeconds = 60;
    notifyListeners();
  }

  /// Clears only error and success messages
  void _clearMessages() {
    _errorMessage = null;
    _successMessage = null;
  }

  /// Sets error message and notifies listeners
  void _setErrorMessage(String message) {
    _errorMessage = message;
    _successMessage = null;
    notifyListeners();
  }

  /// Sets success message and notifies listeners
  void _setSuccessMessage(String message) {
    _successMessage = message;
    _errorMessage = null;
    notifyListeners();
  }

  /// Updates state and notifies listeners
  void _setState(ContactVerificationState newState) {
    _state = newState;
    _isLoading = _isLoadingState(newState);
    notifyListeners();
  }

  /// Determines if the current state represents a loading operation
  bool _isLoadingState(ContactVerificationState state) {
    return state == ContactVerificationState.sendingOtp ||
        state == ContactVerificationState.verifyingOtp ||
        state == ContactVerificationState.sendingEmailOtp ||
        state == ContactVerificationState.verifyingEmailOtp ||
        state == ContactVerificationState.checkingRegistration;
  }

  @override
  void dispose() {
    // Clean up any resources if needed
    super.dispose();
  }
}
