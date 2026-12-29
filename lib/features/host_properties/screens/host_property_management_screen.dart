import 'dart:convert';

import 'package:egypto/core/di/dependency_injection.dart';
import 'package:egypto/core/networking/api_constants.dart';
import 'package:egypto/core/networking/api_error_handler.dart';
import 'package:egypto/core/widgets/egypto_loading.dart';
import 'package:egypto/features/host_properties/data/models/create_property_request.dart';
import 'package:egypto/features/host_properties/presentation/cubit/host_property_management_cubit.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class HostPropertyManagementScreen extends StatelessWidget {
  const HostPropertyManagementScreen({super.key, required this.propertyId});

  final String propertyId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => HostPropertyManagementCubit(getIt(), propertyId)..load(),
    child: const _HostPropertyManagementView(),
  );
}

class _HostPropertyManagementView extends StatefulWidget {
  const _HostPropertyManagementView();

  @override
  State<_HostPropertyManagementView> createState() =>
      _HostPropertyManagementViewState();
}

class _HostPropertyManagementViewState
    extends State<_HostPropertyManagementView> {
  @override
  Widget build(
    BuildContext context,
  ) => BlocListener<HostPropertyManagementCubit, HostPropertyManagementState>(
    listenWhen: (previous, current) =>
        (current.lastOperation != null &&
            previous.lastOperation != current.lastOperation) ||
        (current.operationError != null &&
            !identical(previous.operationError, current.operationError)),
    listener: (context, state) {
      final strings = S.of(context);
      if (state.operationError != null) {
        final error = state.operationError;
        final message = switch (error) {
          FormatException() => strings.invalidImageOrder,
          AppException(:final diagnostics)
              when diagnostics?.statusCode == 400 =>
            strings.invalidImageOrder,
          AppException(:final diagnostics)
              when diagnostics?.statusCode == 404 =>
            strings.propertyImageNotFound,
          _ => strings.propertyWorkflowError,
        };
        _showMessage(context, message, isError: true);
        return;
      }
      final operation = state.lastOperation;
      if (operation == null) return;
      final message = switch (operation) {
        HostPropertyOperation.update => strings.propertyUpdated,
        HostPropertyOperation.deleteImage => strings.propertyImageDeleted,
        HostPropertyOperation.setCoverImage => strings.propertyCoverUpdated,
        HostPropertyOperation.reorderImages => strings.propertyImagesReordered,
        HostPropertyOperation.uploadImages => strings.propertyImagesUploaded,
      };
      _showMessage(context, message);
    },
    child: DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(S.of(context).manageHostPropertyTitle),
          bottom: TabBar(
            tabs: [
              Tab(text: S.of(context).editPropertyTab),
              Tab(text: S.of(context).managePropertyImagesTab),
              Tab(text: S.of(context).manageAvailabilityTab),
            ],
          ),
        ),
        body: SafeArea(
          child:
              BlocBuilder<
                HostPropertyManagementCubit,
                HostPropertyManagementState
              >(
                builder: (context, state) {
                  if (state.isLoading && state.property == null) {
                    return const Center(child: EgyptoLoadingScreen());
                  }
                  if (state.property == null) {
                    return _ErrorPanel(
                      message: S.of(context).propertyWorkflowError,
                      onRetry: () =>
                          context.read<HostPropertyManagementCubit>().load(),
                    );
                  }
                  return TabBarView(
                    children: [
                      _PropertyEditor(property: state.property!),
                      _PropertyImagesManager(property: state.property!),
                      const _PropertyAvailabilityView(),
                    ],
                  );
                },
              ),
        ),
      ),
    ),
  );
}

class _PropertyEditor extends StatefulWidget {
  const _PropertyEditor({required this.property});

  final Map<String, dynamic> property;

  @override
  State<_PropertyEditor> createState() => _PropertyEditorState();
}

