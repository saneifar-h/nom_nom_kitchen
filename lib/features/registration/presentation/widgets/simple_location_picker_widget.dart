import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as latlong;
import 'package:nom_nom_kitchen/core/constants/app_constants.dart';
import 'package:nom_nom_kitchen/core/localization/app_localizations.dart';
import 'package:nom_nom_kitchen/features/registration/presentation/presenters/location_picker_presenter.dart';
import 'caching_tile_provider.dart';

class SimpleLocationPickerWidget extends StatefulWidget {
  final Function(double lat, double lng, String address) onLocationSelected;
  final double? initialLatitude;
  final double? initialLongitude;
  final String? initialAddress;

  const SimpleLocationPickerWidget({
    super.key,
    required this.onLocationSelected,
    this.initialLatitude,
    this.initialLongitude,
    this.initialAddress,
  });

  @override
  State<SimpleLocationPickerWidget> createState() =>
      _SimpleLocationPickerWidgetState();
}

class _SimpleLocationPickerWidgetState extends State<SimpleLocationPickerWidget> {
  final TextEditingController _addressController = TextEditingController();
  final MapController _mapController = MapController();
  late final LocationPickerPresenter _presenter;
  final List<Marker> _markers = [];

  static final latlong.LatLng _defaultInitialLocation =
      latlong.LatLng(37.7749, -122.4194); // San Francisco

  @override
  void initState() {
    super.initState();
    _presenter = LocationPickerPresenter();
    
    // Set the camera callback for location changes
    _presenter.setCameraCallback((latLng, zoom) {
      _moveCamera(latLng, zoom: zoom);
    });
    
    if (widget.initialLatitude != null && widget.initialLongitude != null) {
      _presenter.setInitialLocation(
        widget.initialLatitude!,
        widget.initialLongitude!,
        widget.initialAddress ?? '',
      );
      _addressController.text = widget.initialAddress ?? '';
      _updateMarkers();
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    _presenter.dispose();
    super.dispose();
  }

  void _updateMarkers() {
    _markers.clear();
    if (_presenter.selectedLatLng != null) {
      _markers.add(
        Marker(
          width: 80.0,
          height: 80.0,
          point: _presenter.selectedLatLng!,
          child: const Icon(
            Icons.location_pin,
            color: Colors.red,
            size: 40.0,
          ),
        ),
      );
    }
  }

  void _notifyLocationSelected() {
    if (_presenter.selectedLatLng != null && _presenter.selectedAddress != null) {
      widget.onLocationSelected(
        _presenter.selectedLatLng!.latitude,
        _presenter.selectedLatLng!.longitude,
        _presenter.selectedAddress ?? '',
      );
    }
  }

  void _moveCamera(latlong.LatLng target, {double zoom = 15.0}) {
    _mapController.move(target, zoom);
  }

  String _getLabel(AppLocalizations localizations, String key, String fallback) {
    try {
      final translated = localizations.translate(key);
      // If translate returns the key itself (which starts with the key path), use fallback
      if (translated == key) {
        return fallback;
      }
      return translated;
    } catch (e) {
      return fallback;
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return ListenableBuilder(
      listenable: _presenter,
      builder: (context, _) {
        // Update markers when presenter state changes
        _updateMarkers();

        // Schedule the callback after the build to avoid setState during build
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _notifyLocationSelected();
        });

        return Card(
          elevation: 2,
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSizes.paddingM),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _addressController,
                      decoration: InputDecoration(
                        labelText: _getLabel(localizations, 'registration.location_picker.search_address', 'Search Address'),
                        hintText: _getLabel(localizations, 'registration.location_picker.search_hint', 'Enter address or place name'),
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.send),
                          onPressed: _presenter.isLoading
                              ? null
                              : () => _presenter.searchAddress(_addressController.text),
                        ),
                        border: const OutlineInputBorder(),
                      ),
                      onFieldSubmitted: (_) =>
                          _presenter.searchAddress(_addressController.text),
                    ),
                    const SizedBox(height: AppSizes.marginM),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _presenter.isLoading
                            ? null
                            : () => _presenter.getCurrentLocation(zoom: true),
                        icon: _presenter.isLoading
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.my_location),
                        label: Text(
                          _presenter.isLoading
                              ? _getLabel(localizations, 'registration.location_picker.getting_location', 'Getting location...')
                              : _getLabel(localizations, 'registration.location_picker.current_location_button', 'Use Current Location'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              AspectRatio(
                aspectRatio: 16 / 9,
                child: FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _presenter.selectedLatLng ?? _defaultInitialLocation,
                    initialZoom: _presenter.selectedLatLng != null ? 15.0 : 5.0,
                    onTap: (pos, latLng) {
                      _presenter.onMapTapped(latLng);
                      _moveCamera(latLng);
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
                      subdomains: const ['a', 'b', 'c'],
                      tileProvider: CachingTileProvider(),
                    ),
                    MarkerLayer(markers: _markers),
                  ],
                ),
              ),
              if (_presenter.isLoading) const LinearProgressIndicator(),
              if (_presenter.errorMessage != null)
                Padding(
                  padding: const EdgeInsets.all(AppSizes.paddingM),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSizes.paddingM),
                    decoration: BoxDecoration(
                      color: AppColors.error.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppSizes.radiusM),
                      border: Border.all(
                          color: AppColors.error.withOpacity(0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: AppColors.error,
                              size: 20,
                            ),
                            const SizedBox(width: AppSizes.marginS),
                            Expanded(
                              child: Text(
                                _getLabel(localizations, 'registration.location_picker.${_presenter.errorMessage}', _presenter.errorMessage ?? 'Error occurred'),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: AppColors.error,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              if (_presenter.selectedAddress != null)
                Padding(
                  padding: const EdgeInsets.all(AppSizes.paddingM),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSizes.paddingM),
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppSizes.radiusM),
                      border: Border.all(
                          color: AppColors.success.withOpacity(0.3)),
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
                              _getLabel(localizations, 'registration.location_picker.location_selected_title', 'Location Selected'),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.success,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSizes.marginXS),
                        Text(
                          _presenter.selectedAddress!,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
