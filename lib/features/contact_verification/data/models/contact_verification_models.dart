/// Contact Verification Models
/// Handles both phone and email verification data structures

/// Base response class for all contact verification operations
abstract class BaseContactResponse {
  final bool success;
  final String? message;
  final String? errorCode;

  const BaseContactResponse({
    required this.success,
    this.message,
    this.errorCode,
  });
}

/// Request model for phone verification
class PhoneVerificationRequest {
  final String phoneNumber;
  final String countryCode;

  const PhoneVerificationRequest({
    required this.phoneNumber,
    required this.countryCode,
  });

  Map<String, dynamic> toJson() => {
    'phoneNumber': phoneNumber,
    'countryCode': countryCode,
  };
}

/// Response model for phone verification (sending OTP)
class PhoneVerificationResponse extends BaseContactResponse {
  final String? verificationId;
  final int? resendTimeoutSeconds;

  const PhoneVerificationResponse({
    required super.success,
    super.message,
    super.errorCode,
    this.verificationId,
    this.resendTimeoutSeconds,
  });

  factory PhoneVerificationResponse.success({
    required String verificationId,
    String? message,
    int? resendTimeoutSeconds,
  }) => PhoneVerificationResponse(
    success: true,
    message: message,
    verificationId: verificationId,
    resendTimeoutSeconds: resendTimeoutSeconds,
  );

  factory PhoneVerificationResponse.failure({
    String? message,
    String? errorCode,
  }) => PhoneVerificationResponse(
    success: false,
    message: message,
    errorCode: errorCode,
  );
}

/// Request model for OTP verification
class OtpVerificationRequest {
  final String phoneNumber;
  final String countryCode;
  final String otpCode;
  final String verificationId;

  const OtpVerificationRequest({
    required this.phoneNumber,
    required this.countryCode,
    required this.otpCode,
    required this.verificationId,
  });

  Map<String, dynamic> toJson() => {
    'phoneNumber': phoneNumber,
    'countryCode': countryCode,
    'otpCode': otpCode,
    'verificationId': verificationId,
  };
}

/// Response model for OTP verification
class OtpVerificationResponse extends BaseContactResponse {
  final String? verificationToken;
  final Map<String, dynamic>? userInfo;
  final UserRegistrationStatus? registrationStatus;

  const OtpVerificationResponse({
    required super.success,
    super.message,
    super.errorCode,
    this.verificationToken,
    this.userInfo,
    this.registrationStatus,
  });

  factory OtpVerificationResponse.success({
    required String verificationToken,
    String? message,
    Map<String, dynamic>? userInfo,
    UserRegistrationStatus? registrationStatus,
  }) => OtpVerificationResponse(
    success: true,
    message: message,
    verificationToken: verificationToken,
    userInfo: userInfo,
    registrationStatus: registrationStatus,
  );

  factory OtpVerificationResponse.failure({
    String? message,
    String? errorCode,
  }) => OtpVerificationResponse(
    success: false,
    message: message,
    errorCode: errorCode,
  );
}

/// Response model for phone number validation
class PhoneValidationResponse extends BaseContactResponse {
  final String? formattedNumber;
  final String? countryName;
  final bool? isPossible;
  final bool? isValidNumber;

  const PhoneValidationResponse({
    required super.success,
    super.message,
    super.errorCode,
    this.formattedNumber,
    this.countryName,
    this.isPossible,
    this.isValidNumber,
  });

  factory PhoneValidationResponse.valid({
    required String formattedNumber,
    String? countryName,
    String? message,
  }) => PhoneValidationResponse(
    success: true,
    message: message ?? 'Valid phone number',
    formattedNumber: formattedNumber,
    countryName: countryName,
    isPossible: true,
    isValidNumber: true,
  );

  factory PhoneValidationResponse.invalid({
    required String message,
    String? errorCode,
  }) => PhoneValidationResponse(
    success: false,
    message: message,
    errorCode: errorCode,
    isPossible: false,
    isValidNumber: false,
  );
}

/// Enum representing the current state of contact verification workflow
enum ContactVerificationState {
  initial, // Starting state
  sendingOtp, // Sending phone OTP
  otpSent, // Phone OTP sent successfully
  verifyingOtp, // Verifying phone OTP
  phoneVerified, // Phone verification completed
  emailInputRequired, // User needs to enter email
  sendingEmailOtp, // Sending email OTP
  emailOtpSent, // Email OTP sent successfully
  verifyingEmailOtp, // Verifying email OTP
  emailVerified, // Email verification completed
  checkingRegistration, // Checking user registration status
  bothVerified, // Both phone and email verified
  error, // Error state
}

/// Request model for registration status check
class RegistrationStatusRequest {
  final String phoneNumber;
  final String countryCode;
  final String email;
  final String phoneVerificationToken;
  final String emailVerificationToken;

