import 'package:get_it/get_it.dart';
import '../navigation/navigation_service.dart';
import '../../features/authentication/domain/services/auth_service.dart';
import '../../features/authentication/data/repositories/auth_repository.dart';
import '../../features/registration/domain/services/registration_service.dart';
import '../../features/registration/data/repositories/registration_repository.dart';
import '../../features/authentication/presentation/presenters/auth_presenter.dart';
import '../../features/registration/presentation/presenters/registration_presenter.dart';
import '../../features/contact_verification/domain/services/contact_verification_service.dart';
import '../../features/contact_verification/data/repositories/contact_verification_repository.dart';
import '../../features/contact_verification/presentation/presenters/contact_verification_presenter.dart';

final GetIt serviceLocator = GetIt.instance;

/// Global getter for the service locator
GetIt get getIt => serviceLocator;

class ServiceLocator {
  static Future<void> init() async {
    // Core Services
    serviceLocator.registerLazySingleton<NavigationService>(
      () => NavigationService(),
    );

    // Repositories
    serviceLocator.registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(),
    );
    serviceLocator.registerLazySingleton<RegistrationRepository>(
      () => RegistrationRepositoryImpl(),
    );

    // Services
    serviceLocator.registerLazySingleton<AuthService>(
      () => AuthServiceImpl(serviceLocator<AuthRepository>()),
    );
    serviceLocator.registerLazySingleton<RegistrationService>(
      () => RegistrationServiceImpl(serviceLocator<RegistrationRepository>()),
    );
    serviceLocator.registerLazySingleton<ContactVerificationService>(
      () => MockContactVerificationRepository(),
    );

    // Presenters
    serviceLocator.registerFactory<AuthPresenter>(
      () => AuthPresenter(serviceLocator<AuthService>()),
    );
    serviceLocator.registerFactory<RegistrationPresenter>(
      () => RegistrationPresenter(serviceLocator<RegistrationService>()),
    );
    serviceLocator.registerFactory<ContactVerificationPresenter>(
      () => ContactVerificationPresenter(),
    );
  }

  static void switchToDemoMode() {
    // Unregister real implementations
    serviceLocator.unregister<AuthRepository>();
    serviceLocator.unregister<RegistrationRepository>();
    serviceLocator.unregister<AuthService>();
    serviceLocator.unregister<RegistrationService>();

    // Register demo implementations
    serviceLocator.registerLazySingleton<AuthRepository>(
      () => DemoAuthRepository(),
    );
    serviceLocator.registerLazySingleton<RegistrationRepository>(
      () => DemoRegistrationRepository(),
    );

    serviceLocator.registerLazySingleton<AuthService>(
      () => AuthServiceImpl(serviceLocator<AuthRepository>()),
    );
    serviceLocator.registerLazySingleton<RegistrationService>(
      () => RegistrationServiceImpl(serviceLocator<RegistrationRepository>()),
    );
  }

  static void switchToRealMode() {
    // Unregister demo implementations
    serviceLocator.unregister<AuthRepository>();
    serviceLocator.unregister<RegistrationRepository>();
    serviceLocator.unregister<AuthService>();
    serviceLocator.unregister<RegistrationService>();

    // Register real implementations
    serviceLocator.registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(),
    );
    serviceLocator.registerLazySingleton<RegistrationRepository>(
      () => RegistrationRepositoryImpl(),
    );

    serviceLocator.registerLazySingleton<AuthService>(
      () => AuthServiceImpl(serviceLocator<AuthRepository>()),
    );
    serviceLocator.registerLazySingleton<RegistrationService>(
      () => RegistrationServiceImpl(serviceLocator<RegistrationRepository>()),
    );
  }
}
