import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'dart:developer' as developer;

enum LocationPickerState { initial, loading, success, error }

class LocationPickerPresenter extends ChangeNotifier {
  LocationPickerState _state = LocationPickerState.initial;
  String? _errorMessage;
  String? _selectedAddress;
  LatLng? _selectedLatLng;
  bool _isLoading = false;
  
  // Callback for camera movement
  Function(LatLng, double)? _onLocationSelected;

  // Getters
  LocationPickerState get state => _state;
  String? get errorMessage => _errorMessage;
  String? get selectedAddress => _selectedAddress;
  LatLng? get selectedLatLng => _selectedLatLng;
  bool get isLoading => _isLoading;

  void setCameraCallback(Function(LatLng, double) callback) {
    _onLocationSelected = callback;
  }

  Future<void> onMapTapped(LatLng latLng) async {
    developer.log(
      '🗺️ LocationPickerPresenter: Map tapped at $latLng',
      name: 'LocationPickerPresenter',
    );
    _setLoading(true);
    try {
      final address = await _getAddressFromLatLng(latLng);
      _selectedAddress = address;
      _selectedLatLng = latLng;
      _setState(LocationPickerState.success);
    } catch (e) {
      _setError('error_no_address_for_location');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> getCurrentLocation({bool zoom = false}) async {
    developer.log(
      '🎯 LocationPickerPresenter: Starting current location request',
      name: 'LocationPickerPresenter',
    );
    _setLoading(true);

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _setError('error_services_disabled');
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _setError('error_permissions_denied');
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _setError('error_permissions_denied_forever');
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      
      final latLng = LatLng(position.latitude, position.longitude);
      final address = await _getAddressFromLatLng(latLng);

      _selectedAddress = address;
      _selectedLatLng = latLng;
      _setState(LocationPickerState.success);
      _setSuccess('success_location_detected');
      
      // Move camera if callback is set and zoom is requested
      if (zoom && _onLocationSelected != null) {
        _onLocationSelected!(latLng, 15.0);
      }

    } catch (e) {
      developer.log(
        '❌ LocationPickerPresenter: Error getting current location: $e',
        name: 'LocationPickerPresenter',
      );
      _setError('error_failed_to_get_location');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> searchAddress(String address) async {
    if (address.isEmpty) {
      _setError('error_no_address');
      return;
    }

    _setLoading(true);

    try {
      List<Location> locations = await locationFromAddress(address);
      if (locations.isNotEmpty) {
        final location = locations.first;
        final latLng = LatLng(location.latitude, location.longitude);
        final formattedAddress = await _getAddressFromLatLng(latLng);

        _selectedAddress = formattedAddress;
        _selectedLatLng = latLng;
        _setState(LocationPickerState.success);
        _setSuccess('success_address_found');
        
        // Move camera to new location
        if (_onLocationSelected != null) {
          _onLocationSelected!(latLng, 15.0);
        }
      } else {
        _setError('error_not_found');
      }
    } catch (e) {
      developer.log(
        '❌ LocationPickerPresenter: Address search error: $e',
        name: 'LocationPickerPresenter',
      );
      _setError('error_search_failed');
    } finally {
      _setLoading(false);
    }
  }

  Future<String> _getAddressFromLatLng(LatLng latLng) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        latLng.latitude,
        latLng.longitude,
      );
      if (placemarks.isNotEmpty) {
        return _formatAddress(placemarks.first);
      }
    } catch (e) {
      developer.log('Error getting address from latlng: $e', name: 'LocationPickerPresenter');
    }
    return 'Unnamed Road';
  }

  String _formatAddress(Placemark placemark) {
    return [
      placemark.street,
      placemark.locality,
      placemark.administrativeArea,
      placemark.postalCode,
      placemark.country,
    ].where((s) => s != null && s.isNotEmpty).join(', ');
  }

  void _setState(LocationPickerState state) {
    _state = state;
    notifyListeners();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String errorKey) {
    _errorMessage = errorKey;
    _state = LocationPickerState.error;
    notifyListeners();
  }

  void _setSuccess(String successKey) {
    _errorMessage = null;
    _state = LocationPickerState.success;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void setInitialLocation(double latitude, double longitude, String address) {
    _selectedLatLng = LatLng(latitude, longitude);
    _selectedAddress = address;
    _setState(LocationPickerState.success);
  }
}
