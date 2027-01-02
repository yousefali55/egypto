import 'dart:io';

import 'package:egypto/core/di/dependency_injection.dart';
import 'package:egypto/core/networking/api_error_handler.dart';
import 'package:egypto/core/networking/api_error_localizer.dart';
import 'package:egypto/core/theming/app_colors.dart';
import 'package:egypto/core/widgets/egypto_loading.dart';
import 'package:egypto/features/host_properties/data/models/create_property_request.dart';
import 'package:egypto/features/host_properties/presentation/cubit/property_creation_cubit.dart';
import 'package:egypto/features/host_properties/screens/property_location_map_picker.dart';
import 'package:egypto/features/location/data/models/location_place.dart';
import 'package:egypto/features/location/data/repository/location_repository.dart';
import 'package:egypto/features/my_account/data/models/user_profile_model.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

class AddPropertyScreen extends StatelessWidget {
  const AddPropertyScreen({
    super.key,
    required this.profile,
    this.onSubmitted,
    this.allowAdmin = false,
    this.mapBuilder,
  });

  final UserProfileModel profile;
  final VoidCallback? onSubmitted;
  final bool allowAdmin;
  final PropertyLocationMapBuilder? mapBuilder;

  @override
  Widget build(BuildContext context) {
    if (!profile.isHost && !(allowAdmin && profile.isAdmin)) {
      return Scaffold(
        appBar: AppBar(title: Text(S.of(context).addPropertyTitle)),
        body: Center(child: Text(S.of(context).addPropertyUnauthorized)),
      );
    }
    return BlocProvider(
      create: (_) => getIt<PropertyCreationCubit>()..loadAmenities(),
      child: _AddPropertyForm(onSubmitted: onSubmitted, mapBuilder: mapBuilder),
    );
  }
}

class _AddPropertyForm extends StatefulWidget {
  const _AddPropertyForm({this.onSubmitted, this.mapBuilder});

  final VoidCallback? onSubmitted;
  final PropertyLocationMapBuilder? mapBuilder;

  @override
  State<_AddPropertyForm> createState() => _AddPropertyFormState();
}

