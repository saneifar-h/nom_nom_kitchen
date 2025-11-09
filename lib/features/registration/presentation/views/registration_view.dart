import 'dart:io';
import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/di/service_locator.dart';
import '../presenters/registration_presenter.dart';
import '../../data/models/registration_model.dart';
import '../widgets/common_widgets.dart';
import '../widgets/simple_location_picker_widget.dart';
import '../widgets/image_picker_widget.dart';
import '../../../authentication/presentation/views/auth_view.dart';
import 'terms_conditions_view.dart';
import 'dart:developer' as developer;

class RegistrationView extends StatefulWidget {
  const RegistrationView({super.key});

  @override
  State<RegistrationView> createState() => _RegistrationViewState();
}

class _RegistrationViewState extends State<RegistrationView> {
  late RegistrationPresenter _presenter;
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Controllers for each page
  final _restaurantNameController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _addressController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Additional state
  RestaurantType? _selectedType;
  bool _agreeToTerms = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  List<File> _selectedImages = [];
  LocationModel? _selectedLocation;

  @override
  void initState() {
    super.initState();
    developer.log(
      '🚀 RegistrationView: Initializing registration flow',
      name: 'RegistrationView',
    );
    _presenter = serviceLocator<RegistrationPresenter>();
    _presenter.addListener(_onPresenterStateChange);
    developer.log(
      '✅ RegistrationView: Presenter initialized and listener added',
      name: 'RegistrationView',
    );
  }

