import 'dart:async';
import 'dart:math';
import '../../domain/services/contact_verification_service.dart';
import '../models/contact_verification_models.dart';

/// Mock implementation of contact verification service for testing and development
/// This service simulates real contact verification behavior with delays and validation
/// Handles both phone and email verification workflows
class MockContactVerificationRepository implements ContactVerificationService {
  static const String _mockVerificationId = 'mock_verification_123456';
  static const String _mockEmailVerificationId =
      'mock_email_verification_789012';
  static const String _mockVerificationToken = 'mock_token_abcdef123456';

  final Random _random = Random();
  final Map<String, String> _sentOtpCodes = {};
  final Map<String, String> _sentEmailOtpCodes = {};

  // === PHONE VERIFICATION METHODS ===

  @override
  Future<PhoneVerificationResponse> sendOtp({
    required String phoneNumber,
    required String countryCode,
  }) async {
    // Simulate network delay
    await Future.delayed(Duration(milliseconds: 1000 + _random.nextInt(2000)));

    // Validate phone number format
    final validation = await validatePhoneNumber(
      phoneNumber: phoneNumber,
      countryCode: countryCode,
    );

    if (validation.isValidNumber != true) {
      return PhoneVerificationResponse.failure(
        message: validation.message ?? 'Invalid phone number format',
        errorCode: 'INVALID_PHONE_FORMAT',
      );
    }

    // Generate mock OTP
    final otpCode = _generateMockOtp();
    final fullPhoneNumber = '$countryCode$phoneNumber';
    _sentOtpCodes[fullPhoneNumber] = otpCode;

    // Simulate some failure cases for testing
    if (phoneNumber.endsWith('0000')) {
      return PhoneVerificationResponse.failure(
        message: 'Phone number blocked for testing',
        errorCode: 'PHONE_BLOCKED',
      );
    }

    if (phoneNumber.endsWith('9999')) {
      return PhoneVerificationResponse.failure(
        message: 'Service temporarily unavailable',
        errorCode: 'SERVICE_UNAVAILABLE',
      );
    }

    // Log OTP for development (remove in production)
    print('📱 Mock OTP sent to $fullPhoneNumber: $otpCode');
    print('🔑 Test scenarios:');
    print('   - Use $otpCode (generated OTP)');
    print('   - Use 123456 (universal test code)');
    print('   - Phone ending in 1111 = existing user');
    print('   - Phone ending in 2222 = incomplete registration');
    print('   - Phone ending in 3333 = suspended account');
    print('   - Other numbers = new user');

    return PhoneVerificationResponse.success(
      verificationId: _mockVerificationId,
      message: 'OTP sent successfully',
      resendTimeoutSeconds: 60,
    );
  }

  @override
  Future<OtpVerificationResponse> verifyOtp({
    required String phoneNumber,
    required String countryCode,
    required String otpCode,
    required String verificationId,
  }) async {
    // Simulate network delay
    await Future.delayed(Duration(milliseconds: 500 + _random.nextInt(1500)));

    // Check verification ID
    if (verificationId != _mockVerificationId) {
      return OtpVerificationResponse.failure(
        message: 'Invalid verification session',
        errorCode: 'INVALID_VERIFICATION_ID',
      );
    }

    final fullPhoneNumber = '$countryCode$phoneNumber';
    final expectedOtp = _sentOtpCodes[fullPhoneNumber];

    // Check if OTP was sent
    if (expectedOtp == null) {
      return OtpVerificationResponse.failure(
        message: 'No OTP found for this number',
        errorCode: 'OTP_NOT_FOUND',
      );
    }

    // Verify OTP code - make it more restrictive initially to show flow
    if (otpCode != expectedOtp) {
      // Allow universal test code '123456' for development
      if (otpCode != '123456') {
        return OtpVerificationResponse.failure(
          message: 'Invalid OTP code. Try: $expectedOtp or 123456',
          errorCode: 'INVALID_OTP',
        );
      }
    }

    // Clean up used OTP
    _sentOtpCodes.remove(fullPhoneNumber);

    return OtpVerificationResponse.success(
      verificationToken: _mockVerificationToken,
      message: 'Phone verified successfully',
      userInfo: {
        'phoneNumber': fullPhoneNumber,
        'verifiedAt': DateTime.now().toIso8601String(),
        'method': 'mock_sms',
      },
    );
  }

