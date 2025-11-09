import 'package:flutter/material.dart';
import 'package:pinput_plus/pinput_plus.dart';
import '../presenters/contact_verification_presenter.dart';
import '../../data/models/contact_verification_models.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/widgets/language_selector.dart';
import '../../../../core/managers/locale_manager.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../registration/presentation/widgets/common_widgets.dart';

/// Contact Verification View - Handles phone and email verification
class ContactVerificationView extends StatefulWidget {
  const ContactVerificationView({super.key});

  @override
  State<ContactVerificationView> createState() =>
      _ContactVerificationViewState();
}

class _ContactVerificationViewState extends State<ContactVerificationView> {
  late ContactVerificationPresenter _presenter;
  final LocaleManager _localeManager = LocaleManager();

  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneOtpController = TextEditingController();
  final _emailOtpController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _presenter = getIt<ContactVerificationPresenter>();
    _presenter.addListener(_onPresenterStateChanged);
  }

  @override
  void dispose() {
    _presenter.removeListener(_onPresenterStateChanged);
    _phoneController.dispose();
    _emailController.dispose();
    _phoneOtpController.dispose();
    _emailOtpController.dispose();
    super.dispose();
  }

  void _onPresenterStateChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.contactVerificationTitle),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          SafeArea(
            child: ResponsiveContainer(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: _buildBody(localizations),
              ),
            ),
          ),
          if (_isLoading()) _buildLoadingOverlay(),
        ],
      ),
    );
  }

  bool _isLoading() {
    return _presenter.state == ContactVerificationState.sendingOtp ||
           _presenter.state == ContactVerificationState.verifyingOtp ||
           _presenter.state == ContactVerificationState.sendingEmailOtp ||
           _presenter.state == ContactVerificationState.verifyingEmailOtp ||
           _presenter.state == ContactVerificationState.checkingRegistration;
  }

  Widget _buildLoadingOverlay() {
    final localizations = AppLocalizations.of(context);
    return Container(
      color: Colors.black.withOpacity(0.3),
      child: Center(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 40,
                  height: 40,
                  child: CircularProgressIndicator(strokeWidth: 3),
                ),
                const SizedBox(height: 16),
                Text(
                  localizations.contactLoading,
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(AppLocalizations localizations) {
    switch (_presenter.state) {
      case ContactVerificationState.initial:
      case ContactVerificationState.sendingOtp:
        return _buildPhoneInput(localizations);
      case ContactVerificationState.otpSent:
      case ContactVerificationState.verifyingOtp:
        return _buildPhoneOtpInput(localizations);
      case ContactVerificationState.phoneVerified:
      case ContactVerificationState.emailInputRequired:
      case ContactVerificationState.sendingEmailOtp:
        return _buildEmailInput(localizations);
      case ContactVerificationState.emailOtpSent:
      case ContactVerificationState.verifyingEmailOtp:
        return _buildEmailOtpInput(localizations);
      case ContactVerificationState.bothVerified:
      case ContactVerificationState.checkingRegistration:
        return _buildCompletionScreen(localizations);
      case ContactVerificationState.error:
        return _buildPhoneInput(localizations); // Show phone input with error
      default:
        return _buildPhoneInput(localizations);
    }
  }

  Widget _buildPhoneInput(AppLocalizations localizations) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
        const SizedBox(height: 40),
        const Icon(Icons.verified_user, size: 64, color: Colors.blue),
        const SizedBox(height: 24),
        Text(
          localizations.contactVerificationTitle,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          localizations.contactVerificationSubtitle,
          style: const TextStyle(fontSize: 16, color: Colors.grey),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),

        ResponsiveFormField(
          label: localizations.contactPhoneNumber,
          hint: localizations.contactPhoneHint,
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          prefixIcon: const Icon(Icons.phone),
          onChanged: (value) {},
        ),
        const SizedBox(height: 16),

        if (_presenter.errorMessage != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              border: Border.all(color: Colors.red),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _presenter.errorMessage!,
              style: TextStyle(color: Colors.red.shade700),
            ),
          ),
          const SizedBox(height: 16),
        ],

        ElevatedButton(
          onPressed: _presenter.state == ContactVerificationState.sendingOtp
              ? null
              : () => _presenter.sendOtp(_phoneController.text.trim()),
          child: Text(
            _presenter.state == ContactVerificationState.sendingOtp
                ? localizations.contactSending
                : localizations.contactSendCode,
          ),
        ),
        const SizedBox(height: 24),

        // Language Selector
        LanguageSelector(
          currentLocale: _localeManager.currentLocale,
          onLocaleChanged: (Locale newLocale) {
            _localeManager.setLocale(newLocale);
          },
        ),
        ],
      ),
    );
  }

  Widget _buildPhoneOtpInput(AppLocalizations localizations) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
        const SizedBox(height: 40),
        const Icon(Icons.sms, size: 64, color: Colors.blue),
        const SizedBox(height: 24),
        Text(
          localizations.contactVerifyPhoneNumber,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          '${localizations.contactEnterVerificationCodeSent} ${_phoneController.text}',
          style: const TextStyle(fontSize: 16, color: Colors.grey),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        TextButton.icon(
          onPressed: () {
            _phoneController.clear();
            _phoneOtpController.clear();
            _presenter.resetPhoneNumber();
          },
          icon: const Icon(Icons.edit),
          label: Text(localizations.contactChangePhoneNumber),
        ),
        const SizedBox(height: 16),

        Pinput(
          length: 6,
          controller: _phoneOtpController,
          autofocus: true,
          onCompleted: (pin) => _presenter.verifyOtp(pin),
        ),
        const SizedBox(height: 16),

        if (_presenter.successMessage != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              border: Border.all(color: Colors.green),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              localizations.translateSuccessMessage(_presenter.successMessage!),
              style: TextStyle(color: Colors.green.shade700),
            ),
          ),
          const SizedBox(height: 16),
        ],

        if (_presenter.errorMessage != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              border: Border.all(color: Colors.red),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _presenter.errorMessage!,
              style: TextStyle(color: Colors.red.shade700),
            ),
          ),
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: () {
              _phoneController.clear();
              _phoneOtpController.clear();
              _presenter.resetPhoneNumber();
            },
            icon: const Icon(Icons.edit),
            label: Text(localizations.contactChangePhoneNumber),
          ),
          const SizedBox(height: 16),
        ],

        ElevatedButton(
          onPressed: _presenter.state == ContactVerificationState.verifyingOtp
              ? null
              : () => _presenter.verifyOtp(_phoneOtpController.text.trim()),
          child: Text(
            _presenter.state == ContactVerificationState.verifyingOtp
                ? localizations.contactVerifying
                : localizations.contactVerifyCode,
          ),
        ),
        const SizedBox(height: 16),

        TextButton(
          onPressed: () => _presenter.resendOtp(),
          child: Text(localizations.contactResendCode),
        ),
        ],
      ),
    );
  }

  Widget _buildEmailInput(AppLocalizations localizations) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
        const SizedBox(height: 40),
        const Icon(Icons.email, size: 64, color: Colors.blue),
        const SizedBox(height: 24),
        Text(
          localizations.contactVerifyEmailAddress,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          localizations.contactNextVerifyEmail,
          style: const TextStyle(fontSize: 16, color: Colors.grey),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),

        ResponsiveFormField(
          label: localizations.contactEmailAddress,
          hint: localizations.contactEmailHint,
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          prefixIcon: const Icon(Icons.email),
          onChanged: (value) {},
        ),
        const SizedBox(height: 16),

        if (_presenter.errorMessage != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              border: Border.all(color: Colors.red),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _presenter.errorMessage!,
              style: TextStyle(color: Colors.red.shade700),
            ),
          ),
          const SizedBox(height: 16),
        ],

        ElevatedButton(
          onPressed:
              _presenter.state == ContactVerificationState.sendingEmailOtp
              ? null
              : () => _presenter.sendEmailOtp(_emailController.text.trim()),
          child: Text(
            _presenter.state == ContactVerificationState.sendingEmailOtp
                ? localizations.contactSending
                : localizations.contactSendEmailCode,
          ),
        ),
        ],
      ),
    );
  }

  Widget _buildEmailOtpInput(AppLocalizations localizations) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
        const SizedBox(height: 40),
        const Icon(Icons.mark_email_read, size: 64, color: Colors.blue),
        const SizedBox(height: 24),
        Text(
          localizations.contactVerifyEmailCode,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          '${localizations.contactEnterEmailVerificationCodeSent} ${_emailController.text}',
          style: const TextStyle(fontSize: 16, color: Colors.grey),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        TextButton.icon(
          onPressed: () {
            _emailController.clear();
            _emailOtpController.clear();
            _presenter.resetEmailAddress();
          },
          icon: const Icon(Icons.edit),
          label: Text(localizations.contactChangeEmailAddress),
        ),
        const SizedBox(height: 16),

        Pinput(
          length: 6,
          controller: _emailOtpController,
          autofocus: true,
          onCompleted: (pin) => _presenter.verifyEmailOtp(pin),
        ),
        const SizedBox(height: 16),

        if (_presenter.successMessage != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              border: Border.all(color: Colors.green),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              localizations.translateSuccessMessage(_presenter.successMessage!),
              style: TextStyle(color: Colors.green.shade700),
            ),
          ),
          const SizedBox(height: 16),
        ],

        if (_presenter.errorMessage != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              border: Border.all(color: Colors.red),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _presenter.errorMessage!,
              style: TextStyle(color: Colors.red.shade700),
            ),
          ),
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: () {
              _emailController.clear();
              _emailOtpController.clear();
              _presenter.resetEmailAddress();
            },
            icon: const Icon(Icons.edit),
            label: Text(localizations.contactChangeEmailAddress),
          ),
          const SizedBox(height: 16),
        ],

        ElevatedButton(
          onPressed:
              _presenter.state == ContactVerificationState.verifyingEmailOtp
              ? null
              : () => _presenter.verifyEmailOtp(_emailOtpController.text.trim()),
          child: Text(
            _presenter.state == ContactVerificationState.verifyingEmailOtp
                ? localizations.contactVerifying
                : localizations.contactVerifyEmailCode,
          ),
        ),
        const SizedBox(height: 16),

        TextButton(
          onPressed: () => _presenter.resendEmailOtp(),
          child: Text(localizations.contactResendEmailCode),
        ),
        ],
      ),
    );
  }

  Widget _buildCompletionScreen(AppLocalizations localizations) {
    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
        const Icon(Icons.check_circle, size: 100, color: Colors.green),
        const SizedBox(height: 24),
        Text(
          localizations.contactVerificationComplete,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Text(
          localizations.contactVerificationSuccessMessage,
          style: const TextStyle(fontSize: 16, color: Colors.grey),
          textAlign: TextAlign.center,
        ),
        if (_presenter.state ==
            ContactVerificationState.checkingRegistration) ...[
          const SizedBox(height: 32),
          Text(
            localizations.contactCheckingRegistrationStatus,
            textAlign: TextAlign.center,
          ),
        ],
        ],
      ),
    );
  }
}