class _PropertyEditorState extends State<_PropertyEditor> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _beds = TextEditingController();
  final _rooms = TextEditingController();
  final _guests = TextEditingController();
  final _bathrooms = TextEditingController();
  final _nightlyPrice = TextEditingController();
  final _country = TextEditingController();
  final _governorate = TextEditingController();
  final _city = TextEditingController();
  final _district = TextEditingController();
  final _street = TextEditingController();
  final _buildingNumber = TextEditingController();
  final _address = TextEditingController();
  final _latitude = TextEditingController();
  final _longitude = TextEditingController();

  @override
  void initState() {
    super.initState();
    _populate(widget.property);
  }

  @override
  void didUpdateWidget(covariant _PropertyEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(widget.property, oldWidget.property)) {
      _populate(widget.property);
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _beds.dispose();
    _rooms.dispose();
    _guests.dispose();
    _bathrooms.dispose();
    _nightlyPrice.dispose();
    _country.dispose();
    _governorate.dispose();
    _city.dispose();
    _district.dispose();
    _street.dispose();
    _buildingNumber.dispose();
    _address.dispose();
    _latitude.dispose();
    _longitude.dispose();
    super.dispose();
  }

  void _populate(Map<String, dynamic> property) {
    final location = property['location'] is Map
        ? Map<String, dynamic>.from(property['location'] as Map)
        : const <String, dynamic>{};
    _title.text = _string(property['title']);
    _description.text = _string(property['description']);
    _beds.text = _string(property['beds']);
    _rooms.text = _string(property['rooms']);
    _guests.text = _string(property['guests']);
    _bathrooms.text = _string(property['bathrooms']);
    _nightlyPrice.text = _string(property['nightlyPrice']);
    _country.text = _string(location['country']);
    _governorate.text = _string(location['governorate']);
    _city.text = _string(location['city']);
    _district.text = _string(location['district']);
    _street.text = _string(location['street']);
    _buildingNumber.text = _string(location['buildingNumber']);
    _address.text = _string(location['address']);
    _latitude.text = _string(location['latitude']);
    _longitude.text = _string(location['longitude']);
  }

  Future<void> _save(HostPropertyManagementState state) async {
    if (_formKey.currentState?.validate() != true) return;
    final request = UpdatePropertyRequest(
      title: _title.text.trim(),
      description: _description.text.trim(),
      beds: int.parse(_beds.text.trim()),
      rooms: int.parse(_rooms.text.trim()),
      guests: int.parse(_guests.text.trim()),
      bathrooms: int.parse(_bathrooms.text.trim()),
      nightlyPrice: double.parse(_nightlyPrice.text.trim()),
      location: PropertyLocationRequest(
        country: _country.text.trim(),
        governorate: _governorate.text.trim(),
        city: _city.text.trim(),
        district: _optional(_district.text),
        street: _optional(_street.text),
        buildingNumber: _optional(_buildingNumber.text),
        address: _address.text.trim(),
        latitude: double.parse(_latitude.text.trim()),
        longitude: double.parse(_longitude.text.trim()),
      ),
      amenityIds: state.amenitySelectionAvailable
          ? state.selectedAmenityIds.toList(growable: false)
          : null,
    );
    await context.read<HostPropertyManagementCubit>().updateProperty(request);
  }

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    final cubit = context.read<HostPropertyManagementCubit>();
    return BlocBuilder<
      HostPropertyManagementCubit,
      HostPropertyManagementState
    >(
      builder: (context, state) => Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 32.h),
          children: [
            if (state.loadError != null)
              _InlineError(
                message: strings.propertyDetailsRefreshError,
                onRetry: cubit.load,
              ),
            _field(_title, strings.propertyTitleLabel),
            _field(_description, strings.propertyDescriptionLabel, maxLines: 4),
            _numberField(_beds, strings.bedsLabel, integer: true, min: 0),
            _numberField(_rooms, strings.roomsLabel, integer: true, min: 1),
            _numberField(_guests, strings.guestsLabel, integer: true, min: 1),
            _numberField(
              _bathrooms,
              strings.bathroomsLabel,
              integer: true,
              min: 0,
            ),
            _numberField(_nightlyPrice, strings.nightlyPriceLabel, min: 0.01),
            _field(_country, strings.countryLabel),
            _field(_governorate, strings.governorateLabel),
            _field(_city, strings.cityLabel),
            _field(_district, strings.districtLabel, requiredField: false),
            _field(_street, strings.streetLabel, requiredField: false),
            _field(
              _buildingNumber,
              strings.buildingNumberLabel,
              requiredField: false,
            ),
            _field(_address, strings.addressLabel, maxLines: 2),
            _numberField(_latitude, strings.latitudeLabel, min: -90, max: 90),
            _numberField(
              _longitude,
              strings.longitudeLabel,
              min: -180,
              max: 180,
            ),
            SizedBox(height: 12.h),
            Text(
              strings.amenitiesLabel,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (!state.amenitySelectionAvailable)
              Padding(
                padding: EdgeInsets.symmetric(vertical: 8.h),
                child: Text(strings.propertyAmenitiesNotReturned),
              )
            else if (state.amenitiesError != null)
              _InlineError(
                message: strings.amenitiesLoadError,
                onRetry: cubit.load,
              )
            else if (state.amenities.isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(vertical: 8.h),
                child: Text(strings.noAmenitiesAvailable),
              )
            else
              Wrap(
                spacing: 8.w,
                runSpacing: 4.h,
                children: state.amenities
                    .map(
                      (amenity) => FilterChip(
                        label: Text(amenity.name),
                        selected: state.selectedAmenityIds.contains(amenity.id),
                        onSelected: state.isSaving
                            ? null
                            : (_) => cubit.toggleAmenity(amenity.id),
                      ),
                    )
                    .toList(growable: false),
              ),
            SizedBox(height: 20.h),
            FilledButton.icon(
              onPressed: state.isSaving ? null : () => _save(state),
              icon: state.isSaving
                  ? SizedBox.square(
                      dimension: 18.r,
                      child: const CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(strings.savePropertyChanges),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool requiredField = true,
    int maxLines = 1,
  }) => Padding(
    padding: EdgeInsets.only(bottom: 12.h),
    child: TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(labelText: label),
      validator: (value) => requiredField && (value?.trim().isEmpty ?? true)
          ? S.of(context).requiredField
          : null,
    ),
  );

  Widget _numberField(
    TextEditingController controller,
    String label, {
    bool integer = false,
    double? min,
    double? max,
  }) => Padding(
    padding: EdgeInsets.only(bottom: 12.h),
    child: TextFormField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: !integer),
      decoration: InputDecoration(labelText: label),
      validator: (value) {
        final number = integer
            ? int.tryParse(value?.trim() ?? '')
            : double.tryParse(value?.trim() ?? '');
        if (number == null || (number is double && !number.isFinite)) {
          return S.of(context).invalidPositiveNumber;
        }
        if (min != null && number < min) {
          return S.of(context).invalidPositiveNumber;
        }
        if (max != null && number > max) {
          return S.of(context).invalidPositiveNumber;
        }
        return null;
      },
    ),
  );
}