  const RegistrationStatusRequest({
    required this.phoneNumber,
    required this.countryCode,
    required this.email,
    required this.phoneVerificationToken,
    required this.emailVerificationToken,
  });

  Map<String, dynamic> toJson() => {
    'phoneNumber': phoneNumber,
    'countryCode': countryCode,
    'email': email,
    'phoneVerificationToken': phoneVerificationToken,
    'emailVerificationToken': emailVerificationToken,
  };
}

/// Response model for user registration status check
class RegistrationStatusResponse extends BaseContactResponse {
  final UserRegistrationStatus? userStatus;
  final Map<String, dynamic>? existingUserData;
  final List<String>? incompleteFields;

  const RegistrationStatusResponse({
    required super.success,
    super.message,
    super.errorCode,
    this.userStatus,
    this.existingUserData,
    this.incompleteFields,
  });

  factory RegistrationStatusResponse.newUser({String? message}) =>
      RegistrationStatusResponse(
        success: true,
        message: message ?? 'New user - proceed to registration',
        userStatus: UserRegistrationStatus.newUser,
      );

  factory RegistrationStatusResponse.existingUser({
    String? message,
    Map<String, dynamic>? userData,
  }) => RegistrationStatusResponse(
    success: true,
    message: message ?? 'Existing user found',
    userStatus: UserRegistrationStatus.existingUser,
    existingUserData: userData,
  );

  factory RegistrationStatusResponse.incompleteRegistration({
    String? message,
    List<String>? missingFields,
  }) => RegistrationStatusResponse(
    success: true,
    message: message ?? 'Registration incomplete',
    userStatus: UserRegistrationStatus.incompleteRegistration,
    incompleteFields: missingFields,
  );

  factory RegistrationStatusResponse.suspendedAccount({String? message}) =>
      RegistrationStatusResponse(
        success: true,
        message: message ?? 'Account suspended',
        userStatus: UserRegistrationStatus.suspendedAccount,
      );

  factory RegistrationStatusResponse.failure({
    String? message,
    String? errorCode,
  }) => RegistrationStatusResponse(
    success: false,
    message: message,
    errorCode: errorCode,
  );
}

/// Enum for user registration status
enum UserRegistrationStatus {
  newUser,
  existingUser,
  incompleteRegistration,
  suspendedAccount,
}

/// Country code model for phone number selection
class CountryCode {
  final String code;
  final String dialCode;
  final String name;
  final String flag;

  const CountryCode({
    required this.code,
    required this.dialCode,
    required this.name,
    required this.flag,
  });

  factory CountryCode.fromJson(Map<String, dynamic> json) => CountryCode(
    code: json['code'] as String,
    dialCode: json['dialCode'] as String,
    name: json['name'] as String,
    flag: json['flag'] as String,
  );

  Map<String, dynamic> toJson() => {
    'code': code,
    'dialCode': dialCode,
    'name': name,
    'flag': flag,
  };
}

/// Request model for email verification
class EmailVerificationRequest {
  final String email;

  const EmailVerificationRequest({required this.email});

  Map<String, dynamic> toJson() => {'email': email};
}

/// Response model for email verification (sending OTP)
class EmailVerificationResponse extends BaseContactResponse {
  final String? verificationId;
  final int? resendTimeoutSeconds;

  const EmailVerificationResponse({
    required super.success,
    super.message,
    super.errorCode,
    this.verificationId,
    this.resendTimeoutSeconds,
  });

  factory EmailVerificationResponse.success({
    required String verificationId,
    String? message,
    int? resendTimeoutSeconds,
  }) => EmailVerificationResponse(
    success: true,
    message: message,
    verificationId: verificationId,
    resendTimeoutSeconds: resendTimeoutSeconds,
  );

  factory EmailVerificationResponse.failure({
    String? message,
    String? errorCode,
  }) => EmailVerificationResponse(
    success: false,
    message: message,
    errorCode: errorCode,
  );
}

/// Request model for email OTP verification
class EmailOtpVerificationRequest {
  final String email;
  final String otpCode;
  final String verificationId;

  const EmailOtpVerificationRequest({
    required this.email,
    required this.otpCode,
    required this.verificationId,
  });

  Map<String, dynamic> toJson() => {
    'email': email,
    'otpCode': otpCode,
    'verificationId': verificationId,
  };
}

/// Response model for email OTP verification
class EmailOtpVerificationResponse extends BaseContactResponse {
  final String? verificationToken;

  const EmailOtpVerificationResponse({
    required super.success,
    super.message,
    super.errorCode,
    this.verificationToken,
  });

  factory EmailOtpVerificationResponse.success({
    required String verificationToken,
    String? message,
  }) => EmailOtpVerificationResponse(
    success: true,
    message: message,
    verificationToken: verificationToken,
  );

  factory EmailOtpVerificationResponse.failure({
    String? message,
    String? errorCode,
  }) => EmailOtpVerificationResponse(
    success: false,
    message: message,
    errorCode: errorCode,
  );
}
