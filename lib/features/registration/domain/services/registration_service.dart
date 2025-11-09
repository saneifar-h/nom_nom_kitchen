import '../../data/models/registration_model.dart';
import '../../data/repositories/registration_repository.dart';

abstract class RegistrationService {
  Future<String> submitRegistration(RegistrationModel registration);
  Future<bool> isRegistered();
  Future<RegistrationModel?> getRegistration();
  Future<bool> validateRegistration(RegistrationModel registration);
  String? validateRestaurantName(String name);
  String? validateContactPersonName(String name);
  String? validateEmail(String email);
  String? validatePhoneNumber(String phone);
  String? validateAddress(String address);
}

class RegistrationServiceImpl implements RegistrationService {
  final RegistrationRepository _repository;

  RegistrationServiceImpl(this._repository);

  @override
  Future<String> submitRegistration(RegistrationModel registration) async {
    final isValid = await validateRegistration(registration);
    if (!isValid) {
      throw Exception('Invalid registration data');
    }

    final registrationWithTimestamp = registration.copyWith(
      submittedAt: DateTime.now(),
    );

    return await _repository.submitRegistration(registrationWithTimestamp);
  }

  @override
  Future<bool> isRegistered() async {
    return await _repository.isRegistered();
  }

  @override
  Future<RegistrationModel?> getRegistration() async {
    return await _repository.getRegistration();
  }

  @override
  Future<bool> validateRegistration(RegistrationModel registration) async {
    return validateRestaurantName(registration.restaurantName) == null &&
        validateContactPersonName(registration.contactPersonName) == null &&
        validateEmail(registration.emailAddress) == null &&
        validatePhoneNumber(registration.phoneNumber) == null &&
        validateAddress(registration.restaurantAddress) == null &&
        registration.agreeToTerms;
  }

  @override
  String? validateRestaurantName(String name) {
    if (name.isEmpty) {
      return 'registration.validation.restaurant_name_required';
    }
    if (name.length < 2) {
      return 'Restaurant name must be at least 2 characters';
    }
    return null;
  }

  @override
  String? validateContactPersonName(String name) {
    if (name.isEmpty) {
      return 'registration.validation.contact_person_required';
    }
    if (name.length < 2) {
      return 'Contact person name must be at least 2 characters';
    }
    return null;
  }

  @override
  String? validateEmail(String email) {
    if (email.isEmpty) {
      return 'registration.validation.email_required';
    }

    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
    if (!emailRegex.hasMatch(email)) {
      return 'registration.validation.email_invalid';
    }

    return null;
  }

  @override
  String? validatePhoneNumber(String phone) {
    if (phone.isEmpty) {
      return 'registration.validation.phone_required';
    }

    final phoneRegex = RegExp(r'^\+?[\d\s\-\(\)]{10,}$');
    if (!phoneRegex.hasMatch(phone)) {
      return 'registration.validation.phone_invalid';
    }

    return null;
  }

  @override
  String? validateAddress(String address) {
    if (address.isEmpty) {
      return 'registration.validation.address_required';
    }
    if (address.length < 10) {
      return 'Address must be at least 10 characters';
    }
    return null;
  }
}
