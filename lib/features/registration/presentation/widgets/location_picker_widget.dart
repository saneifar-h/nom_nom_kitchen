import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../../core/constants/app_constants.dart';
import '../widgets/common_widgets.dart';

class LocationPickerWidget extends StatefulWidget {
  final Function(double lat, double lng, String address) onLocationSelected;
  final double? initialLatitude;
  final double? initialLongitude;
  final String? initialAddress;

  const LocationPickerWidget({
    super.key,
    required this.onLocationSelected,
    this.initialLatitude,
    this.initialLongitude,
    this.initialAddress,
  });

  @override
  State<LocationPickerWidget> createState() => _LocationPickerWidgetState();
}

class _LocationPickerWidgetState extends State<LocationPickerWidget> {
  final TextEditingController _addressController = TextEditingController();
  GoogleMapController? _mapController;
  bool _isLoading = false;
  String? _selectedAddress;
  double? _selectedLat;
  double? _selectedLng;
  Set<Marker> _markers = {};

  // Default location (you can change this to your preferred default)
  static const CameraPosition _defaultPosition = CameraPosition(
    target: LatLng(37.42796133580664, -122.085749655962),
    zoom: 14.0,
  );

  @override
  void initState() {
    super.initState();
    if (widget.initialAddress != null) {
      _addressController.text = widget.initialAddress!;
      _selectedAddress = widget.initialAddress;
      _selectedLat = widget.initialLatitude;
      _selectedLng = widget.initialLongitude;
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showError(
          'Location services are disabled. Please enable location services.',
        );
        return;
      }

      // Check location permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _showError(
            'Location permissions are denied. Please grant location access.',
          );
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _showError(
          'Location permissions are permanently denied. Please enable them in app settings.',
        );
        return;
      }

      // Get current position with timeout
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      // Get address from coordinates
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      String address = 'Unknown location';
      if (placemarks.isNotEmpty) {
        final placemark = placemarks.first;
        address = _formatAddress(placemark);
      }

      setState(() {
        _selectedLat = position.latitude;
        _selectedLng = position.longitude;
        _selectedAddress = address;
        _addressController.text = address;
      });

      // Update map camera and marker
      _updateMapLocation(position.latitude, position.longitude, address);

      widget.onLocationSelected(position.latitude, position.longitude, address);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Current location detected successfully!'),
          backgroundColor: AppColors.success,
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      String errorMessage = 'Failed to get current location';
      if (e.toString().contains('timeout')) {
        errorMessage = 'Location request timed out. Please try again.';
      } else if (e.toString().contains('network')) {
        errorMessage = 'Network error. Please check your internet connection.';
      } else {
        errorMessage = 'Failed to get current location: ${e.toString()}';
      }
      _showError(errorMessage);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _searchAddress() async {
    final address = _addressController.text.trim();
    if (address.isEmpty) {
      _showError('Please enter an address to search');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      List<Location> locations = await locationFromAddress(address).timeout(
        const Duration(seconds: 10),
        onTimeout: () => throw Exception('Search request timed out'),
      );

      if (locations.isNotEmpty) {
        final location = locations.first;

        // Get detailed address
        List<Placemark> placemarks = await placemarkFromCoordinates(
          location.latitude,
          location.longitude,
        );

        String formattedAddress = address;
        if (placemarks.isNotEmpty) {
          formattedAddress = _formatAddress(placemarks.first);
        }

        setState(() {
          _selectedLat = location.latitude;
          _selectedLng = location.longitude;
          _selectedAddress = formattedAddress;
          _addressController.text = formattedAddress;
        });

        // Update map camera and marker
        _updateMapLocation(
          location.latitude,
          location.longitude,
          formattedAddress,
        );

        widget.onLocationSelected(
          location.latitude,
          location.longitude,
          formattedAddress,
        );

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Address found successfully!'),
            backgroundColor: AppColors.success,
            duration: Duration(seconds: 2),
          ),
        );
      } else {
        _showError('Address not found. Please try a different search term.');
      }
    } catch (e) {
      String errorMessage = 'Failed to search address';
      if (e.toString().contains('timeout')) {
        errorMessage = 'Search request timed out. Please try again.';
      } else if (e.toString().contains('network')) {
        errorMessage = 'Network error. Please check your internet connection.';
      } else {
        errorMessage =
            'Failed to search address. Please try a different search term.';
      }
      _showError(errorMessage);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  String _formatAddress(Placemark placemark) {
    final components = <String>[];

    // Add components in order of importance, checking for null/empty values
    if (placemark.street?.isNotEmpty == true) {
      components.add(placemark.street!);
    }
    if (placemark.subLocality?.isNotEmpty == true) {
      components.add(placemark.subLocality!);
    }
    if (placemark.locality?.isNotEmpty == true) {
      components.add(placemark.locality!);
    }
    if (placemark.administrativeArea?.isNotEmpty == true) {
      components.add(placemark.administrativeArea!);
    }
    if (placemark.postalCode?.isNotEmpty == true) {
      components.add(placemark.postalCode!);
    }
    if (placemark.country?.isNotEmpty == true) {
      components.add(placemark.country!);
    }

    // If no components found, return a fallback
    if (components.isEmpty) {
      return 'Unknown location';
    }

    return components.join(', ');
  }

  void _updateMapLocation(double lat, double lng, String address) {
    final position = LatLng(lat, lng);

    if (mounted) {
      setState(() {
        _markers = {
          Marker(
            markerId: const MarkerId('selected_location'),
            position: position,
            infoWindow: InfoWindow(
              title: 'Restaurant Location',
              snippet: address,
            ),
          ),
        };
      });
    }

    // Move camera to new position with safety checks
    if (_mapController != null && mounted) {
      try {
        _mapController!.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(target: position, zoom: 15.0),
          ),
        );
      } catch (e) {
        // Ignore camera animation errors during layout
        print('Camera animation error (safe to ignore): $e');
      }
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    if (!mounted) return;

    _mapController = controller;

    // If we have initial location, set it after a small delay to ensure map is ready
    if (widget.initialLatitude != null && widget.initialLongitude != null) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted && _mapController != null) {
          _updateMapLocation(
            widget.initialLatitude!,
            widget.initialLongitude!,
            widget.initialAddress ?? 'Selected location',
          );
        }
      });
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Restaurant Location',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSizes.marginM),

            // Address input field with search
            Row(
              children: [
                Expanded(
                  child: ResponsiveFormField(
                    label: 'Search Address',
                    hint: 'Enter restaurant address',
                    controller: _addressController,
                    prefixIcon: const Icon(Icons.search),
                    onChanged: (value) {
                      // You can implement auto-search here if needed
                    },
                  ),
                ),
                const SizedBox(width: AppSizes.marginS),
                ElevatedButton(
                  onPressed: _isLoading ? null : _searchAddress,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.paddingM,
                      vertical: 12,
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : const Text('Search'),
                ),
              ],
            ),

            const SizedBox(height: AppSizes.marginM),

            // Current location button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _isLoading ? null : _getCurrentLocation,
                icon: _isLoading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.my_location),
                label: Text(
                  _isLoading ? 'Getting Location...' : 'Use Current Location',
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),

            const SizedBox(height: AppSizes.marginM),

            // Interactive Google Map
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSizes.radiusM),
                border: Border.all(color: AppColors.divider),
              ),
              clipBehavior: Clip.antiAlias,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth <= 0 || constraints.maxHeight <= 0) {
                    return Container(
                      color: AppColors.background,
                      child: const Center(child: CircularProgressIndicator()),
                    );
                  }

                  return GoogleMap(
                    onMapCreated: _onMapCreated,
                    initialCameraPosition:
                        _selectedLat != null && _selectedLng != null
                        ? CameraPosition(
                            target: LatLng(_selectedLat!, _selectedLng!),
                            zoom: 15.0,
                          )
                        : _defaultPosition,
                    markers: _markers,
                    onTap: (LatLng position) async {
                      // Allow user to tap on map to select location
                      setState(() {
                        _isLoading = true;
                      });

                      try {
                        List<Placemark> placemarks =
                            await placemarkFromCoordinates(
                              position.latitude,
                              position.longitude,
                            );

                        String address = 'Selected location';
                        if (placemarks.isNotEmpty) {
                          address = _formatAddress(placemarks.first);
                        }

                        setState(() {
                          _selectedLat = position.latitude;
                          _selectedLng = position.longitude;
                          _selectedAddress = address;
                          _addressController.text = address;
                        });

                        _updateMapLocation(
                          position.latitude,
                          position.longitude,
                          address,
                        );
                        widget.onLocationSelected(
                          position.latitude,
                          position.longitude,
                          address,
                        );

                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Location selected from map!'),
                            backgroundColor: AppColors.success,
                            duration: Duration(seconds: 2),
                          ),
                        );
                      } catch (e) {
                        _showError(
                          'Failed to get address for selected location',
                        );
                      } finally {
                        if (mounted) {
                          setState(() {
                            _isLoading = false;
                          });
                        }
                      }
                    },
                    myLocationEnabled: true,
                    myLocationButtonEnabled:
                        false, // We have our own current location button
                    zoomControlsEnabled: true,
                    mapType: MapType.normal,
                    buildingsEnabled: true,
                    compassEnabled: true,
                    rotateGesturesEnabled: true,
                    scrollGesturesEnabled: true,
                    tiltGesturesEnabled: true,
                    zoomGesturesEnabled: true,
                  );
                },
              ),
            ),

            const SizedBox(height: AppSizes.marginS),

            // Map instructions
            Container(
              padding: const EdgeInsets.all(AppSizes.paddingS),
              decoration: BoxDecoration(
                color: AppColors.info.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppSizes.radiusS),
                border: Border.all(color: AppColors.info.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline,
                    color: AppColors.info,
                    size: 16,
                  ),
                  const SizedBox(width: AppSizes.marginXS),
                  Expanded(
                    child: Text(
                      'Tap anywhere on the map to select your restaurant location',
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: AppColors.info),
                    ),
                  ),
                ],
              ),
            ),

            if (_selectedAddress != null) ...[
              const SizedBox(height: AppSizes.marginM),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSizes.paddingM),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppSizes.radiusM),
                  border: Border.all(color: AppColors.success.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.check_circle,
                          color: AppColors.success,
                          size: 20,
                        ),
                        const SizedBox(width: AppSizes.marginS),
                        Text(
                          'Selected Location',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.success,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSizes.marginXS),
                    Text(
                      _selectedAddress!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
