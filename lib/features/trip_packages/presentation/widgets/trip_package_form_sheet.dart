import 'dart:developer' as developer;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../core/domain/value_objects/money.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../client/domain/entities/transport_type.dart';
import '../../../trips/domain/entities/trip_location.dart';
import '../../../trips/domain/entities/trip_transport_type.dart';
import '../../domain/entities/trip_package.dart';
import '../../domain/entities/trip_package_draft.dart';
import 'trip_package_location_picker_sheet.dart';

class TripPackageFormSheet extends StatefulWidget {
  const TripPackageFormSheet({
    required this.actorId,
    required this.transportTypes,
    required this.onSubmit,
    required this.isSubmitting,
    this.package,
    super.key,
  });

  final String actorId;
  final List<TransportType> transportTypes;
  final Future<void> Function(TripPackageDraft draft) onSubmit;
  final bool isSubmitting;
  final TripPackage? package;

  @override
  State<TripPackageFormSheet> createState() => _TripPackageFormSheetState();
}

class _TripPackageFormSheetState extends State<TripPackageFormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _oneWayPriceController;
  late final TextEditingController _roundTripPriceController;
  late final TextEditingController _checkoutCopyController;
  TripLocation? _destination;
  TransportType? _transportType;
  bool _isActive = true;
  Uint8List? _photoBytes;
  String? _photoContentType;

  @override
  void initState() {
    super.initState();
    final package = widget.package;
    _nameController = TextEditingController(text: package?.name ?? '');
    _descriptionController = TextEditingController(
      text: package?.description ?? '',
    );
    _oneWayPriceController = TextEditingController(
      text: package == null
          ? ''
          : _formatMinor(package.oneWayPrice.amountMinor),
    );
    _roundTripPriceController = TextEditingController(
      text: package == null
          ? ''
          : _formatMinor(package.roundTripPrice.amountMinor),
    );
    _checkoutCopyController = TextEditingController(
      text:
          package?.checkoutCopy ??
          'Pacote pré-pago com reserva operacional imediata e cancelamento antes da ativação.',
    );
    _destination = package?.destination;
    _transportType = widget.transportTypes.cast<TransportType?>().firstWhere(
      (transportType) => transportType?.id == package?.transportType.id,
      orElse: () =>
          widget.transportTypes.isEmpty ? null : widget.transportTypes.first,
    );
    _isActive = package?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _oneWayPriceController.dispose();
    _roundTripPriceController.dispose();
    _checkoutCopyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rawBottomInset = MediaQuery.of(context).viewInsets.bottom;
    final bottomInset = rawBottomInset.isFinite && rawBottomInset > 0
        ? rawBottomInset
        : 0.0;
    final isEditing = widget.package != null;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: AppSpacing.s24,
          right: AppSpacing.s24,
          top: AppSpacing.s24,
          bottom: bottomInset + AppSpacing.s24,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        isEditing
                            ? l10n.tripPackageManagementEditAction
                            : l10n.tripPackageManagementCreateAction,
                        style: AppTypography.headline,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                      color: AppColors.icon,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s16),
                _buildPhotoPreview(context),
                const SizedBox(height: AppSpacing.s12),
                OutlinedButton.icon(
                  onPressed: widget.isSubmitting ? null : _pickPhoto,
                  icon: const Icon(Icons.photo_library_outlined),
                  label: Text(l10n.tripPackageManagementPhotoAction),
                ),
                const SizedBox(height: AppSpacing.s12),
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: l10n.tripPackageManagementNameLabel,
                  ),
                  validator: (value) =>
                      (value == null || value.trim().length < 3)
                      ? l10n.tripPackageManagementNameError
                      : null,
                ),
                const SizedBox(height: AppSpacing.s12),
                TextFormField(
                  controller: _descriptionController,
                  decoration: InputDecoration(
                    labelText: l10n.tripPackageManagementDescriptionLabel,
                  ),
                  maxLines: 3,
                  validator: (value) =>
                      (value == null || value.trim().length < 10)
                      ? l10n.tripPackageManagementDescriptionError
                      : null,
                ),
                const SizedBox(height: AppSpacing.s12),
                TextFormField(
                  controller: _oneWayPriceController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.tripPackageManagementOneWayPriceLabel,
                  ),
                  validator: (value) => _parseMinor(value) <= 0
                      ? l10n.tripPackageManagementPriceError
                      : null,
                ),
                const SizedBox(height: AppSpacing.s12),
                TextFormField(
                  controller: _roundTripPriceController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.tripPackageManagementRoundTripPriceLabel,
                  ),
                  validator: (value) {
                    final roundTripMinor = _parseMinor(value);
                    if (roundTripMinor <= 0) {
                      return l10n.tripPackageManagementPriceError;
                    }
                    if (roundTripMinor <=
                        _parseMinor(_oneWayPriceController.text)) {
                      return l10n.tripPackageManagementRoundTripPriceError;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.s12),
                DropdownButtonFormField<TransportType>(
                  initialValue: _transportType,
                  decoration: InputDecoration(
                    labelText: l10n.tripPackageManagementTransportTypeLabel,
                  ),
                  items: widget.transportTypes
                      .map(
                        (transportType) => DropdownMenuItem<TransportType>(
                          value: transportType,
                          child: Text(transportType.name),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: widget.isSubmitting
                      ? null
                      : (value) {
                          setState(() {
                            _transportType = value;
                          });
                        },
                  validator: (value) => value == null
                      ? l10n.tripPackageManagementTransportTypeError
                      : null,
                ),
                const SizedBox(height: AppSpacing.s12),
                _LocationField(
                  label: l10n.tripPackageManagementDestinationLabel,
                  address:
                      _destination?.address ??
                      l10n.tripPackageManagementDestinationPlaceholder,
                  onTap: widget.isSubmitting ? null : _pickDestination,
                ),
                const SizedBox(height: AppSpacing.s12),
                TextFormField(
                  controller: _checkoutCopyController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: l10n.tripPackageManagementCheckoutCopyLabel,
                  ),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? l10n.tripPackageManagementCheckoutCopyError
                      : null,
                ),
                const SizedBox(height: AppSpacing.s12),
                SwitchListTile(
                  value: _isActive,
                  onChanged: widget.isSubmitting
                      ? null
                      : (value) {
                          setState(() {
                            _isActive = value;
                          });
                        },
                  title: Text(l10n.tripPackageManagementActiveLabel),
                  contentPadding: EdgeInsets.zero,
                ),
                const SizedBox(height: AppSpacing.s16),
                AppPrimaryButton(
                  label: l10n.saveActionLabel,
                  onPressed: widget.isSubmitting ? null : _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoPreview(BuildContext context) {
    final imageProvider = _photoBytes != null
        ? MemoryImage(_photoBytes!)
        : (widget.package?.photoUrl.trim().isNotEmpty ?? false)
        ? NetworkImage(widget.package!.photoUrl.trim()) as ImageProvider
        : null;
    return Container(
      height: 180,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.border),
        image: imageProvider == null
            ? null
            : DecorationImage(image: imageProvider, fit: BoxFit.cover),
      ),
      alignment: Alignment.center,
      child: imageProvider == null
          ? Text(
              AppLocalizations.of(
                context,
              ).tripPackageManagementPhotoPlaceholder,
              style: AppTypography.bodySmall,
            )
          : null,
    );
  }

  Future<void> _pickPhoto() async {
    try {
      final picker = ImagePicker();
      final file = await picker.pickImage(source: ImageSource.gallery);
      if (file == null) {
        return;
      }
      final bytes = await file.readAsBytes();
      if (!mounted) {
        return;
      }
      setState(() {
        _photoBytes = bytes;
        _photoContentType = file.mimeType ?? 'image/jpeg';
      });
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao escolher foto do pacote.',
        name: 'TripPackageFormSheet',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> _pickDestination() async {
    final result = await showModalBottomSheet<TripLocation>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      builder: (_) => TripPackageLocationPickerSheet(
        title: AppLocalizations.of(
          context,
        ).tripPackageManagementDestinationAction,
        searchLabel: AppLocalizations.of(
          context,
        ).tripPackageManagementDestinationLabel,
        searchHint: AppLocalizations.of(context).clientTripLocationSearchHint,
      ),
    );
    if (result == null || !mounted) {
      return;
    }
    setState(() {
      _destination = result;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (_destination == null) {
      return;
    }
    if ((_photoBytes == null) &&
        (widget.package?.photoUrl.trim().isEmpty ?? true)) {
      return;
    }
    final transportType = _transportType;
    if (transportType == null) {
      return;
    }
    await widget.onSubmit(
      TripPackageDraft(
        id: widget.package?.id,
        actorId: widget.actorId,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        destination: _destination!,
        transportType: TripTransportType(
          id: transportType.id,
          name: transportType.name,
        ),
        oneWayPrice: Money(
          amountMinor: _parseMinor(_oneWayPriceController.text),
          currency: CurrencyCode.eur,
        ),
        roundTripPrice: Money(
          amountMinor: _parseMinor(_roundTripPriceController.text),
          currency: CurrencyCode.eur,
        ),
        isActive: _isActive,
        minimumLeadTimeMinutes: 15,
        minimumReturnGapMinutes: 30,
        activationLeadTimeMinutes: 15,
        checkoutCopy: _checkoutCopyController.text.trim(),
        photoUrl: widget.package?.photoUrl,
        photoBytes: _photoBytes,
        photoContentType: _photoContentType,
        snapshotVersion: widget.package?.snapshotVersion,
      ),
    );
    if (!mounted) {
      return;
    }
    Navigator.of(context).pop();
  }

  int _parseMinor(String? value) {
    final normalized = (value ?? '').trim().replaceAll(',', '.');
    final parsed = double.tryParse(normalized);
    if (parsed == null) {
      return 0;
    }
    return (parsed * 100).round();
  }

  String _formatMinor(int value) {
    return (value / 100).toStringAsFixed(2).replaceAll('.', ',');
  }
}

class _LocationField extends StatelessWidget {
  const _LocationField({
    required this.label,
    required this.address,
    required this.onTap,
  });

  final String label;
  final String address;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.s12),
      child: InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                address,
                style: AppTypography.body,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            const Icon(Icons.place_outlined, color: AppColors.icon),
          ],
        ),
      ),
    );
  }
}