class _AddPropertyFormState extends State<_AddPropertyForm> {
  static const int _minimumImages = 4;
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _beds = TextEditingController();
  final _rooms = TextEditingController();
  final _guests = TextEditingController();
  final _bathrooms = TextEditingController();
  final _nightlyPrice = TextEditingController();
  final _governorate = TextEditingController();
  final _address = TextEditingController();
  final List<XFile> _images = [];
  double? _latitude;
  double? _longitude;
  bool _pickingImages = false;
  bool _requestingCurrentLocation = false;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _beds.dispose();
    _rooms.dispose();
    _guests.dispose();
    _bathrooms.dispose();
    _nightlyPrice.dispose();
    _governorate.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    if (_pickingImages || _isWorking(context)) return;
    setState(() => _pickingImages = true);
    try {
      final selected = await _picker.pickMultiImage(imageQuality: 90);
      if (!mounted || selected.isEmpty) return;
      final existing = _images.map((image) => image.path).toSet();
      final additions = selected
          .where((image) => !existing.contains(image.path))
          .toList(growable: false);
      if (_images.length + additions.length > 10) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(S.of(context).maximumPropertyImages)),
        );
        return;
      }
      setState(() {
        _images.addAll(additions);
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.of(context).propertyWorkflowError)),
      );
    } finally {
      if (mounted) setState(() => _pickingImages = false);
    }
  }

  Future<void> _submit(PropertyCreationState state) async {
    final latitude = _latitude;
    final longitude = _longitude;
    if (latitude == null ||
        longitude == null ||
        !_isValidLatitude(latitude) ||
        !_isValidLongitude(longitude)) {
      _showLocationMessage(S.of(context).propertyLocationRequired);
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    final strings = S.of(context);
    final imagePaths = _images.map((image) => image.path).toList();
    if (imagePaths.length < _minimumImages) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_imageSelectionSummary(strings, imagePaths.length)),
        ),
      );
      return;
    }

    final request = CreatePropertyRequest(
      title: _title.text.trim(),
      description: _description.text.trim(),
      beds: parsePropertyIntegerInput(_beds.text)!,
      rooms: parsePropertyIntegerInput(_rooms.text)!,
      guests: parsePropertyIntegerInput(_guests.text)!,
      bathrooms: parsePropertyIntegerInput(_bathrooms.text)!,
      nightlyPrice: _parseDecimal(_nightlyPrice.text),
      location: PropertyLocationRequest(
        country: Localizations.localeOf(context).languageCode == 'ar'
            ? 'مصر'
            : 'Egypt',
        governorate: _governorate.text.trim(),
        city: _governorate.text.trim(),
        address: _address.text.trim(),
        latitude: latitude,
        longitude: longitude,
      ),
      amenityIds: state.selectedAmenityIds.toList(growable: false),
    );
    await context.read<PropertyCreationCubit>().submit(request, imagePaths);
  }

  Future<void> _useCurrentLocation() async {
    if (_requestingCurrentLocation || _isWorking(context)) return;
    setState(() => _requestingCurrentLocation = true);
    try {
      final result = await getIt<LocationRepository>().getCurrentCoordinates();
      if (!mounted) return;
      final coordinates = result.coordinates;
      if (coordinates == null) {
        _showLocationFailure(result.failure ?? LocationFailure.unavailable);
        return;
      }
      if (!_isValidLatitude(coordinates.latitude) ||
          !_isValidLongitude(coordinates.longitude)) {
        _showLocationMessage(S.of(context).invalidPropertyCoordinates);
        return;
      }
      _setCoordinates(coordinates);
      _showLocationMessage(S.of(context).currentPropertyLocationSelected);
    } finally {
      if (mounted) setState(() => _requestingCurrentLocation = false);
    }
  }

  Future<void> _selectLocationOnMap() async {
    if (_requestingCurrentLocation || _isWorking(context)) return;
    final initialLocation = _latitude != null && _longitude != null
        ? LocationCoordinates(latitude: _latitude!, longitude: _longitude!)
        : null;
    final selectedLocation = await Navigator.of(context)
        .push<LocationCoordinates>(
          MaterialPageRoute(
            builder: (_) => PropertyLocationMapPicker(
              initialLocation: initialLocation,
              mapBuilder: widget.mapBuilder,
            ),
          ),
        );
    if (!mounted || selectedLocation == null) return;
    if (!_isValidLatitude(selectedLocation.latitude) ||
        !_isValidLongitude(selectedLocation.longitude)) {
      _showLocationMessage(S.of(context).invalidPropertyCoordinates);
      return;
    }
    _setCoordinates(selectedLocation);
    _showLocationMessage(S.of(context).propertyMapLocationSelected);
  }

  void _setCoordinates(LocationCoordinates coordinates) {
    setState(() {
      _latitude = coordinates.latitude;
      _longitude = coordinates.longitude;
    });
  }

  void _showLocationFailure(LocationFailure failure) {
    final strings = S.of(context);
    final repository = getIt<LocationRepository>();
    String message;
    String? actionLabel;
    Future<bool> Function()? openSettings;
    switch (failure) {
      case LocationFailure.permissionDenied:
        message = strings.homeLocationPermissionDenied;
        break;
      case LocationFailure.permissionDeniedForever:
        message = strings.homeLocationPermissionPermanentlyDenied;
        actionLabel = strings.openAppSettingsLabel;
        openSettings = repository.openAppSettings;
        break;
      case LocationFailure.servicesDisabled:
        message = strings.homeLocationServicesDisabled;
        actionLabel = strings.openLocationSettingsLabel;
        openSettings = repository.openLocationSettings;
        break;
      case LocationFailure.unavailable:
      case LocationFailure.reverseGeocodingFailed:
      case LocationFailure.cacheUnavailable:
        message = strings.currentPropertyLocationUnavailable;
        break;
    }
    final settingsAction = openSettings;
    final settingsLabel = actionLabel;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        action: settingsAction == null
            ? null
            : SnackBarAction(
                label: settingsLabel!,
                onPressed: () async {
                  await settingsAction();
                },
              ),
      ),
    );
  }

  void _showLocationMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(strings.addPropertyTitle)),
      backgroundColor: theme.scaffoldBackgroundColor,
      body: BlocConsumer<PropertyCreationCubit, PropertyCreationState>(
        listener: (context, state) {
          if (state.stage == PropertyCreationStage.succeeded) {
            widget.onSubmitted?.call();
          }
        },
        builder: (context, state) {
          final busy = _isWorking(context);
          return Form(
            key: _formKey,
            child: ListView(
              padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 36.h),
              children: [
                _formSection(
                  context,
                  title: strings.propertyBasicsSection,
                  child: Column(
                    children: [
                      _textField(
                        controller: _title,
                        label: strings.propertyTitleLabel,
                        helperText: strings.propertyTitleHint,
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? strings.propertyTitleRequired
                            : null,
                      ),
                      _textField(
                        controller: _description,
                        label: strings.propertyDescriptionLabel,
                        helperText: strings.propertyDescriptionHint,
                        maxLines: 4,
                        maxLength: 200,
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? strings.propertyDescriptionRequired
                            : null,
                      ),
                    ],
                  ),
                ),
                _formSection(
                  context,
                  title: strings.propertyCapacityAndPricingSection,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _countField(
                              _beds,
                              strings.bedsLabel,
                              minimum: 0,
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: _countField(
                              _rooms,
                              strings.roomsLabel,
                              minimum: 1,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: _countField(
                              _guests,
                              strings.guestsLabel,
                              minimum: 1,
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: _countField(
                              _bathrooms,
                              strings.bathroomsLabel,
                              minimum: 0,
                            ),
                          ),
                        ],
                      ),
                      _textField(
                        controller: _nightlyPrice,
                        label: strings.nightlyPriceLabel,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: const [
                          _LocalizedNumericInputFormatter(decimal: true),
                        ],
                        validator: (value) {
                          final price = parsePropertyDecimalInput(value);
                          if (price == null || !price.isFinite || price <= 0) {
                            return strings.invalidPositiveNumber;
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                _formSection(
                  context,
                  title: strings.propertyLocationSection,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _textField(
                        controller: _governorate,
                        label: strings.governorateLabel,
                        requiredField: true,
                      ),
                      _textField(
                        controller: _address,
                        label: strings.detailedPropertyAddressLabel,
                        requiredField: true,
                        maxLines: 2,
                      ),
                      SizedBox(height: 4.h),
                      Padding(
                        padding: EdgeInsets.only(bottom: 8.h),
                        child: Text(
                          strings.propertyLocationQuestion,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: busy || _requestingCurrentLocation
                            ? null
                            : _useCurrentLocation,
                        icon: _requestingCurrentLocation
                            ? SizedBox(
                                width: 18.w,
                                height: 18.w,
                                child: const CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.my_location),
                        label: Text(
                          _requestingCurrentLocation
                              ? strings.currentPropertyLocationLoading
                              : strings.useCurrentLocationForProperty,
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: busy || _requestingCurrentLocation
                            ? null
                            : _selectLocationOnMap,
                        icon: const Icon(Icons.map_outlined),
                        label: Text(strings.choosePropertyLocationOnMap),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 14.h),
                Text(
                  strings.amenitiesLabel,
                  style: theme.textTheme.titleMedium,
                ),
                SizedBox(height: 8.h),
                if (state.stage == PropertyCreationStage.loadingAmenities)
                  const Center(
                    child: EgyptoLoadingIndicator(size: 10, spacing: 5),
                  ),
                if (state.failedAt == PropertyCreationStage.loadingAmenities)
                  Row(
                    children: [
                      Expanded(child: Text(strings.amenitiesLoadError)),
                      IconButton(
                        onPressed: busy
                            ? null
                            : () => context
                                  .read<PropertyCreationCubit>()
                                  .loadAmenities(),
                        tooltip: strings.retry,
                        icon: const Icon(Icons.refresh_rounded),
                      ),
                    ],
                  ),
                Wrap(
                  spacing: 8.w,
                  runSpacing: 2.h,
                  children: state.amenities
                      .map(
                        (amenity) => FilterChip(
                          label: Text(amenity.name),
                          selected: state.selectedAmenityIds.contains(
                            amenity.id,
                          ),
                          onSelected: busy
                              ? null
                              : (_) => context
                                    .read<PropertyCreationCubit>()
                                    .toggleAmenity(amenity.id),
                          selectedColor: AppColors.darkGlow.withValues(
                            alpha: 0.15,
                          ),
                          checkmarkColor: AppColors.darkGlow,
                        ),
                      )
                      .toList(growable: false),
                ),
                SizedBox(height: 18.h),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        strings.propertyImagesLabel,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    Text(
                      _imageSelectionSummary(strings, _images.length),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Wrap(
                  spacing: 9.w,
                  runSpacing: 9.h,
                  children: [
                    ..._images.asMap().entries.map(
                      (entry) => _ImagePreview(
                        image: entry.value,
                        onRemove: busy
                            ? null
                            : () => setState(() => _images.removeAt(entry.key)),
                        removeLabel: strings.removePropertyImage,
                      ),
                    ),
                    SizedBox(
                      width: 82.w,
                      height: 82.w,
                      child: OutlinedButton(
                        onPressed: busy || _pickingImages ? null : _pickImages,
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                        ),
                        child: _pickingImages
                            ? EgyptoLoadingIndicator(
                                size: 7,
                                spacing: 3,
                                color: theme.colorScheme.onPrimary,
                              )
                            : const Icon(Icons.add_photo_alternate_outlined),
                      ),
                    ),
                  ],
                ),
                if (state.error != null) ...[
                  SizedBox(height: 14.h),
                  Text(
                    _localizedFailure(context, strings, state),
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ],
                if (state.stage == PropertyCreationStage.uploading) ...[
                  SizedBox(height: 12.h),
                  const Center(
                    child: EgyptoLoadingIndicator(size: 10, spacing: 5),
                  ),
                ],
                if (state.stage == PropertyCreationStage.succeeded) ...[
                  SizedBox(height: 14.h),
                  Text(
                    '${strings.propertySubmissionSuccess} ${state.status ?? ''}',
                    style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
                SizedBox(height: 20.h),
                if (state.stage == PropertyCreationStage.failed &&
                    state.canRetry &&
                    state.failedAt != PropertyCreationStage.creating)
                  FilledButton.icon(
                    onPressed: busy || _images.length < _minimumImages
                        ? null
                        : () => context.read<PropertyCreationCubit>().retry(
                            imagePaths: _images
                                .map((image) => image.path)
                                .toList(growable: false),
                          ),
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text(strings.retry),
                  )
                else if (state.stage != PropertyCreationStage.succeeded &&
                    !(state.stage == PropertyCreationStage.failed &&
                        !state.canRetry))
                  FilledButton.icon(
                    onPressed: busy || _images.length < _minimumImages
                        ? null
                        : () => _submit(state),
                    icon: busy
                        ? EgyptoLoadingIndicator(
                            size: 7,
                            spacing: 3,
                            color: theme.colorScheme.onPrimary,
                          )
                        : const Icon(Icons.publish_rounded),
                    label: Text(
                      state.stage == PropertyCreationStage.failed
                          ? strings.retry
                          : strings.submitProperty,
                    ),
                  ),
                SizedBox(height: 60.h),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String label,
    String? helperText,
    bool requiredField = false,
    int maxLines = 1,
    int? maxLength,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) => Padding(
    padding: EdgeInsets.only(bottom: 12.h),
    child: TextFormField(
      controller: controller,
      maxLines: maxLines,
      maxLength: maxLength,
      maxLengthEnforcement: maxLength == null
          ? null
          : MaxLengthEnforcement.enforced,
      keyboardType:
          keyboardType ??
          (maxLines > 1 ? TextInputType.multiline : TextInputType.text),
      inputFormatters: inputFormatters,
      textInputAction: maxLines > 1
          ? TextInputAction.newline
          : TextInputAction.next,
      decoration: InputDecoration(
        labelText: label,
        helperText: helperText,
        border: const OutlineInputBorder(),
      ),
      buildCounter: maxLength == null
          ? null
          : (context, {required currentLength, required isFocused, maxLength}) {
              return Padding(
                padding: EdgeInsetsDirectional.only(end: 8.w, top: 4.h),
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    '$currentLength/$maxLength',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              );
            },
      validator:
          validator ??
          (value) => requiredField && (value == null || value.trim().isEmpty)
              ? S.of(context).fieldRequired
              : null,
    ),
  );

  Widget _countField(
    TextEditingController controller,
    String label, {
    required int minimum,
  }) => _textField(
    controller: controller,
    label: label,
    keyboardType: TextInputType.number,
    inputFormatters: const [_LocalizedNumericInputFormatter()],
    validator: (value) {
      final count = parsePropertyIntegerInput(value);
      if (count == null || count < minimum) return S.of(context).invalidCount;
      return null;
    },
  );
}

Widget _formSection(
  BuildContext context, {
  required String title,
  required Widget child,
}) {
  final theme = Theme.of(context);
  return Card(
    margin: EdgeInsets.only(bottom: 14.h),
    child: Padding(
      padding: EdgeInsets.all(14.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 12.h),
          child,
        ],
      ),
    ),
  );
}

class _LocalizedNumericInputFormatter extends TextInputFormatter {
  const _LocalizedNumericInputFormatter({this.decimal = false});

  final bool decimal;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final normalized = _normalizePropertyNumericText(newValue.text);
    final pattern = decimal ? RegExp(r'^\d*(?:[.,]\d*)?$') : RegExp(r'^\d*$');
    if (!pattern.hasMatch(normalized)) return oldValue;
    return newValue.copyWith(text: normalized, composing: TextRange.empty);
  }
}

class _ImagePreview extends StatelessWidget {
  const _ImagePreview({
    required this.image,
    required this.onRemove,
    required this.removeLabel,
  });

  final XFile image;
  final VoidCallback? onRemove;
  final String removeLabel;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 82.w,
    height: 82.w,
    child: Stack(
      fit: StackFit.expand,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8.r),
          child: Image.file(File(image.path), fit: BoxFit.cover),
        ),
        PositionedDirectional(
          top: 2,
          end: 2,
          child: IconButton.filledTonal(
            onPressed: onRemove,
            tooltip: removeLabel,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.close_rounded, size: 17),
          ),
        ),
      ],
    ),
  );
}

bool _isWorking(BuildContext context) {
  final stage = context.read<PropertyCreationCubit>().state.stage;
  return stage == PropertyCreationStage.loadingAmenities ||
      stage == PropertyCreationStage.creating ||
      stage == PropertyCreationStage.uploading ||
      stage == PropertyCreationStage.submitting;
}

String _localizedFailure(
  BuildContext context,
  S strings,
  PropertyCreationState state,
) {
  if (state.failedAt == PropertyCreationStage.loadingAmenities) {
    return strings.amenitiesLoadError;
  }
  if (state.failedAt == PropertyCreationStage.creating && !state.canRetry) {
    return strings.propertyCreationIdMissing;
  }
  if (state.failedAt == PropertyCreationStage.submitting &&
      state.error?.toLowerCase().contains('status') == true) {
    return strings.propertyStatusMissing;
  }
  if (state.error == 'Select at least four property images.') {
    return strings.minimumImagesRequired;
  }
  if (state.failedAt == PropertyCreationStage.uploading &&
      !state.canRetry &&
      state.failure != null &&
      (state.failure!.errorType == AppErrorType.network ||
          state.failure!.errorType == AppErrorType.timeout ||
          state.failure!.errorType == AppErrorType.server ||
          state.failure!.errorType == AppErrorType.unknown)) {
    return strings.propertyUploadUnconfirmed;
  }
  if (state.failure != null) {
    return switch (state.failure!.errorType) {
      AppErrorType.validation => strings.propertyRequestRejected,
      AppErrorType.invalidUpload => strings.propertyImageRejected,
      _ => state.failure!.localizedMessage(context),
    };
  }
  return strings.propertyWorkflowError;
}

String _imageSelectionSummary(S strings, int selected) =>
    '$selected/4 ${strings.imageSelectionCount} '
    '(${strings.minimumImagesRequired})';

double _parseDecimal(String value) {
  final parsed = parsePropertyDecimalInput(value);
  if (parsed == null) throw FormatException('Invalid property decimal: $value');
  return parsed;
}

int? parsePropertyIntegerInput(String? value) {
  final input = value?.trim();
  if (input == null || input.isEmpty) return null;
  final normalized = _normalizePropertyNumericText(input);
  if (!RegExp(r'^\d+$').hasMatch(normalized)) return null;
  return int.tryParse(normalized);
}

double? parsePropertyDecimalInput(String? value) {
  final rawInput = value?.trim();
  if (rawInput == null || rawInput.isEmpty) return null;
  final input = _normalizePropertyNumericText(rawInput);
  final commas = ','.allMatches(input).length;
  if (commas > 0) {
    if (commas != 1 || input.contains('.')) return null;
    return double.tryParse(input.replaceFirst(',', '.'));
  }
  return double.tryParse(input);
}

String _normalizePropertyNumericText(String input) => String.fromCharCodes(
  input.runes.map((rune) {
    if (rune >= 0x0660 && rune <= 0x0669) {
      return rune - 0x0660 + 0x30;
    }
    if (rune >= 0x06F0 && rune <= 0x06F9) {
      return rune - 0x06F0 + 0x30;
    }
    if (rune == 0x066B) return 0x2E;
    return rune;
  }),
);

bool _isValidLatitude(double value) =>
    value.isFinite && value >= -90 && value <= 90;

bool _isValidLongitude(double value) =>
    value.isFinite && value >= -180 && value <= 180;
