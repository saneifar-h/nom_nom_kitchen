import 'package:equatable/equatable.dart';

enum RestaurantType { cafe, restaurant, foodTruck, fastFood, fineDining }

class LocationModel extends Equatable {
  final double latitude;
  final double longitude;
  final String address;

  const LocationModel({
    required this.latitude,
    required this.longitude,
    required this.address,
  });

  @override
  List<Object> get props => [latitude, longitude, address];
}

class RegistrationModel extends Equatable {
  final String restaurantName;
  final String contactPersonName;
  final String emailAddress;
  final String phoneNumber;
  final String restaurantAddress;
  final LocationModel? location;
  final RestaurantType restaurantType;
  final bool agreeToTerms;
  final DateTime? submittedAt;
  final String? registrationId;
  final String username;
  final String password;
  final List<String> imagePaths;

  const RegistrationModel({
    required this.restaurantName,
    required this.contactPersonName,
    required this.emailAddress,
    required this.phoneNumber,
    required this.restaurantAddress,
    this.location,
    required this.restaurantType,
    required this.agreeToTerms,
    this.submittedAt,
    this.registrationId,
    required this.username,
    required this.password,
    this.imagePaths = const [],
  });

  RegistrationModel copyWith({
    String? restaurantName,
    String? contactPersonName,
    String? emailAddress,
    String? phoneNumber,
    String? restaurantAddress,
    LocationModel? location,
    RestaurantType? restaurantType,
    bool? agreeToTerms,
    DateTime? submittedAt,
    String? registrationId,
    String? username,
    String? password,
    List<String>? imagePaths,
  }) {
    return RegistrationModel(
      restaurantName: restaurantName ?? this.restaurantName,
      contactPersonName: contactPersonName ?? this.contactPersonName,
      emailAddress: emailAddress ?? this.emailAddress,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      restaurantAddress: restaurantAddress ?? this.restaurantAddress,
      location: location ?? this.location,
      restaurantType: restaurantType ?? this.restaurantType,
      agreeToTerms: agreeToTerms ?? this.agreeToTerms,
      submittedAt: submittedAt ?? this.submittedAt,
      registrationId: registrationId ?? this.registrationId,
      username: username ?? this.username,
      password: password ?? this.password,
      imagePaths: imagePaths ?? this.imagePaths,
    );
  }

  @override
  List<Object?> get props => [
    restaurantName,
    contactPersonName,
    emailAddress,
    phoneNumber,
    restaurantAddress,
    location,
    restaurantType,
    agreeToTerms,
    submittedAt,
    registrationId,
    username,
    password,
    imagePaths,
  ];
}
