# Nom Nom Kitchen - Restaurant Management System

A Flutter application built following MVP (Model-View-Presenter) architecture with multi-language support, RTL/LTR design, and comprehensive testing.

## 🏗️ Architecture Overview

This application follows **MVP (Model-View-Presenter)** pattern with **Clean Architecture** principles:

### 📁 Project Structure

```
lib/
├── core/                          # Core application components
│   ├── constants/                 # App constants and colors
│   ├── di/                       # Dependency injection (Service Locator)
│   ├── localization/             # Internationalization support
│   └── utils/                    # Utility functions and helpers
├── features/                     # Feature-based organization
│   ├── authentication/           # Login/logout functionality
│   │   ├── data/
│   │   │   ├── models/           # Data models (DTOs)
│   │   │   └── repositories/     # Data sources and repositories
│   │   ├── domain/
│   │   │   └── services/         # Business logic services
│   │   └── presentation/
│   │       ├── presenters/       # MVP presenters
│   │       ├── views/            # UI screens
│   │       └── widgets/          # Reusable UI components
│   └── registration/             # Restaurant registration
│       ├── data/
│       ├── domain/
│       └── presentation/
└── main.dart                     # Application entry point

test/                             # Unit tests
├── features/
│   ├── authentication/
│   │   └── presenters/          # Presenter unit tests
│   └── registration/
│       └── presenters/          # Presenter unit tests
```

## 🌟 Key Features Implemented

### ✅ MVP Architecture
- **Model**: Data models with JSON serialization support
- **View**: Responsive Flutter widgets independent from business logic
- **Presenter**: Business logic layer that controls the view and manages state

### ✅ Multi-Language Support
- English (LTR) and Arabic (RTL) localization
- JSON-based translation files in `assets/locales/`
- Dynamic text direction based on selected language
- Comprehensive translation coverage for all UI elements

### ✅ Responsive Design
- Mobile, tablet, and desktop responsive layouts
- Portrait and landscape orientation support
- Adaptive padding, font sizes, and component sizing
- Responsive grid systems and breakpoints

### ✅ Service Locator Pattern
- Centralized dependency injection using `GetIt`
- Easy switching between real and demo implementations
- Mockable services for testing

### ✅ Demo Mode Support
- Demo repositories that simulate API calls
- Switch between real and demo modes via configuration
- Perfect for testing UI without backend dependencies

### ✅ Comprehensive Testing
- Unit tests for all presenters
- Mockito for service mocking
- Test coverage for business logic validation
- Automated test generation with build_runner

## 🎯 Registration Page Features

The registration page includes all requested fields:

### 📝 Form Fields
- **Restaurant Name** - Text field with validation
- **Contact Person Name** - Text field with validation  
- **Email Address** - Email validation included
- **Phone Number** - Phone format validation
- **Restaurant Address** - Multi-line text field
- **Restaurant Type** - Dropdown with options:
  - Cafe
  - Restaurant
  - Food Truck
  - Fast Food
  - Fine Dining
- **Terms & Conditions** - Checkbox with validation

### ✅ Form Validation
- Real-time field validation
- Comprehensive error messages
- Form submission only enabled when all fields are valid
- Localized validation messages

### 🎨 UI/UX Features
- Loading states with overlay
- Success/error feedback
- Responsive card-based layout
- RTL/LTR support for all form elements

## 🔐 Authentication Features

### 📱 Login Page
- Username and password fields
- Input validation
- Loading states
- Error handling with retry options
- "Forgot Password" placeholder

### 🔄 App Flow
1. **Splash Screen** - Animated loading with app branding
2. **Registration Check** - Determines if app is already registered
3. **Registration Flow** - If not registered, shows registration form
4. **Login Flow** - If registered, shows login form
5. **Main App** - Placeholder for post-authentication screens

## 🛠️ Technical Implementation

### 📦 Dependencies
- **State Management**: ChangeNotifier for MVP presenters
- **Dependency Injection**: GetIt service locator
- **Localization**: flutter_localizations
- **Responsive Design**: responsive_framework + custom utilities
- **HTTP**: dio (prepared for API integration)
- **Storage**: shared_preferences (for local data)
- **Testing**: mockito + build_runner
- **Validation**: Built-in validators with localization

### 🧪 Testing Strategy
- **Unit Tests**: All presenters covered with comprehensive test cases
- **Mocking**: Service layer mocked for isolated testing
- **Coverage**: Business logic validation, state management, error handling

### 🌍 Internationalization
- **Supported Languages**: English (en_US), Arabic (ar_SA)
- **RTL Support**: Automatic text direction and layout adaptation
- **Translation Files**: JSON structure for easy maintenance
- **Helper Methods**: Convenient access to translations in code

### 📱 Responsive Design
- **Breakpoints**: Mobile (<600px), Tablet (600-1024px), Desktop (>1024px)
- **Adaptive Elements**: Padding, font sizes, button heights, form layouts
- **Orientation Support**: Portrait and landscape optimized layouts

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.9.2+
- Dart SDK
- Windows Developer Mode (for Windows development)

### Setup
1. Clone the repository
2. Run `flutter pub get` to install dependencies
3. Run `dart run build_runner build` to generate code
4. Run `flutter test` to verify tests pass
5. Run `flutter run` to start the application

### Demo Mode
The application is configured to run in demo mode by default, allowing you to test all functionality without backend services.

To switch modes, modify `AppConstants.isDemoMode` in `lib/core/constants/app_constants.dart`

## 🔄 Next Steps

The foundation is now complete. Next implementations would include:

1. **Main Dashboard** - Post-authentication screens
2. **Menu Management** - Restaurant menu CRUD operations  
3. **Order Management** - Order processing system
4. **Inventory Management** - Stock tracking
5. **Analytics Dashboard** - Business insights
6. **Real API Integration** - Replace demo repositories
7. **Push Notifications** - Real-time updates
8. **Offline Support** - Local data caching

Each new feature would follow the same MVP pattern established here, ensuring consistent architecture and testability throughout the application.