  @override
  Future<PhoneVerificationResponse> resendOtp({
    required String phoneNumber,
    required String countryCode,
  }) async {
    // Simulate shorter delay for resend
    await Future.delayed(Duration(milliseconds: 500 + _random.nextInt(1000)));

    // Use the same logic as sendOtp
    return sendOtp(phoneNumber: phoneNumber, countryCode: countryCode);
  }

  @override
  Future<PhoneValidationResponse> validatePhoneNumber({
    required String phoneNumber,
    required String countryCode,
  }) async {
    // Simulate validation delay
    await Future.delayed(const Duration(milliseconds: 200));

    // Basic phone number validation
    final cleanPhone = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');

    // Check minimum length
    if (cleanPhone.length < 8) {
      return PhoneValidationResponse.invalid(
        message: 'Phone number too short',
        errorCode: 'PHONE_TOO_SHORT',
      );
    }

    // Check maximum length
    if (cleanPhone.length > 15) {
      return PhoneValidationResponse.invalid(
        message: 'Phone number too long',
        errorCode: 'PHONE_TOO_LONG',
      );
    }

    // Check if it contains only digits (after country code)
    if (!RegExp(r'^\d+$').hasMatch(cleanPhone)) {
      return PhoneValidationResponse.invalid(
        message: 'Phone number contains invalid characters',
        errorCode: 'INVALID_CHARACTERS',
      );
    }

    // Format the number
    final formattedNumber = _formatPhoneNumber(cleanPhone, countryCode);

    return PhoneValidationResponse.valid(
      formattedNumber: formattedNumber,
      message: 'Valid phone number',
    );
  }

  // === EMAIL VERIFICATION METHODS ===

  @override
  Future<EmailVerificationResponse> sendEmailOtp({
    required String email,
  }) async {
    // Simulate network delay
    await Future.delayed(Duration(milliseconds: 1000 + _random.nextInt(2000)));

    // Validate email format
    final isValid = await validateEmailAddress(email: email);
    if (!isValid) {
      return EmailVerificationResponse.failure(
        message: 'Invalid email address format',
        errorCode: 'INVALID_EMAIL_FORMAT',
      );
    }

    // Generate mock OTP
    final otpCode = _generateMockOtp();
    _sentEmailOtpCodes[email] = otpCode;

    // Simulate some failure cases for testing
    if (email.endsWith('blocked.com')) {
      return EmailVerificationResponse.failure(
        message: 'Email domain blocked for testing',
        errorCode: 'EMAIL_BLOCKED',
      );
    }

    if (email.startsWith('fail@')) {
      return EmailVerificationResponse.failure(
        message: 'Failed to send email OTP',
        errorCode: 'EMAIL_SEND_FAILED',
      );
    }

    // Log OTP for development (remove in production)
    print('📧 Mock Email OTP sent to $email: $otpCode');
    print('🔑 Email Test scenarios:');
    print('   - Use $otpCode (generated OTP)');
    print('   - Use 123456 (universal test code)');
    print('   - Email ending with blocked.com = blocked domain');
    print('   - Email starting with fail@ = send failure');
    print('   - Other emails = success');

    return EmailVerificationResponse.success(
      verificationId: _mockEmailVerificationId,
      message: 'Verification code sent to your email',
      resendTimeoutSeconds: 60,
    );
  }

  @override
  Future<EmailOtpVerificationResponse> verifyEmailOtp({
    required String email,
    required String otpCode,
    required String verificationId,
  }) async {
    // Simulate network delay
    await Future.delayed(Duration(milliseconds: 800 + _random.nextInt(1200)));

    // Check verification ID
    if (verificationId != _mockEmailVerificationId) {
      return EmailOtpVerificationResponse.failure(
        message: 'Invalid verification session',
        errorCode: 'INVALID_VERIFICATION_ID',
      );
    }

    // Check if OTP was sent to this email
    final sentOtp = _sentEmailOtpCodes[email];
    if (sentOtp == null) {
      return EmailOtpVerificationResponse.failure(
        message: 'No OTP sent to this email address',
        errorCode: 'NO_OTP_SENT',
      );
    }

    // Verify OTP code - allow actual OTP or universal test code
    if (otpCode != sentOtp && otpCode != '123456') {
      return EmailOtpVerificationResponse.failure(
        message: 'Invalid verification code. Try: $sentOtp or 123456',
        errorCode: 'INVALID_OTP',
      );
    }

    // Clean up used OTP
    _sentEmailOtpCodes.remove(email);

    return EmailOtpVerificationResponse.success(
      verificationToken: _mockVerificationToken,
      message: 'Email verified successfully',
    );
  }