class _PropertyImagesManager extends StatefulWidget {
  const _PropertyImagesManager({required this.property});

  final Map<String, dynamic> property;

  @override
  State<_PropertyImagesManager> createState() => _PropertyImagesManagerState();
}

class _PropertyImagesManagerState extends State<_PropertyImagesManager> {
  final _picker = ImagePicker();
  bool _isPicking = false;

  Future<void> _confirmImageAction({
    required String imageId,
    required String title,
    required String message,
    required Future<bool> Function(String id) action,
  }) async {
    final strings = S.of(context);
    if (!_isUuid(imageId)) {
      _showMessage(context, strings.propertyWorkflowError, isError: true);
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(strings.confirm),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    await action(imageId);
  }

  Future<void> _pickAndUpload() async {
    if (_isPicking ||
        context.read<HostPropertyManagementCubit>().state.isSaving) {
      return;
    }
    setState(() => _isPicking = true);
    try {
      final files = await _picker.pickMultiImage(imageQuality: 90);
      if (!mounted || files.isEmpty) return;
      await context.read<HostPropertyManagementCubit>().uploadImages(
        files.map((file) => file.path).toList(growable: false),
      );
    } on Object {
      if (mounted) {
        _showMessage(
          context,
          S.of(context).propertyWorkflowError,
          isError: true,
        );
      }
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  Future<void> _moveImage(
    List<Map<String, dynamic>> images,
    int oldIndex,
    int destinationIndex,
  ) => _saveImageOrder(images, oldIndex, destinationIndex);

  Future<void> _saveImageOrder(
    List<Map<String, dynamic>> images,
    int oldIndex,
    int destinationIndex,
  ) async {
    final cubit = context.read<HostPropertyManagementCubit>();
    if (cubit.state.isSaving ||
        oldIndex == destinationIndex ||
        destinationIndex < 0 ||
        destinationIndex >= images.length) {
      return;
    }
    final strings = S.of(context);
    final orderedImages = [...images];
    final image = orderedImages.removeAt(oldIndex);
    orderedImages.insert(destinationIndex, image);
    final imageIds = orderedImages
        .map((image) => image['id']?.toString() ?? '')
        .toList(growable: false);
    if (imageIds.any((id) => !_isUuid(id)) ||
        imageIds.toSet().length != imageIds.length) {
      _showMessage(context, strings.invalidImageOrder, isError: true);
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.reorderPropertyImagesTitle),
        content: Text(strings.reorderPropertyImagesConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(strings.confirm),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    await cubit.reorderImages(
      ReorderPropertyImagesRequest(
        imageOrders: [
          for (var index = 0; index < imageIds.length; index++)
            PropertyImageOrderRequest(
              imageId: imageIds[index],
              displayOrder: index,
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    final cubit = context.read<HostPropertyManagementCubit>();
    final rawImages = widget.property['images'];
    final images = rawImages is List
        ? rawImages
              .whereType<Map>()
              .map((image) => Map<String, dynamic>.from(image))
              .toList(growable: false)
        : <Map<String, dynamic>>[];
    return BlocBuilder<
      HostPropertyManagementCubit,
      HostPropertyManagementState
    >(
      builder: (context, state) => ListView(
        padding: EdgeInsets.all(16.r),
        children: [
          Text(strings.propertyImageManagementHint),
          SizedBox(height: 6.h),
          Text(
            strings.propertyImageReorderHint,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          SizedBox(height: 12.h),
          if (images.isEmpty)
            Text(strings.noPropertyImages)
          else
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: images.length,
              onReorderItem: (oldIndex, newIndex) =>
                  _saveImageOrder(images, oldIndex, newIndex),
              itemBuilder: (context, index) {
                final image = images[index];
                final imageId = image['id']?.toString() ?? '';
                final isCover = image['isCover'] == true;
                return _PropertyImageTile(
                  key: ValueKey('property-image-$imageId'),
                  image: image,
                  index: index,
                  isCover: isCover,
                  onMoveUp: state.isSaving || index == 0
                      ? null
                      : () => _moveImage(images, index, index - 1),
                  onMoveDown: state.isSaving || index == images.length - 1
                      ? null
                      : () => _moveImage(images, index, index + 1),
                  onSetCover: state.isSaving || isCover
                      ? null
                      : () => _confirmImageAction(
                          imageId: imageId,
                          title: strings.setPropertyCoverTitle,
                          message: strings.setPropertyCoverConfirmation,
                          action: cubit.setCoverImage,
                        ),
                  onDelete: state.isSaving
                      ? null
                      : () => _confirmImageAction(
                          imageId: imageId,
                          title: strings.deletePropertyImageTitle,
                          message: strings.deletePropertyImageConfirmation,
                          action: cubit.deleteImage,
                        ),
                );
              },
            ),
          SizedBox(height: 18.h),
          FilledButton.tonalIcon(
            onPressed: _isPicking || state.isSaving ? null : _pickAndUpload,
            icon: const Icon(Icons.add_photo_alternate_outlined),
            label: Text(strings.uploadPropertyImages),
          ),
          if (state.isUploadingImages) ...[
            SizedBox(height: 10.h),
            LinearProgressIndicator(value: state.imageUploadProgress),
          ],
        ],
      ),
    );
  }
}

class _PropertyImageTile extends StatelessWidget {
  const _PropertyImageTile({
    super.key,
    required this.image,
    required this.index,
    required this.isCover,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onSetCover,
    required this.onDelete,
  });

  final Map<String, dynamic> image;
  final int index;
  final bool isCover;
  final VoidCallback? onMoveUp;
  final VoidCallback? onMoveDown;
  final VoidCallback? onSetCover;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    final url = ApiConstants.resolveMediaUrl(image['url']?.toString());
    return Card(
      margin: EdgeInsets.only(bottom: 10.h),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(10.w, 10.h, 4.w, 8.h),
        child: Column(
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8.r),
                  child: SizedBox(
                    width: 74.w,
                    height: 74.w,
                    child: url == null
                        ? const Icon(Icons.broken_image_outlined)
                        : Image.network(
                            url,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) =>
                                const Icon(Icons.broken_image_outlined),
                          ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.propertyImageNumber(index + 1),
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      if (isCover) ...[
                        SizedBox(height: 6.h),
                        Chip(
                          avatar: const Icon(Icons.photo_library_outlined),
                          label: Text(strings.coverPhoto),
                        ),
                      ],
                    ],
                  ),
                ),
                Tooltip(
                  message: strings.propertyImageReorderHint,
                  child: ReorderableDragStartListener(
                    index: index,
                    child: const Padding(
                      padding: EdgeInsets.all(12),
                      child: Icon(Icons.drag_handle_rounded),
                    ),
                  ),
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  tooltip: strings.movePhotoEarlier,
                  onPressed: onMoveUp,
                  icon: const Icon(Icons.arrow_upward_rounded),
                ),
                IconButton(
                  tooltip: strings.movePhotoLater,
                  onPressed: onMoveDown,
                  icon: const Icon(Icons.arrow_downward_rounded),
                ),
                if (!isCover)
                  TextButton.icon(
                    onPressed: onSetCover,
                    icon: const Icon(Icons.photo_library_outlined),
                    label: Text(strings.setCoverImage),
                  ),
                IconButton(
                  tooltip: strings.deletePropertyImage,
                  onPressed: onDelete,
                  color: Theme.of(context).colorScheme.error,
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PropertyAvailabilityView extends StatefulWidget {
  const _PropertyAvailabilityView();

  @override
  State<_PropertyAvailabilityView> createState() =>
      _PropertyAvailabilityViewState();
}

class _PropertyAvailabilityViewState extends State<_PropertyAvailabilityView> {
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() => context.read<HostPropertyManagementCubit>().loadAvailability(
    month: _month.month,
    year: _month.year,
  );

  void _shiftMonth(int amount) {
    setState(() => _month = DateTime(_month.year, _month.month + amount));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    return BlocBuilder<
      HostPropertyManagementCubit,
      HostPropertyManagementState
    >(
      builder: (context, state) => ListView(
        padding: EdgeInsets.all(16.r),
        children: [
          Text(
            strings.availabilityReadOnlyNote,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          SizedBox(height: 14.h),
          Row(
            children: [
              IconButton(
                tooltip: strings.previousMonth,
                onPressed: state.isLoadingAvailability
                    ? null
                    : () => _shiftMonth(-1),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Text(
                  DateFormat.yMMMM(locale).format(_month),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: strings.nextMonth,
                onPressed: state.isLoadingAvailability
                    ? null
                    : () => _shiftMonth(1),
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          if (state.isLoadingAvailability)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: EgyptoLoadingIndicator()),
            )
          else if (state.availabilityError != null)
            _InlineError(message: strings.availabilityLoadError, onRetry: _load)
          else if (state.availability == null)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 32.h),
              child: Center(child: Text(strings.availabilityEmpty)),
            )
          else
            Card(
              child: Padding(
                padding: EdgeInsets.all(14.r),
                child: SelectableText(
                  const JsonEncoder.withIndent('  ')
                      .convert(state.availability),
                  textDirection: Directionality.of(context),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: 12.h),
    child: Row(
      children: [
        Expanded(
          child: Text(
            message,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
        IconButton(
          onPressed: onRetry,
          tooltip: S.of(context).retry,
          icon: const Icon(Icons.refresh_rounded),
        ),
      ],
    ),
  );
}

class _ErrorPanel extends StatelessWidget {
  const _ErrorPanel({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(message, textAlign: TextAlign.center),
        SizedBox(height: 12.h),
        FilledButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded),
          label: Text(S.of(context).retry),
        ),
      ],
    ),
  );
}

String _string(Object? value) => value?.toString() ?? '';

String? _optional(String value) {
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

bool _isUuid(String value) => RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-8][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
).hasMatch(value);

void _showMessage(
  BuildContext context,
  String message, {
  bool isError = false,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
        content: Text(message),
      ),
    );
}
