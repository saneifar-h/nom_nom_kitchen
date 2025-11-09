import '../../data/models/contact_verification_models.dart';

/// Interface for contact verification services (phone and email)
/// This abstraction allows for easy testing and swapping between mock and real implementations
abstract class ContactVerificationService {
  /// === PHONE VERIFICATION ===

  /// Sends an OTP to the provided phone number
  /// Returns success status and optional message
  Future<PhoneVerificationResponse> sendOtp({
    required String phoneNumber,
    required String countryCode,
  });

  /// Verifies the OTP code sent to the phone number
  /// Returns verification result with token if successful
  Future<OtpVerificationResponse> verifyOtp({
    required String phoneNumber,
    required String countryCode,
    required String otpCode,
    required String verificationId,
  });

  /// Resends OTP to the same phone number
  /// Returns new verification ID if successful
  Future<PhoneVerificationResponse> resendOtp({
    required String phoneNumber,
    required String countryCode,
  });

  /// Validates phone number format for the given country
  /// Returns validation result with formatted number
  Future<PhoneValidationResponse> validatePhoneNumber({
    required String phoneNumber,
    required String countryCode,
  });

  /// === EMAIL VERIFICATION ===

  /// Sends an OTP to the provided email address
  /// Returns success status and verification ID
  Future<EmailVerificationResponse> sendEmailOtp({required String email});

  /// Verifies the OTP code sent to the email address
  /// Returns verification result with token if successful
  Future<EmailOtpVerificationResponse> verifyEmailOtp({
    required String email,
    required String otpCode,
    required String verificationId,
  });

  /// Resends OTP to the same email address
  /// Returns new verification ID if successful
  Future<EmailVerificationResponse> resendEmailOtp({required String email});

  /// Validates email address format
  /// Returns validation result
  Future<bool> validateEmailAddress({required String email});

  /// === REGISTRATION STATUS ===

  /// Checks if user is already registered with this phone number and email
  /// Returns registration status and next action to take
  Future<RegistrationStatusResponse> checkRegistrationStatus({
    required String phoneNumber,
    required String countryCode,
    required String email,
    required String phoneVerificationToken,
    required String emailVerificationToken,
  });
}