  @override
  Future<EmailVerificationResponse> resendEmailOtp({
    required String email,
  }) async {
    // Simply call sendEmailOtp again
    return sendEmailOtp(email: email);
  }

  @override
  Future<bool> validateEmailAddress({required String email}) async {
    // Basic email validation
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return emailRegex.hasMatch(email);
  }

  // === REGISTRATION STATUS METHODS ===

  @override
  Future<RegistrationStatusResponse> checkRegistrationStatus({
    required String phoneNumber,
    required String countryCode,
    required String email,
    required String phoneVerificationToken,
    required String emailVerificationToken,
  }) async {
    // Simulate network delay
    await Future.delayed(Duration(milliseconds: 500 + _random.nextInt(1000)));

    // Check verification tokens
    if (phoneVerificationToken != _mockVerificationToken ||
        emailVerificationToken != _mockVerificationToken) {
      return RegistrationStatusResponse.failure(
        message: 'Invalid verification session',
        errorCode: 'INVALID_TOKEN',
      );
    }

    final fullPhoneNumber = '$countryCode$phoneNumber';

    // Mock registration status logic based on phone number patterns
    // This simulates different user scenarios for testing

    // Phone numbers ending in 1111 = existing users
    if (phoneNumber.endsWith('1111')) {
      return RegistrationStatusResponse.existingUser(
        userData: {
          'phoneNumber': fullPhoneNumber,
          'email': email,
          'name': 'John Doe',
          'registeredAt': '2024-01-15T10:30:00Z',
          'status': 'active',
        },
        message: 'Welcome back! Please login to continue.',
      );
    }

    // Phone numbers ending in 2222 = incomplete registration
    if (phoneNumber.endsWith('2222')) {
      return RegistrationStatusResponse.incompleteRegistration(
        missingFields: ['profile_name', 'profile_photo'],
        message: 'Please complete your registration.',
      );
    }

    // Phone numbers ending in 3333 = suspended users
    if (phoneNumber.endsWith('3333')) {
      return RegistrationStatusResponse.suspendedAccount(
        message: 'Your account has been suspended. Please contact support.',
      );
    }

    // All other numbers = new users (need registration)
    return RegistrationStatusResponse.newUser(
      message: 'Welcome! Let\'s create your account.',
    );
  }

  // === UTILITY METHODS ===

  /// Generates a mock 6-digit OTP
  String _generateMockOtp() {
    return (_random.nextInt(900000) + 100000).toString();
  }

  /// Formats phone number for display
  String _formatPhoneNumber(String phoneNumber, String countryCode) {
    // Basic formatting - in real app, use phone number formatting library
    if (phoneNumber.length >= 10) {
      // Format as (XXX) XXX-XXXX for US/Canada
      if (countryCode == '+1' && phoneNumber.length == 10) {
        return '(${phoneNumber.substring(0, 3)}) ${phoneNumber.substring(3, 6)}-${phoneNumber.substring(6)}';
      }
    }

    // Default formatting with spaces every 3-4 digits
    final buffer = StringBuffer();
    for (int i = 0; i < phoneNumber.length; i++) {
      if (i > 0 && i % 3 == 0) {
        buffer.write(' ');
      }
      buffer.write(phoneNumber[i]);
    }
    return buffer.toString();
  }

  /// Clears all stored OTP codes (useful for testing)
  void clearStoredOtps() {
    _sentOtpCodes.clear();
    _sentEmailOtpCodes.clear();
  }

  /// Gets stored OTP for testing purposes
  String? getStoredOtp(String phoneNumber, String countryCode) {
    return _sentOtpCodes['$countryCode$phoneNumber'];
  }

  /// Gets stored email OTP for testing purposes
  String? getStoredEmailOtp(String email) {
    return _sentEmailOtpCodes[email];
  }
}
