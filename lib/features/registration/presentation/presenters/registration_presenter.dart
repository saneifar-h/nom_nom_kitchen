import 'package:flutter/foundation.dart';
import '../../domain/services/registration_service.dart';
import '../../data/models/registration_model.dart';

enum RegistrationState { initial, loading, success, error }

class RegistrationPresenter extends ChangeNotifier {
  final RegistrationService _registrationService;

  RegistrationPresenter(this._registrationService);

  RegistrationState _state = RegistrationState.initial;
  String? _errorMessage;
  String? _registrationId;
  RegistrationModel? _currentRegistration;

  // Form fields
  String _restaurantName = '';
  String _contactPersonName = '';
  String _emailAddress = '';
  String _phoneNumber = '';
  String _restaurantAddress = '';
  RestaurantType? _restaurantType;
  bool _agreeToTerms = false;

  // Validation errors
  String? _restaurantNameError;
  String? _contactPersonNameError;
  String? _emailError;
  String? _phoneError;
  String? _addressError;
  String? _typeError;
  String? _termsError;

  // Getters
  RegistrationState get state => _state;
  String? get errorMessage => _errorMessage;
  String? get registrationId => _registrationId;
  RegistrationModel? get currentRegistration => _currentRegistration;

  // Form field getters
  String get restaurantName => _restaurantName;
  String get contactPersonName => _contactPersonName;
  String get emailAddress => _emailAddress;
  String get phoneNumber => _phoneNumber;
  String get restaurantAddress => _restaurantAddress;
  RestaurantType? get restaurantType => _restaurantType;
  bool get agreeToTerms => _agreeToTerms;

  // Validation error getters
  String? get restaurantNameError => _restaurantNameError;
  String? get contactPersonNameError => _contactPersonNameError;
  String? get emailError => _emailError;
  String? get phoneError => _phoneError;
  String? get addressError => _addressError;
  String? get typeError => _typeError;
  String? get termsError => _termsError;

  // Form field setters
  void setRestaurantName(String value) {
    _restaurantName = value;
    _restaurantNameError = _registrationService.validateRestaurantName(value);
    notifyListeners();
  }

  void setContactPersonName(String value) {
    _contactPersonName = value;
    _contactPersonNameError = _registrationService.validateContactPersonName(
      value,
    );
    notifyListeners();
  }

  void setEmailAddress(String value) {
    _emailAddress = value;
    _emailError = _registrationService.validateEmail(value);
    notifyListeners();
  }

  void setPhoneNumber(String value) {
    _phoneNumber = value;
    _phoneError = _registrationService.validatePhoneNumber(value);
    notifyListeners();
  }

  void setRestaurantAddress(String value) {
    _restaurantAddress = value;
    _addressError = _registrationService.validateAddress(value);
    notifyListeners();
  }

  void setRestaurantType(RestaurantType? value) {
    _restaurantType = value;
    _typeError = value == null ? 'registration.validation.type_required' : null;
    notifyListeners();
  }

  void setAgreeToTerms(bool value) {
    _agreeToTerms = value;
    _termsError = !value ? 'registration.validation.terms_required' : null;
    notifyListeners();
  }

  bool get isFormValid {
    return _restaurantNameError == null &&
        _contactPersonNameError == null &&
        _emailError == null &&
        _phoneError == null &&
        _addressError == null &&
        _typeError == null &&
        _termsError == null &&
        _restaurantName.isNotEmpty &&
        _contactPersonName.isNotEmpty &&
        _emailAddress.isNotEmpty &&
        _phoneNumber.isNotEmpty &&
        _restaurantAddress.isNotEmpty &&
        _restaurantType != null &&
        _agreeToTerms;
  }

  Future<void> submitRegistration([RegistrationModel? registration]) async {
    _setState(RegistrationState.loading);

    try {
      RegistrationModel registrationToSubmit;

      if (registration != null) {
        // Use provided registration model (from multi-page form)
        registrationToSubmit = registration;
      } else {
        // Use presenter's internal state (legacy single-page form)
        _validateAllFields();

        if (!isFormValid) {
          _setState(RegistrationState.error);
          _errorMessage = 'Please fix all validation errors';
          return;
        }

        registrationToSubmit = RegistrationModel(
          restaurantName: _restaurantName,
          contactPersonName: _contactPersonName,
          emailAddress: _emailAddress,
          phoneNumber: _phoneNumber,
          restaurantAddress: _restaurantAddress,
          restaurantType: _restaurantType!,
          agreeToTerms: _agreeToTerms,
          username: 'temp_user', // Placeholder for legacy support
          password: 'temp_pass', // Placeholder for legacy support
        );
      }

      final registrationId = await _registrationService.submitRegistration(
        registrationToSubmit,
      );
      _registrationId = registrationId;
      _currentRegistration = registrationToSubmit.copyWith(
        registrationId: registrationId,
      );
      _setState(RegistrationState.success);
    } catch (e) {
      _errorMessage = e.toString();
      _setState(RegistrationState.error);
    }
  }

  Future<bool> checkRegistrationStatus() async {
    try {
      return await _registrationService.isRegistered();
    } catch (e) {
      return false;
    }
  }

  void _validateAllFields() {
    _restaurantNameError = _registrationService.validateRestaurantName(
      _restaurantName,
    );
    _contactPersonNameError = _registrationService.validateContactPersonName(
      _contactPersonName,
    );
    _emailError = _registrationService.validateEmail(_emailAddress);
    _phoneError = _registrationService.validatePhoneNumber(_phoneNumber);
    _addressError = _registrationService.validateAddress(_restaurantAddress);
    _typeError = _restaurantType == null
        ? 'registration.validation.type_required'
        : null;
    _termsError = !_agreeToTerms
        ? 'registration.validation.terms_required'
        : null;
  }

  void clearForm() {
    _restaurantName = '';
    _contactPersonName = '';
    _emailAddress = '';
    _phoneNumber = '';
    _restaurantAddress = '';
    _restaurantType = null;
    _agreeToTerms = false;
    _clearValidationErrors();
    _setState(RegistrationState.initial);
  }

  void _clearValidationErrors() {
    _restaurantNameError = null;
    _contactPersonNameError = null;
    _emailError = null;
    _phoneError = null;
    _addressError = null;
    _typeError = null;
    _termsError = null;
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setState(RegistrationState newState) {
    _state = newState;
    notifyListeners();
  }

  @override
  void dispose() {
    super.dispose();
  }
}
