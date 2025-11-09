import '../models/registration_model.dart';

abstract class RegistrationRepository {
  Future<String> submitRegistration(RegistrationModel registration);
  Future<bool> isRegistered();
  Future<RegistrationModel?> getRegistration();
}

class RegistrationRepositoryImpl implements RegistrationRepository {
  @override
  Future<String> submitRegistration(RegistrationModel registration) async {
    // TODO: Implement real API call
    await Future.delayed(const Duration(seconds: 2));

    // Simulate API response
    return 'REG-${DateTime.now().millisecondsSinceEpoch}';
  }

  @override
  Future<bool> isRegistered() async {
    // TODO: Implement real check
    await Future.delayed(const Duration(milliseconds: 500));
    return false;
  }

  @override
  Future<RegistrationModel?> getRegistration() async {
    // TODO: Implement real retrieval
    await Future.delayed(const Duration(milliseconds: 500));
    return null;
  }
}

class DemoRegistrationRepository implements RegistrationRepository {
  @override
  Future<String> submitRegistration(RegistrationModel registration) async {
    await Future.delayed(const Duration(seconds: 1));
    return 'DEMO-REG-123456';
  }

  @override
  Future<bool> isRegistered() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return false; // Always return false for demo to show registration flow
  }

  @override
  Future<RegistrationModel?> getRegistration() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return const RegistrationModel(
      restaurantName: 'Demo Restaurant',
      contactPersonName: 'John Doe',
      emailAddress: 'demo@example.com',
      phoneNumber: '+1234567890',
      restaurantAddress: '123 Demo Street',
      restaurantType: RestaurantType.restaurant,
      agreeToTerms: true,
      username: 'demo_user',
      password: 'demo_password',
      registrationId: 'DEMO-REG-123456',
    );
  }
}
