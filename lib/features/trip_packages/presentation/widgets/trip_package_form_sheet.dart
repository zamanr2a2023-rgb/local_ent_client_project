import 'dart:developer' as developer;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../core/domain/value_objects/money.dart';
import '../../../../core/presentation/validators/app_validators.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../client/application/providers/client_domain_providers.dart';
import '../../../client/domain/entities/transport_type.dart';
import '../../../trips/domain/entities/trip_location.dart';
import '../../domain/entities/trip_package.dart';
import '../../domain/entities/trip_package_draft.dart';
import '../../domain/entities/trip_package_transport_snapshot.dart';
import 'trip_package_location_picker_sheet.dart';

class TripPackageFormSheet extends ConsumerStatefulWidget {
  const TripPackageFormSheet({
    required this.actorId,
    required this.onSubmit,
    required this.isSubmitting,
    this.onDelete,
    this.package,
    super.key,
  });

  final String actorId;
  final Future<void> Function(TripPackageDraft draft) onSubmit;
  final bool isSubmitting;
  final Future<bool> Function()? onDelete;
  final TripPackage? package;

  @override
  ConsumerState<TripPackageFormSheet> createState() =>
      _TripPackageFormSheetState();
}

class _TripPackageFormSheetState extends ConsumerState<TripPackageFormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  late Future<List<TransportType>> _transportTypesFuture;

  Uint8List? _photoBytes;
  String? _photoContentType;
  TripLocation? _destination;
  final Set<String> _selectedTransportTypeIds = <String>{};
  bool _isActive = true;
  bool _isSubmittingLocally = false;

  bool get _isSubmitting => widget.isSubmitting || _isSubmittingLocally;

  @override
  void initState() {
    super.initState();
    final package = widget.package;
    _nameController = TextEditingController(text: package?.name ?? '');
    _descriptionController = TextEditingController(
      text: package?.description ?? '',
    );
    _priceController = TextEditingController(
      text: package == null ? '' : _formatMinor(package.price.amountMinor),
    );
    _destination = package?.destination;
    _isActive = package?.isActive ?? true;
    _selectedTransportTypeIds.addAll(
      package?.allowedTransportTypes.map((item) => item.id) ??
          const Iterable<String>.empty(),
    );
    _transportTypesFuture = ref.read(getTransportTypesProvider)();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isEditing = widget.package != null;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: AppSpacing.s24,
          right: AppSpacing.s24,
          top: AppSpacing.s24,
          bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.s24,
        ),
        child: FutureBuilder<List<TransportType>>(
          future: _transportTypesFuture,
          builder: (context, snapshot) {
            final transportTypes = snapshot.data ?? const <TransportType>[];
            return SingleChildScrollView(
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
                          onPressed: _isSubmitting
                              ? null
                              : () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    _buildPhotoPreview(),
                    const SizedBox(height: AppSpacing.s12),
                    OutlinedButton.icon(
                      onPressed: _isSubmitting ? null : _pickPhoto,
                      icon: const Icon(Icons.photo_library_outlined),
                      label: Text(l10n.tripPackageManagementPhotoAction),
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: l10n.tripPackageManagementNameLabel,
                      ),
                      validator: AppValidators.compose(<AppFieldValidator>[
                        AppValidators.requiredTrimmed(
                          message: l10n.tripPackageManagementNameError,
                        ),
                        AppValidators.minLength(
                          min: 3,
                          message: l10n.tripPackageManagementNameError,
                        ),
                      ]),
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    _LocationSelectorTile(
                      label:
                          l10n.tripPackageManagementFixedPriceDestinationLabel,
                      value: _destination?.address,
                      hint: l10n.tripPackageManagementDestinationAction,
                      onTap: _isSubmitting ? null : _pickDestination,
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: InputDecoration(
                        labelText: l10n.tripPackageManagementDescriptionLabel,
                      ),
                      minLines: 4,
                      maxLines: 6,
                      validator: AppValidators.compose(<AppFieldValidator>[
                        AppValidators.requiredTrimmed(
                          message: l10n.tripPackageManagementDescriptionError,
                        ),
                        AppValidators.minLength(
                          min: 10,
                          message: l10n.tripPackageManagementDescriptionError,
                        ),
                      ]),
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    TextFormField(
                      controller: _priceController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: l10n.tripPackageManagementFixedPriceLabel,
                      ),
                      validator: AppValidators.moneyAmount(
                        currency: CurrencyCode.eur,
                        requiredMessage: l10n.tripPackageManagementPriceError,
                        invalidMessage: l10n.tripPackageManagementPriceError,
                        outOfRangeMessage: l10n.tripPackageManagementPriceError,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    SwitchListTile.adaptive(
                      value: _isActive,
                      onChanged: _isSubmitting
                          ? null
                          : (value) => setState(() => _isActive = value),
                      title: Text(l10n.tripPackageManagementSalesActiveLabel),
                      subtitle: Text(
                        l10n.tripPackageManagementSalesActiveHint,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    Text(
                      l10n.tripPackageManagementAllowedTransportTypesTitle,
                      style: AppTypography.title,
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    Text(
                      l10n.tripPackageManagementAllowedTransportTypesHint,
                      style: AppTypography.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    if (snapshot.connectionState == ConnectionState.waiting)
                      const Center(child: CircularProgressIndicator())
                    else if (snapshot.hasError)
                      Text(
                        l10n.tripPackageManagementTransportTypeLoadError,
                        style: AppTypography.bodySmall,
                      )
                    else
                      Wrap(
                        spacing: AppSpacing.s8,
                        runSpacing: AppSpacing.s8,
                        children: transportTypes
                            .map(
                              (transportType) => FilterChip(
                                label: Text(transportType.name),
                                selected: _selectedTransportTypeIds.contains(
                                  transportType.id,
                                ),
                                onSelected: _isSubmitting
                                    ? null
                                    : (selected) {
                                        setState(() {
                                          if (selected) {
                                            _selectedTransportTypeIds.add(
                                              transportType.id,
                                            );
                                          } else {
                                            _selectedTransportTypeIds.remove(
                                              transportType.id,
                                            );
                                          }
                                        });
                                      },
                              ),
                            )
                            .toList(growable: false),
                      ),
                    const SizedBox(height: AppSpacing.s24),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: AppPrimaryButton(
                            label: isEditing
                                ? l10n.saveActionLabel
                                : l10n.tripPackageManagementCreateAction,
                            onPressed: _isSubmitting || snapshot.hasError
                                ? null
                                : () => _submit(transportTypes),
                          ),
                        ),
                        if (widget.onDelete != null) ...<Widget>[
                          const SizedBox(width: AppSpacing.s12),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _isSubmitting ? null : _handleDelete,
                              child: Text(
                                l10n.tripPackageManagementDeleteAction,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPhotoPreview() {
    final imageProvider = _photoBytes != null
        ? MemoryImage(_photoBytes!)
        : (widget.package?.photoUrl.trim().isNotEmpty ?? false)
        ? NetworkImage(widget.package!.photoUrl.trim())
        : null;
    return Container(
      width: double.infinity,
      height: 180,
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        image: imageProvider == null
            ? null
            : DecorationImage(
                image: imageProvider as ImageProvider,
                fit: BoxFit.cover,
              ),
      ),
      alignment: Alignment.center,
      child: imageProvider == null
          ? Text(
              AppLocalizations.of(
                context,
              ).tripPackageManagementPhotoPlaceholder,
            )
          : const SizedBox.shrink(),
    );
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 90,
    );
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
  }

  Future<void> _pickDestination() async {
    final l10n = AppLocalizations.of(context);
    final location = await showModalBottomSheet<TripLocation>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      builder: (_) => TripPackageLocationPickerSheet(
        title: l10n.tripPackageManagementDestinationPickerTitle,
        searchLabel: l10n.tripPackageManagementFixedPriceDestinationLabel,
        searchHint: l10n.tripPackageManagementDestinationPickerHint,
      ),
    );
    if (location == null || !mounted) {
      return;
    }
    setState(() {
      _destination = location;
    });
  }

  Future<void> _submit(List<TransportType> transportTypes) async {
    final l10n = AppLocalizations.of(context);
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (_destination == null) {
      _showMessage(l10n.tripPackageManagementDestinationRequiredError);
      return;
    }
    if (_selectedTransportTypeIds.isEmpty) {
      _showMessage(l10n.tripPackageManagementTransportTypeRequiredError);
      return;
    }
    final photoUrl =
        (_photoBytes == null ? widget.package?.photoUrl : null) ?? '';
    if (photoUrl.trim().isEmpty && _photoBytes == null) {
      _showMessage(l10n.tripPackageManagementPhotoRequiredError);
      return;
    }

    final selectedTransportTypes = transportTypes
        .where(
          (transportType) =>
              _selectedTransportTypeIds.contains(transportType.id),
        )
        .map(
          (transportType) => TripPackageTransportSnapshot(
            id: transportType.id,
            name: transportType.name,
            packagePriceMultiplierBasisPoints:
                transportType.packagePriceMultiplierBasisPoints,
          ),
        )
        .toList(growable: false);
    if (selectedTransportTypes.isEmpty) {
      _showMessage(l10n.tripPackageManagementTransportTypeUnavailableError);
      return;
    }

    final amount = double.parse(_priceController.text.replaceAll(',', '.'));
    final amountMinor = (amount * 100).round();
    final draft = TripPackageDraft(
      id: widget.package?.id,
      actorId: widget.actorId,
      name: _nameController.text.trim(),
      photoUrl: photoUrl.trim(),
      description: _descriptionController.text.trim(),
      destination: _destination!,
      price: Money(amountMinor: amountMinor, currency: CurrencyCode.eur),
      allowedTransportTypes: selectedTransportTypes,
      isActive: _isActive,
      photoBytes: _photoBytes,
      photoContentType: _photoContentType,
      snapshotVersion: widget.package?.snapshotVersion,
      archivedAt: widget.package?.archivedAt,
    );

    setState(() {
      _isSubmittingLocally = true;
    });
    try {
      developer.log(
        'A submeter formulário de template de package ${draft.id ?? 'novo'}.',
        name: 'TripPackageFormSheet',
      );
      await widget.onSubmit(draft);
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop();
    } finally {
      if (mounted) {
        setState(() {
          _isSubmittingLocally = false;
        });
      }
    }
  }

  Future<void> _handleDelete() async {
    final onDelete = widget.onDelete;
    if (onDelete == null) {
      return;
    }
    setState(() {
      _isSubmittingLocally = true;
    });
    try {
      final deleted = await onDelete();
      if (!mounted || !deleted) {
        return;
      }
      Navigator.of(context).pop();
    } finally {
      if (mounted) {
        setState(() {
          _isSubmittingLocally = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  String _formatMinor(int amountMinor) {
    return (amountMinor / 100).toStringAsFixed(2).replaceAll('.', ',');
  }
}

class _LocationSelectorTile extends StatelessWidget {
  const _LocationSelectorTile({
    required this.label,
    required this.value,
    required this.hint,
    required this.onTap,
  });

  final String label;
  final String? value;
  final String hint;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.s12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(Icons.location_on_outlined),
        ),
        child: Text(value?.trim().isNotEmpty ?? false ? value! : hint),
      ),
    );
  }
}
