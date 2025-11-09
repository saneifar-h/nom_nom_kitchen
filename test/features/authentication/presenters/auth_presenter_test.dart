import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:nom_nom_kitchen/features/authentication/domain/services/auth_service.dart';
import 'package:nom_nom_kitchen/features/authentication/presentation/presenters/auth_presenter.dart';
import 'package:nom_nom_kitchen/features/authentication/data/models/auth_model.dart';

// Generate mocks
@GenerateMocks([AuthService])
import 'auth_presenter_test.mocks.dart';

void main() {
  group('AuthPresenter', () {
    late AuthPresenter presenter;
    late MockAuthService mockAuthService;
    final testDateTime = DateTime.now().add(const Duration(hours: 24));

    setUp(() {
      mockAuthService = MockAuthService();
      presenter = AuthPresenter(mockAuthService);
    });

    tearDown(() {
      presenter.dispose();
    });

    group('Initial State', () {
      test('should have initial state', () {
        expect(presenter.state, equals(AuthState.initial));
        expect(presenter.errorMessage, isNull);
        expect(presenter.authResponse, isNull);
      });
    });

    group('Input Validation', () {
      test('should return false for empty username', () {
        final result = presenter.validateInput('', 'password123');
        expect(result, isFalse);
        expect(
          presenter.errorMessage,
          equals('authentication.validation.username_required'),
        );
      });

      test('should return false for empty password', () {
        final result = presenter.validateInput('username', '');
        expect(result, isFalse);
        expect(
          presenter.errorMessage,
          equals('authentication.validation.password_required'),
        );
      });

      test('should return false for short username', () {
        final result = presenter.validateInput('ab', 'password123');
        expect(result, isFalse);
        expect(
          presenter.errorMessage,
          equals('Username must be at least 3 characters'),
        );
      });

      test('should return false for short password', () {
        final result = presenter.validateInput('username', '12345');
        expect(result, isFalse);
        expect(
          presenter.errorMessage,
          equals('Password must be at least 6 characters'),
        );
      });

      test('should return true for valid input', () {
        final result = presenter.validateInput('username', 'password123');
        expect(result, isTrue);
      });
    });

    group('Login', () {
      test('should set loading state when login starts', () async {
        when(mockAuthService.login('username', 'password123')).thenAnswer(
          (_) async => AuthResponse(
            token: 'test_token',
            userId: 'user_123',
            username: 'username',
            email: 'user@example.com',
            expiresAt: testDateTime,
          ),
        );

        final future = presenter.login('username', 'password123');

        expect(presenter.state, equals(AuthState.loading));

        await future;
      });

      test('should set success state on successful login', () async {
        final authResponse = AuthResponse(
          token: 'test_token',
          userId: 'user_123',
          username: 'username',
          email: 'user@example.com',
          expiresAt: testDateTime,
        );

        when(
          mockAuthService.login('username', 'password123'),
        ).thenAnswer((_) async => authResponse);

        await presenter.login('username', 'password123');

        expect(presenter.state, equals(AuthState.success));
        expect(presenter.authResponse, equals(authResponse));
        expect(presenter.errorMessage, isNull);
      });

      test('should set error state on login failure', () async {
        when(
          mockAuthService.login('username', 'password123'),
        ).thenThrow(Exception('Invalid credentials'));

        await presenter.login('username', 'password123');

        expect(presenter.state, equals(AuthState.error));
        expect(
          presenter.errorMessage,
          equals('Exception: Invalid credentials'),
        );
        expect(presenter.authResponse, isNull);
      });
    });

    group('Logout', () {
      test('should set loading state when logout starts', () async {
        when(mockAuthService.logout()).thenAnswer((_) async => {});

        final future = presenter.logout();

        expect(presenter.state, equals(AuthState.loading));

        await future;
      });

      test('should set initial state on successful logout', () async {
        // First login
        final authResponse = AuthResponse(
          token: 'test_token',
          userId: 'user_123',
          username: 'username',
          email: 'user@example.com',
          expiresAt: testDateTime,
        );

        when(
          mockAuthService.login('username', 'password123'),
        ).thenAnswer((_) async => authResponse);
        await presenter.login('username', 'password123');

        // Then logout
        when(mockAuthService.logout()).thenAnswer((_) async => {});
        await presenter.logout();

        expect(presenter.state, equals(AuthState.initial));
        expect(presenter.authResponse, isNull);
        expect(presenter.errorMessage, isNull);
      });

      test('should set error state on logout failure', () async {
        when(mockAuthService.logout()).thenThrow(Exception('Logout failed'));

        await presenter.logout();

        expect(presenter.state, equals(AuthState.error));
        expect(presenter.errorMessage, equals('Exception: Logout failed'));
      });
    });

    group('Check Login Status', () {
      test('should return true when user is logged in', () async {
        when(mockAuthService.isLoggedIn()).thenAnswer((_) async => true);

        final result = await presenter.checkLoginStatus();

        expect(result, isTrue);
        verify(mockAuthService.isLoggedIn()).called(1);
      });

      test('should return false when user is not logged in', () async {
        when(mockAuthService.isLoggedIn()).thenAnswer((_) async => false);

        final result = await presenter.checkLoginStatus();

        expect(result, isFalse);
        verify(mockAuthService.isLoggedIn()).called(1);
      });

      test('should return false on service error', () async {
        when(
          mockAuthService.isLoggedIn(),
        ).thenThrow(Exception('Service error'));

        final result = await presenter.checkLoginStatus();

        expect(result, isFalse);
        verify(mockAuthService.isLoggedIn()).called(1);
      });
    });

    group('Clear Error', () {
      test('should clear error message', () {
        // Set an error first
        presenter.validateInput('', '');
        expect(presenter.errorMessage, isNotNull);

        // Clear the error
        presenter.clearError();
        expect(presenter.errorMessage, isNull);
      });
    });
  });
}
