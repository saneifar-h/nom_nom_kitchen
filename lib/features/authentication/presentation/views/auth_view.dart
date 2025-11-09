import 'package:flutter/material.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/language_selector.dart';
import '../../../../core/widgets/settings_dialog.dart';
import '../../../../core/managers/locale_manager.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/di/service_locator.dart';
import '../presenters/auth_presenter.dart';
import '../widgets/common_widgets.dart';

class AuthView extends StatefulWidget {
  const AuthView({super.key});

  @override
  State<AuthView> createState() => _AuthViewState();
}

class _AuthViewState extends State<AuthView> {
  late AuthPresenter _presenter;
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final LocaleManager _localeManager = LocaleManager();
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _presenter = serviceLocator<AuthPresenter>();
    _presenter.addListener(_onPresenterStateChange);
  }

  @override
  void dispose() {
    _presenter.removeListener(_onPresenterStateChange);
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onPresenterStateChange() {
    if (!mounted) return;

    switch (_presenter.state) {
      case AuthState.success:
        _showSuccessMessage();
        _navigateToMainApp();
        break;
      case AuthState.error:
        _showErrorMessage(_presenter.errorMessage ?? AppLocalizations.of(context).authUnknownErrorOccurred);
        break;
      default:
        break;
    }
  }

  void _showSuccessMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).success),
        backgroundColor: AppColors.success,
      ),
    );
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        action: SnackBarAction(
          label: AppLocalizations.of(context).retry,
          textColor: AppColors.textOnPrimary,
          onPressed: () => _presenter.clearError(),
        ),
      ),
    );
  }

  void _navigateToMainApp() {
    // TODO: Navigate to main app
    // For now, just show a success message
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context).success),
        content: Text(
          AppLocalizations.of(context).authLoginSuccessful,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(AppLocalizations.of(context).ok),
          ),
        ],
      ),
    );
  }

  Future<void> _handleLogin() async {
    if (_formKey.currentState?.validate() ?? false) {
      final username = _usernameController.text.trim();
      final password = _passwordController.text;

      if (_presenter.validateInput(username, password)) {
        await _presenter.login(username, password);
      } else {
        _showErrorMessage(_presenter.errorMessage ?? AppLocalizations.of(context).authInvalidInput);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => const SettingsDialog(),
              );
            },
          ),
        ],
      ),
      body: LoadingOverlay(
        isLoading: _presenter.state == AuthState.loading,
        loadingText: localizations.loading,
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.primaryLight, AppColors.background],
            ),
          ),
          child: SafeArea(
            child: ResponsiveContainer(
              maxWidth: 450, // Limit width for auth form
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(
                    ResponsiveUtils.getResponsivePadding(context),
                  ),
                  child: ResponsiveCard(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Logo and Title
                          Icon(
                            Icons.restaurant,
                            size: ResponsiveUtils.isMobile(context) ? 60 : 80,
                            color: AppColors.primary,
                          ),
                          const SizedBox(height: AppSizes.marginM),
                          Text(
                            localizations.loginTitle,
                            style: Theme.of(context).textTheme.displaySmall
                                ?.copyWith(
                                  fontSize: ResponsiveUtils.getFontSize(
                                    context,
                                    28,
                                  ),
                                ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSizes.marginXL),

                          // Username Field
                          ResponsiveFormField(
                            label: localizations.username,
                            hint: localizations.usernameHint,
                            controller: _usernameController,
                            keyboardType: TextInputType.text,
                            prefixIcon: const Icon(Icons.person_outline),
                          ),
                          const SizedBox(height: AppSizes.marginM),

                          // Password Field
                          ResponsiveFormField(
                            label: localizations.password,
                            hint: localizations.passwordHint,
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                          ),
                          const SizedBox(height: AppSizes.marginS),

                          // Forgot Password
                          Align(
                            alignment: DirectionUtils.isRTL(context)
                                ? Alignment.centerLeft
                                : Alignment.centerRight,
                            child: TextButton(
                              onPressed: () {
                                // TODO: Implement forgot password
                              },
                              child: Text(
                                localizations.forgotPassword,
                                style: TextStyle(
                                  fontSize: ResponsiveUtils.getFontSize(
                                    context,
                                    14,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSizes.marginL),

                          // Login Button
                          ResponsiveButton(
                            text: localizations.loginButton,
                            onPressed: _handleLogin,
                            isLoading: _presenter.state == AuthState.loading,
                            icon: const Icon(Icons.login),
                          ),
                          const SizedBox(height: AppSizes.marginL),

                          // Language Selector
                          LanguageSelector(
                            currentLocale: _localeManager.currentLocale,
                            onLocaleChanged: (Locale newLocale) {
                              _localeManager.setLocale(newLocale);
                            },
                          ),
                          const SizedBox(height: AppSizes.marginL),

                          // Demo Mode Toggle (for development)
                          if (AppConstants.isDemoMode)
                            Card(
                              color: AppColors.warning.withOpacity(0.1),
                              child: Padding(
                                padding: const EdgeInsets.all(
                                  AppSizes.paddingM,
                                ),
                                child: Column(
                                  children: [
                                    const Icon(
                                      Icons.info_outline,
                                      color: AppColors.warning,
                                    ),
                                    const SizedBox(height: AppSizes.marginS),
                                    Text(
                                      AppLocalizations.of(context).authDemoModeActive,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            color: AppColors.warning,
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    const SizedBox(height: AppSizes.marginXS),
                                    Text(
                                      AppLocalizations.of(context).authDemoModeInstructions,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: AppColors.textSecondary,
                                          ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
