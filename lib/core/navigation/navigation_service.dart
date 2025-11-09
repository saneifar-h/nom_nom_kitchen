import 'package:flutter/material.dart';
import '../../features/contact_verification/data/models/contact_verification_models.dart';

class NavigationService {
  static final NavigationService _instance = NavigationService._internal();
  factory NavigationService() => _instance;
  NavigationService._internal();

  static GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  /// Get current context
  BuildContext? get currentContext => navigatorKey.currentContext;

  /// Navigate to contact verification (replaces phone verification)
  Future<void> navigateToContactVerification() async {
    await navigatorKey.currentState?.pushReplacementNamed(
      '/contact-verification',
    );
  }

  /// Navigate to registration
  Future<void> navigateToRegistration() async {
    print('🏃 NavigationService.navigateToRegistration() called');
    print('📱 Navigator state: ${navigatorKey.currentState}');
    await navigatorKey.currentState?.pushReplacementNamed('/registration');
    print('✅ Navigation to registration completed');
  }

  /// Navigate to login/auth
  Future<void> navigateToLogin() async {
    print('🏃 NavigationService.navigateToLogin() called');
    print('📱 Navigator state: ${navigatorKey.currentState}');
    await navigatorKey.currentState?.pushReplacementNamed('/auth');
    print('✅ Navigation to login completed');
  }

  /// Navigate to main app (dashboard/home)
  Future<void> navigateToMainApp() async {
    // TODO: Implement when main app is ready
    // For now, navigate to registration as fallback
    await navigateToRegistration();
  }

  /// Navigate based on registration status after phone verification
  Future<void> navigateBasedOnRegistrationStatus(
    UserRegistrationStatus? status, {
    String? message,
  }) async {
    switch (status) {
      case UserRegistrationStatus.newUser:
        await navigateToRegistration();
        break;
      case UserRegistrationStatus.existingUser:
        await navigateToLogin();
        break;
      case UserRegistrationStatus.incompleteRegistration:
        await navigateToRegistration(); // Continue incomplete registration
        break;
      case UserRegistrationStatus.suspendedAccount:
        _showAccountSuspendedDialog(message);
        break;
      case null:
        // Fallback to registration if status is unclear
        await navigateToRegistration();
        break;
    }
  }

  /// Show account suspended dialog
  void _showAccountSuspendedDialog(String? message) {
    final context = currentContext;
    if (context != null) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Account Suspended'),
          content: Text(
            message ??
                'Your account has been suspended. Please contact support.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                navigateToContactVerification(); // Go back to contact verification
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  /// Navigate back
  void goBack() {
    navigatorKey.currentState?.pop();
  }

  /// Push a named route
  Future<T?> pushNamed<T extends Object?>(
    String routeName, {
    Object? arguments,
  }) {
    return navigatorKey.currentState!.pushNamed<T>(
      routeName,
      arguments: arguments,
    );
  }

  /// Push replacement named route
  Future<T?> pushReplacementNamed<T extends Object?, TO extends Object?>(
    String routeName, {
    Object? arguments,
    TO? result,
  }) {
    return navigatorKey.currentState!.pushReplacementNamed<T, TO>(
      routeName,
      arguments: arguments,
      result: result,
    );
  }

  /// Push and remove until
  Future<T?> pushNamedAndRemoveUntil<T extends Object?>(
    String newRouteName,
    bool Function(Route<dynamic>) predicate, {
    Object? arguments,
  }) {
    return navigatorKey.currentState!.pushNamedAndRemoveUntil<T>(
      newRouteName,
      predicate,
      arguments: arguments,
    );
  }

  /// Clear all routes and navigate to specific route
  Future<void> clearAndNavigateTo(String routeName) {
    return pushNamedAndRemoveUntil(
      routeName,
      (route) => false, // Remove all routes
    );
  }
}