  @override
  void dispose() {
    _presenter.removeListener(_onPresenterStateChange);
    _pageController.dispose();
    _restaurantNameController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _addressController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _onPresenterStateChange() {
    if (!mounted) return;

    switch (_presenter.state) {
      case RegistrationState.success:
        _showSuccessDialog();
        break;
      case RegistrationState.error:
        _showErrorMessage(
          _presenter.errorMessage ?? AppLocalizations.of(context).unknownError,
        );
        break;
      default:
        break;
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        final localizations = AppLocalizations.of(context);
        return AlertDialog(
          icon: const Icon(
            Icons.check_circle,
            color: AppColors.success,
            size: 64,
          ),
          title: Text(localizations.registrationSuccessTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(localizations.registrationSuccessMessage),
              const SizedBox(height: AppSizes.marginM),
              if (_presenter.registrationId != null)
                Text(
                  localizations.registrationId(_presenter.registrationId!),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _navigateToLogin();
              },
              child: Text(localizations.next),
            ),
          ],
        );
      },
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

  void _navigateToLogin() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const AuthView()),
    );
  }

  void _nextPage() {
    developer.log(
      '📄 RegistrationView: Attempting to navigate from page $_currentPage to page ${_currentPage + 1}',
      name: 'RegistrationView',
    );

    if (_currentPage < 5) {
      final nextPage = _currentPage + 1;
      developer.log(
        '✅ RegistrationView: Navigation allowed, moving to page $nextPage',
        name: 'RegistrationView',
      );
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      developer.log(
        '⚠️ RegistrationView: Cannot navigate beyond page 5, current page: $_currentPage',
        name: 'RegistrationView',
      );
    }
  }

  void _previousPage() {
    developer.log(
      '📄 RegistrationView: Attempting to navigate back from page $_currentPage to page ${_currentPage - 1}',
      name: 'RegistrationView',
    );

    if (_currentPage > 0) {
      final prevPage = _currentPage - 1;
      developer.log(
        '✅ RegistrationView: Back navigation allowed, moving to page $prevPage',
        name: 'RegistrationView',
      );
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      developer.log(
        '⚠️ RegistrationView: Cannot navigate before page 0, current page: $_currentPage',
        name: 'RegistrationView',
      );
    }
  }

  bool _canProceedFromPage(int page) {
    developer.log(
      '🔍 RegistrationView: Validating page $page (${_getPageTitle(page)})',
      name: 'RegistrationView',
    );

    bool canProceed = false;
    String reason = '';

    switch (page) {
      case 0: // Basic Info
        final hasRestaurantName = _restaurantNameController.text.isNotEmpty;
        final hasFirstName = _firstNameController.text.isNotEmpty;
        final hasLastName = _lastNameController.text.isNotEmpty;
        final hasType = _selectedType != null;
        canProceed =
            hasRestaurantName && hasFirstName && hasLastName && hasType;

        developer.log(
          '📋 Basic Info validation: restaurantName=$hasRestaurantName, firstName=$hasFirstName, lastName=$hasLastName, type=$hasType',
          name: 'RegistrationView',
        );
        if (!canProceed) {
          final localizations = AppLocalizations.of(context);
          List<String> missingFields = [];
          if (!hasRestaurantName)
            missingFields.add(localizations.restaurantName);
          if (!hasFirstName) missingFields.add(localizations.contactFirstName);
          if (!hasLastName) missingFields.add(localizations.contactLastName);
          if (!hasType) missingFields.add(localizations.restaurantType);
          reason = 'Please fill in: ${missingFields.join(', ')}';
        }
        break;

      case 1: // Pictures (Optional)
        canProceed = true; // Always allow proceeding from pictures page
        developer.log(
          '📸 Pictures validation: always allowed (optional)',
          name: 'RegistrationView',
        );
        break;

      case 2: // Account Setup
        final hasUsername = _usernameController.text.isNotEmpty;
        final hasPassword = _passwordController.text.isNotEmpty;
        final hasConfirm = _confirmPasswordController.text.isNotEmpty;
        final passwordsMatch =
            _passwordController.text == _confirmPasswordController.text;
        canProceed = hasUsername && hasPassword && hasConfirm && passwordsMatch;

        developer.log(
          '👤 Account Setup validation: username=$hasUsername, password=$hasPassword, confirm=$hasConfirm, match=$passwordsMatch',
          name: 'RegistrationView',
        );
        if (!canProceed) {
          reason =
              'Missing: ${!hasUsername ? 'username ' : ''}${!hasPassword ? 'password ' : ''}${!hasConfirm ? 'confirm password ' : ''}${!passwordsMatch ? 'passwords do not match' : ''}';
        }
        break;

      case 3: // Location
        final hasLocation = _selectedLocation != null;
        canProceed = hasLocation;

        developer.log(
          '📍 Location validation: hasLocation=$hasLocation',
          name: 'RegistrationView',
        );
        if (!canProceed) {
          reason = 'Missing: location selection';
        }
        break;

      case 4: // Terms
        final hasAgreed = _agreeToTerms;
        canProceed = hasAgreed;

        developer.log(
          '📜 Terms validation: agreed=$hasAgreed',
          name: 'RegistrationView',
        );
        if (!canProceed) {
          reason = 'Missing: terms agreement';
        }
        break;

      default:
        canProceed = false;
        reason = 'Invalid page number';
        developer.log('❌ Invalid page number: $page', name: 'RegistrationView');
    }

    if (canProceed) {
      developer.log('✅ Page $page validation passed', name: 'RegistrationView');
    } else {
      developer.log(
        '❌ Page $page validation failed: $reason',
        name: 'RegistrationView',
      );
    }

    return canProceed;
  }

  Future<void> _submitRegistration() async {
    // TODO: Get verified phone and email from phone verification flow
    // For now using placeholder values since contact info is pre-verified
    final contactPersonName =
        '${_firstNameController.text.trim()} ${_lastNameController.text.trim()}';
    final registration = RegistrationModel(
      restaurantName: _restaurantNameController.text.trim(),
      contactPersonName: contactPersonName,
      emailAddress:
          'verified@email.com', // Placeholder - will be updated to get from verification
      phoneNumber:
          '+1234567890', // Placeholder - will be updated to get from verification
      restaurantAddress: _addressController.text.trim(),
      location: _selectedLocation,
      restaurantType: _selectedType!,
      agreeToTerms: _agreeToTerms,
      username: _usernameController.text.trim(),
      password: _passwordController.text,
      imagePaths: _selectedImages.map((file) => file.path).toList(),
    );

    // Submit through presenter with the registration data
    await _presenter.submitRegistration(registration);
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.registrationTitleWithStep(_currentPage + 1)),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textOnPrimary,
        elevation: 0,
      ),
      body: LoadingOverlay(
        isLoading: _presenter.state == RegistrationState.loading,
        loadingText: AppLocalizations.of(context).loading,
        child: ResponsiveContainer(
          child: Column(
            children: [
              // Progress indicator
              Container(
                padding: const EdgeInsets.all(AppSizes.paddingM),
                color: AppColors.primaryLight.withOpacity(0.1),
                child: Column(
                  children: [
                    SmoothPageIndicator(
                      controller: _pageController,
                      count: 5,
                      effect: WormEffect(
                        dotColor: AppColors.divider,
                        activeDotColor: AppColors.primary,
                        dotHeight: 8,
                        dotWidth: 8,
                        spacing: 16,
                      ),
                    ),
                    const SizedBox(height: AppSizes.marginS),
                    Text(
                      _getPageTitle(_currentPage),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              // Page content
              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (page) {
                    developer.log(
                      '📱 RegistrationView: Page changed from $_currentPage to $page (${_getPageTitle(page)})',
                      name: 'RegistrationView',
                    );
                    setState(() {
                      _currentPage = page;
                    });
                    developer.log(
                      '✅ RegistrationView: State updated, current page is now $_currentPage',
                      name: 'RegistrationView',
                    );
                  },
                  children: [
                    _buildBasicInfoPage(localizations),
                    _buildPicturesPage(localizations),
                    _buildAccountSetupPage(localizations),
                    _buildLocationAndImagesPage(localizations),
                    _buildTermsPage(localizations),
                  ],
                ),
              ),

              // Navigation buttons
              Container(
                padding: const EdgeInsets.all(AppSizes.paddingM),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    if (_currentPage > 0)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _previousPage,
                          child: Text(localizations.back),
                        ),
                      ),

                    if (_currentPage > 0)
                      const SizedBox(width: AppSizes.marginM),

                    Expanded(
                      flex: _currentPage == 0 ? 1 : 2,
                      child: ElevatedButton(
                        onPressed: _canProceedFromPage(_currentPage)
                            ? (_currentPage == 5
                                  ? _submitRegistration
                                  : _nextPage)
                            : null,
                        child: Text(
                          _currentPage == 5
                              ? localizations.submitRegistration
                              : localizations.next,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getPageTitle(int page) {
    final localizations = AppLocalizations.of(context);
    switch (page) {
      case 0:
        return localizations.registrationBasicInformation;
      case 1:
        return localizations.registrationPicturesOptional;
      case 2:
        return localizations.registrationAccountSetup;
      case 3:
        return localizations.registrationLocation;
      case 4:
        return localizations.registrationTermsConditions;
      default:
        return '';
    }
  }

  Widget _buildBasicInfoPage(AppLocalizations localizations) {
    developer.log(
      '🏗️ RegistrationView: Building Basic Info page (Page 0)',
      name: 'RegistrationView',
    );
    final localizations = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            localizations.tellUsAboutRestaurant,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSizes.marginL),

          ResponsiveFormField(
            label: localizations.restaurantName,
            hint: localizations.restaurantNameHint,
            controller: _restaurantNameController,
            prefixIcon: const Icon(Icons.store),
            onChanged: (value) => setState(() {}),
          ),
          const SizedBox(height: AppSizes.marginM),

          // Contact Person Name Fields
          Row(
            children: [
              Expanded(
                child: ResponsiveFormField(
                  label: localizations.contactFirstName,
                  hint: localizations.contactFirstNameHint,
                  controller: _firstNameController,
                  prefixIcon: const Icon(Icons.person),
                  onChanged: (value) => setState(() {}),
                ),
              ),
              const SizedBox(width: AppSizes.marginM),
              Expanded(
                child: ResponsiveFormField(
                  label: localizations.contactLastName,
                  hint: localizations.contactLastNameHint,
                  controller: _lastNameController,
                  prefixIcon: const Icon(Icons.person_outline),
                  onChanged: (value) => setState(() {}),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.marginM),

          ResponsiveDropdownField<RestaurantType>(
            label: localizations.restaurantType,
            hint: localizations.restaurantTypeHint,
            value: _selectedType,
            items: _buildRestaurantTypeItems(),
            onChanged: (value) {
              setState(() {
                _selectedType = value;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLocationAndImagesPage(AppLocalizations localizations) {
    developer.log(
      '🏗️ RegistrationView: Building Location page (Page 4)',
      name: 'RegistrationView',
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            localizations.registrationRestaurantLocation,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSizes.marginS),

          Text(
            localizations.registrationLocationDescription,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),

          const SizedBox(height: AppSizes.marginL),

          SimpleLocationPickerWidget(
            onLocationSelected: (lat, lng, address) {
              developer.log(
                '📍 RegistrationView: Location selected - lat: $lat, lng: $lng, address: $address',
                name: 'RegistrationView',
              );
              setState(() {
                _selectedLocation = LocationModel(
                  latitude: lat,
                  longitude: lng,
                  address: address,
                );
                // Automatically fill address field
                _addressController.text = address;
              });
              developer.log(
                '✅ RegistrationView: Location model created and address field updated',
                name: 'RegistrationView',
              );
            },
            initialLatitude: _selectedLocation?.latitude,
            initialLongitude: _selectedLocation?.longitude,
            initialAddress: _selectedLocation?.address,
          ),

          if (_selectedLocation != null) ...[
            const SizedBox(height: AppSizes.marginL),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.paddingM),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: AppColors.primary),
                        const SizedBox(width: AppSizes.marginS),
                        Text(
                          localizations.registrationSelectedLocation,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSizes.marginS),
                    Text(
                      _selectedLocation!.address,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSizes.marginXS),
                    Text(
                      'Lat: ${_selectedLocation!.latitude.toStringAsFixed(6)}, '
                      'Lng: ${_selectedLocation!.longitude.toStringAsFixed(6)}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPicturesPage(AppLocalizations localizations) {
    developer.log(
      '🏗️ RegistrationView: Building Pictures page (Page 2)',
      name: 'RegistrationView',
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            localizations.registrationRestaurantPhotos,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSizes.marginS),

          Text(
            localizations.registrationPhotosDescription,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),

          const SizedBox(height: AppSizes.marginL),

          ImagePickerWidget(
            onImagesSelected: (images) {
              setState(() {
                _selectedImages = images;
              });
            },
            initialImages: _selectedImages,
            maxImages: 5,
          ),

          if (_selectedImages.isEmpty) ...[
            const SizedBox(height: AppSizes.marginL),
            Card(
              color: AppColors.info.withOpacity(0.1),
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.paddingM),
                child: Column(
                  children: [
                    const Icon(Icons.info_outline, color: AppColors.info),
                    const SizedBox(height: AppSizes.marginS),
                    Text(
                      localizations.registrationOptionalStepTitle,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.info,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppSizes.marginXS),
                    Text(
                      localizations.registrationOptionalStepMessage,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAccountSetupPage(AppLocalizations localizations) {
    developer.log(
      '🏗️ RegistrationView: Building Account Setup page (Page 3)',
      name: 'RegistrationView',
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            localizations.registrationCreateAccount,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSizes.marginL),

          ResponsiveFormField(
            label: localizations.registrationUsername,
            hint: localizations.registrationUsernameHint,
            controller: _usernameController,
            prefixIcon: const Icon(Icons.account_circle),
            onChanged: (value) => setState(() {}),
          ),
          const SizedBox(height: AppSizes.marginM),

          ResponsiveFormField(
            label: localizations.registrationPassword,
            hint: localizations.registrationPasswordHint,
            controller: _passwordController,
            obscureText: _obscurePassword,
            prefixIcon: const Icon(Icons.lock),
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility : Icons.visibility_off,
              ),
              onPressed: () {
                setState(() {
                  _obscurePassword = !_obscurePassword;
                });
              },
            ),
            onChanged: (value) => setState(() {}),
          ),
          const SizedBox(height: AppSizes.marginM),

          ResponsiveFormField(
            label: localizations.registrationConfirmPassword,
            hint: localizations.registrationConfirmPasswordHint,
            controller: _confirmPasswordController,
            obscureText: _obscureConfirmPassword,
            prefixIcon: const Icon(Icons.lock_outline),
            errorText:
                _confirmPasswordController.text.isNotEmpty &&
                    _passwordController.text != _confirmPasswordController.text
                ? localizations.registrationPasswordsDoNotMatch
                : null,
            suffixIcon: IconButton(
              icon: Icon(
                _obscureConfirmPassword
                    ? Icons.visibility
                    : Icons.visibility_off,
              ),
              onPressed: () {
                setState(() {
                  _obscureConfirmPassword = !_obscureConfirmPassword;
                });
              },
            ),
            onChanged: (value) => setState(() {}),
          ),
        ],
      ),
    );
  }

  Widget _buildTermsPage(AppLocalizations localizations) {
    developer.log(
      '🏗️ RegistrationView: Building Terms & Conditions page (Page 5)',
      name: 'RegistrationView',
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            localizations.registrationTermsAndConditions,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSizes.marginL),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.paddingM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.description, color: AppColors.primary),
                      const SizedBox(width: AppSizes.marginS),
                      Text(
                        localizations.registrationReviewTerms,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.marginM),

                  Text(
                    localizations.registrationTermsAndConditionsDescription,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),

                  const SizedBox(height: AppSizes.marginM),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) =>
                                const TermsAndConditionsView(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.open_in_new),
                      label: Text(localizations.registrationReadFullTerms),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppSizes.marginL),

          AppCheckbox(
            value: _agreeToTerms,
            onChanged: (value) {
              setState(() {
                _agreeToTerms = value ?? false;
              });
            },
            text: localizations.registrationAgreeToTerms,
          ),

          const SizedBox(height: AppSizes.marginL),

          if (AppConstants.isDemoMode)
            Card(
              color: AppColors.info.withOpacity(0.1),
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.paddingM),
                child: Column(
                  children: [
                    const Icon(Icons.info_outline, color: AppColors.info),
                    const SizedBox(height: AppSizes.marginS),
                    Text(
                      localizations.registrationDemoModeTitle,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.info,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppSizes.marginXS),
                    Text(
                      localizations.registrationDemoModeMessage,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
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
    );
  }

  List<DropdownMenuItem<RestaurantType>> _buildRestaurantTypeItems() {
    final localizations = AppLocalizations.of(context);

    return RestaurantType.values.map((type) {
      String label;
      switch (type) {
        case RestaurantType.cafe:
          label = localizations.getRestaurantType('cafe');
          break;
        case RestaurantType.restaurant:
          label = localizations.getRestaurantType('restaurant');
          break;
        case RestaurantType.foodTruck:
          label = localizations.getRestaurantType('food_truck');
          break;
        case RestaurantType.fastFood:
          label = localizations.getRestaurantType('fast_food');
          break;
        case RestaurantType.fineDining:
          label = localizations.getRestaurantType('fine_dining');
          break;
      }

      return DropdownMenuItem<RestaurantType>(value: type, child: Text(label));
    }).toList();
  }
}
