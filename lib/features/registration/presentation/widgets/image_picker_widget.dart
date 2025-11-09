import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/localization/app_localizations.dart';

class ImagePickerWidget extends StatefulWidget {
  final Function(List<File>) onImagesSelected;
  final List<File> initialImages;
  final int maxImages;

  const ImagePickerWidget({
    super.key,
    required this.onImagesSelected,
    this.initialImages = const [],
    this.maxImages = 5,
  });

  @override
  State<ImagePickerWidget> createState() => _ImagePickerWidgetState();
}

class _ImagePickerWidgetState extends State<ImagePickerWidget> {
  final ImagePicker _picker = ImagePicker();
  List<File> _imageFiles = [];

  @override
  void initState() {
    super.initState();
    _imageFiles = List.from(widget.initialImages);
  }

  Future<void> _pickImages() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage(
        imageQuality: 70,
        maxWidth: 1920,
        maxHeight: 1080,
      );

      if (images.isNotEmpty) {
        final newFiles = images.map((image) => File(image.path)).toList();
        final totalImages = _imageFiles.length + newFiles.length;

        if (totalImages > widget.maxImages) {
          _showError('Maximum ${widget.maxImages} images allowed');
          return;
        }

        setState(() {
          _imageFiles.addAll(newFiles);
        });

        widget.onImagesSelected(_imageFiles);
      }
    } catch (e) {
      _showError('Failed to pick images: ${e.toString()}');
    }
  }

  Future<void> _takePicture() async {
    try {
      // Camera is not supported on Windows - fallback to gallery
      if (Platform.isWindows) {
        _showError('Camera not available on Windows. Using gallery instead.');
        await _pickImages();
        return;
      }

      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 70,
        maxWidth: 1920,
        maxHeight: 1080,
        preferredCameraDevice: CameraDevice.rear,
      );

      if (image != null) {
        if (_imageFiles.length >= widget.maxImages) {
          _showError('Maximum ${widget.maxImages} images allowed');
          return;
        }

        setState(() {
          _imageFiles.add(File(image.path));
        });

        widget.onImagesSelected(_imageFiles);
      }
    } catch (e) {
      _showError('Failed to take picture: ${e.toString()}');
    }
  }

  void _removeImage(int index) {
    setState(() {
      _imageFiles.removeAt(index);
    });
    widget.onImagesSelected(_imageFiles);
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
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
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getLabel(localizations, 'registration.image_picker.title', 'Add Restaurant Images'),
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppSizes.marginXS),
                      Text(
                        _getLabel(localizations, 'registration.image_picker.subtitle', 'Showcase your restaurant by adding some photos.'),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${_imageFiles.length}/${widget.maxImages}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSizes.marginM),

            // Action buttons - Gallery and Camera
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _imageFiles.length < widget.maxImages
                        ? _pickImages
                        : null,
                    icon: const Icon(Icons.photo_library),
                    label: Text(_getLabel(localizations, 'registration.image_picker.choose_from_gallery', 'Choose from Gallery')),
                  ),
                ),
                const SizedBox(width: AppSizes.marginM),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _imageFiles.length < widget.maxImages
                        ? _takePicture
                        : null,
                    icon: const Icon(Icons.camera_alt),
                    label: Text(_getLabel(localizations, 'registration.image_picker.take_a_picture', 'Take a Picture')),
                  ),
                ),
              ],
            ),

            if (_imageFiles.isNotEmpty) ...[
              const SizedBox(height: AppSizes.marginM),

              // Image grid
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: AppSizes.marginS,
                  mainAxisSpacing: AppSizes.marginS,
                  childAspectRatio: 1.0,
                ),
                itemCount: _imageFiles.length,
                itemBuilder: (context, index) {
                  return Stack(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppSizes.radiusM),
                          border: Border.all(color: AppColors.divider),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(AppSizes.radiusM),
                          child: Image.file(
                            _imageFiles[index],
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: AppColors.background,
                                child: const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.error, color: AppColors.error),
                                    SizedBox(height: AppSizes.marginXS),
                                    Text('Error loading image'),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),

                      // Remove button
                      Positioned(
                        top: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: () => _removeImage(index),
                          child: Container(
                            decoration: const BoxDecoration(
                              color: AppColors.error,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              color: AppColors.textOnPrimary,
                              size: 20,
                            ),
                          ),
                        ),
                      ),

                      // Image index
                      Positioned(
                        bottom: 4,
                        left: 4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.7),
                            borderRadius: BorderRadius.circular(
                              AppSizes.radiusS,
                            ),
                          ),
                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],

            if (_imageFiles.isEmpty)
              Container(
                width: double.infinity,
                height: 120,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppSizes.radiusM),
                  border: Border.all(
                    color: AppColors.divider,
                    style: BorderStyle.solid,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.photo_camera,
                      color: AppColors.textHint,
                      size: 32,
                    ),
                    const SizedBox(height: AppSizes.marginS),
                    Text(
                      _getLabel(localizations, 'registration.image_picker.no_images_added', 'No images added yet'),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textHint,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
