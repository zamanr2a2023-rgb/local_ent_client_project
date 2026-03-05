import 'dart:developer' as developer;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../core/presentation/validators/app_input_formatters.dart';
import '../../../../core/presentation/validators/app_validators.dart';
import '../../../../core/presentation/validators/form_focus_helper.dart';
import '../../../fleet/domain/entities/vehicle.dart';
import '../../../fleet/domain/entities/vehicle_transport_type.dart';
import 'admin_photo_picker.dart';

enum AdminVehicleFormMode { create, edit }

class AdminVehicleFormPayload {
  final String plate;
  final String model;
  final String capacity;
  final bool isActive;
  final String notes;
  final VehicleTransportType? defaultTransportType;
  final Uint8List? photoBytes;
  final String? photoContentType;

  const AdminVehicleFormPayload({
    required this.plate,
    required this.model,
    required this.capacity,
    required this.isActive,
    required this.notes,
    required this.defaultTransportType,
    required this.photoBytes,
    required this.photoContentType,
  });
}

class AdminVehicleFormSheet extends StatefulWidget {
  const AdminVehicleFormSheet({
    required this.mode,
    required this.onSubmit,
    required this.isSubmitting,
    required this.errorMessage,
    required this.transportTypes,
    this.vehicle,
    super.key,
  });

  final AdminVehicleFormMode mode;
  final Vehicle? vehicle;
  final Future<bool> Function(AdminVehicleFormPayload payload) onSubmit;
  final bool isSubmitting;
  final String? errorMessage;
  final List<VehicleTransportType> transportTypes;

  @override
  State<AdminVehicleFormSheet> createState() => _AdminVehicleFormSheetState();
}

class _AdminVehicleFormSheetState extends State<AdminVehicleFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _plateFieldKey = GlobalKey<FormFieldState<String>>();
  final _modelFieldKey = GlobalKey<FormFieldState<String>>();
  final _capacityFieldKey = GlobalKey<FormFieldState<String>>();
  final _notesFieldKey = GlobalKey<FormFieldState<String>>();
  late final TextEditingController _plateController;
  late final TextEditingController _modelController;
  late final TextEditingController _capacityController;
  late final TextEditingController _notesController;
  late final FocusNode _plateFocusNode;
  late final FocusNode _modelFocusNode;
  late final FocusNode _capacityFocusNode;
  late final FocusNode _notesFocusNode;
  late bool _isActive;
  String? _selectedTransportTypeId;
  Uint8List? _photoBytes;
  String? _photoContentType;

  @override
  void initState() {
    super.initState();
    final vehicle = widget.vehicle;
    _plateController = TextEditingController(text: vehicle?.plate ?? '');
    _modelController = TextEditingController(text: vehicle?.model ?? '');
    _capacityController = TextEditingController(
      text: vehicle == null ? '' : vehicle.capacity.toString(),
    );
    _notesController = TextEditingController(text: vehicle?.notes ?? '');
    _plateFocusNode = FocusNode();
    _modelFocusNode = FocusNode();
    _capacityFocusNode = FocusNode();
    _notesFocusNode = FocusNode();
    _isActive = vehicle?.isActive ?? true;
    _selectedTransportTypeId = vehicle?.defaultTransportType?.id;
  }

  @override
  void dispose() {
    _plateController.dispose();
    _modelController.dispose();
    _capacityController.dispose();
    _notesController.dispose();
    _plateFocusNode.dispose();
    _modelFocusNode.dispose();
    _capacityFocusNode.dispose();
    _notesFocusNode.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: AppTypography.bodySmall,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        borderSide: const BorderSide(color: AppColors.brand),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isCreate = widget.mode == AdminVehicleFormMode.create;
    final transportTypes = _uniqueTransportTypes(widget.transportTypes);
    final selectedTransportTypeId = _resolveSelectedTransportTypeId(
      transportTypes,
      _selectedTransportTypeId,
    );
    final rawBottomInset = MediaQuery.of(context).viewInsets.bottom;
    final safeBottomInset = rawBottomInset.isFinite && rawBottomInset > 0
        ? rawBottomInset
        : 0.0;
    final photoActionLabel =
        (_photoBytes == null && widget.vehicle?.photoUrl == null)
        ? l10n.adminFleetPhotoAddAction
        : l10n.adminFleetPhotoChangeAction;
    final ImageProvider<Object>? photoProvider = _photoBytes != null
        ? MemoryImage(_photoBytes!)
        : (widget.vehicle?.photoUrl != null
              ? NetworkImage(widget.vehicle!.photoUrl!)
              : null);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: AppSpacing.s24,
          right: AppSpacing.s24,
          top: AppSpacing.s24,
          bottom: safeBottomInset + AppSpacing.s24,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        isCreate
                            ? l10n.adminFleetCreateTitle
                            : l10n.adminFleetEditTitle,
                        style: AppTypography.headline,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      color: AppColors.icon,
                      tooltip: l10n.closeActionLabel,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s16),
                if (!isCreate && widget.vehicle != null) ...[
                  Text(
                    widget.vehicle!.plate,
                    style: AppTypography.title,
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  Text(
                    widget.vehicle!.model,
                    style: AppTypography.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.s16),
                ],
                AdminPhotoPicker(
                  title: l10n.adminFleetPhotoLabel,
                  helperText: l10n.adminFleetPhotoHelper,
                  actionLabel: photoActionLabel,
                  previewSize: AppSpacing.s72,
                  imageProvider: photoProvider,
                  onTap: _handlePhotoSelection,
                ),
                const SizedBox(height: AppSpacing.s16),
                TextFormField(
                  key: _plateFieldKey,
                  focusNode: _plateFocusNode,
                  controller: _plateController,
                  decoration: _inputDecoration(l10n.adminFleetPlateLabel),
                  textInputAction: TextInputAction.next,
                  validator: AppValidators.plateBasic(
                    requiredMessage: l10n.adminFleetMissingFieldsError,
                    invalidMessage: 'Introduza uma matrícula válida.',
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: AppSpacing.s12),
                TextFormField(
                  key: _modelFieldKey,
                  focusNode: _modelFocusNode,
                  controller: _modelController,
                  decoration: _inputDecoration(l10n.adminFleetModelLabel),
                  textInputAction: TextInputAction.next,
                  validator: AppValidators.compose([
                    AppValidators.requiredTrimmed(
                      message: l10n.adminFleetMissingFieldsError,
                    ),
                    AppValidators.minLength(
                      min: 2,
                      message: 'Introduza pelo menos 2 caracteres.',
                    ),
                    AppValidators.maxLength(
                      max: 120,
                      message: 'Introduza no máximo 120 caracteres.',
                    ),
                  ]),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: AppSpacing.s12),
                TextFormField(
                  key: _capacityFieldKey,
                  focusNode: _capacityFocusNode,
                  controller: _capacityController,
                  decoration: _inputDecoration(l10n.adminFleetCapacityLabel),
                  keyboardType: TextInputType.number,
                  inputFormatters: [AppInputFormatters.integerOnly],
                  textInputAction: TextInputAction.next,
                  validator: AppValidators.intRange(
                    min: 1,
                    max: 100,
                    requiredMessage: l10n.adminFleetMissingFieldsError,
                    invalidMessage: 'Introduza um número inteiro válido.',
                    outOfRangeMessage:
                        'Introduza uma capacidade entre 1 e 100.',
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: AppSpacing.s12),
                DropdownButtonFormField<String?>(
                  initialValue: selectedTransportTypeId,
                  decoration: _inputDecoration(
                    l10n.adminFleetDefaultTransportLabel,
                  ),
                  items: [
                    DropdownMenuItem<String?>(
                      value: null,
                      child: Text(l10n.adminFleetDefaultTransportPlaceholder),
                    ),
                    ...transportTypes.map(
                      (type) => DropdownMenuItem(
                        value: type.id,
                        child: Text(type.name),
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedTransportTypeId = value;
                    });
                  },
                ),
                const SizedBox(height: AppSpacing.s12),
                TextFormField(
                  key: _notesFieldKey,
                  focusNode: _notesFocusNode,
                  controller: _notesController,
                  decoration: _inputDecoration(l10n.adminFleetNotesLabel),
                  textInputAction: TextInputAction.newline,
                  maxLines: 3,
                  validator: AppValidators.maxLength(
                    max: 500,
                    message: 'Introduza no máximo 500 caracteres.',
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: AppSpacing.s12),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: _isActive,
                  onChanged: (value) {
                    setState(() {
                      _isActive = value;
                    });
                  },
                  title: Text(
                    l10n.adminFleetActiveToggle,
                    style: AppTypography.body,
                  ),
                ),
                if (widget.errorMessage != null) ...[
                  const SizedBox(height: AppSpacing.s8),
                  Text(
                    widget.errorMessage!,
                    style: AppTypography.bodySmall.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.s16),
                AppPrimaryButton(
                  label: isCreate
                      ? l10n.adminFleetCreateAction
                      : l10n.adminFleetSaveAction,
                  onPressed: widget.isSubmitting || !_canSubmit()
                      ? null
                      : _handleSubmit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleSubmit() async {
    developer.log(
      'Submeter formulário de viatura.',
      name: 'AdminVehicleFormSheet',
    );
    final isValid = await FormFocusHelper.focusFirstInvalidOnSubmit(
      context: context,
      formKey: _formKey,
      orderedTargets: <FormFieldFocusTarget>[
        FormFieldFocusTarget(
          fieldKey: _plateFieldKey,
          focusNode: _plateFocusNode,
        ),
        FormFieldFocusTarget(
          fieldKey: _modelFieldKey,
          focusNode: _modelFocusNode,
        ),
        FormFieldFocusTarget(
          fieldKey: _capacityFieldKey,
          focusNode: _capacityFocusNode,
        ),
        FormFieldFocusTarget(
          fieldKey: _notesFieldKey,
          focusNode: _notesFocusNode,
        ),
      ],
    );
    if (!isValid) {
      return;
    }

    final payload = AdminVehicleFormPayload(
      plate: _plateController.text,
      model: _modelController.text,
      capacity: _capacityController.text,
      isActive: _isActive,
      notes: _notesController.text,
      defaultTransportType: _resolveTransportType(
        widget.transportTypes,
        _selectedTransportTypeId,
      ),
      photoBytes: _photoBytes,
      photoContentType: _photoContentType,
    );
    final success = await widget.onSubmit(payload);
    if (!mounted || !success) {
      return;
    }
    Navigator.of(context).pop();
  }

  bool _canSubmit() {
    final plate = _plateController.text.trim();
    final model = _modelController.text.trim();
    final capacity = int.tryParse(_capacityController.text.trim());
    final notes = _notesController.text;
    final plateValid = RegExp(r'^[A-Z0-9][A-Z0-9 -]*$').hasMatch(
      plate.toUpperCase(),
    );
    return plateValid &&
        plate.length >= 2 &&
        plate.length <= 16 &&
        model.length >= 2 &&
        model.length <= 120 &&
        capacity != null &&
        capacity >= 1 &&
        capacity <= 100 &&
        notes.length <= 500;
  }

  Future<void> _handlePhotoSelection() async {
    developer.log(
      'A selecionar fotografia da viatura.',
      name: 'AdminVehicleFormSheet',
    );
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file == null) {
      return;
    }
    final bytes = await file.readAsBytes();
    final contentType = file.mimeType ?? _resolveContentType(file.name);
    if (!mounted) {
      return;
    }
    setState(() {
      _photoBytes = bytes;
      _photoContentType = contentType;
    });
  }

  String _resolveContentType(String filename) {
    final normalized = filename.toLowerCase();
    if (normalized.endsWith('.png')) {
      return 'image/png';
    }
    if (normalized.endsWith('.webp')) {
      return 'image/webp';
    }
    if (normalized.endsWith('.gif')) {
      return 'image/gif';
    }
    return 'image/jpeg';
  }

  VehicleTransportType? _resolveTransportType(
    List<VehicleTransportType> transportTypes,
    String? transportTypeId,
  ) {
    if (transportTypeId == null || transportTypeId.isEmpty) {
      return null;
    }
    for (final type in transportTypes) {
      if (type.id == transportTypeId) {
        return type;
      }
    }
    return null;
  }

  List<VehicleTransportType> _uniqueTransportTypes(
    List<VehicleTransportType> transportTypes,
  ) {
    final unique = <String, VehicleTransportType>{};
    for (final type in transportTypes) {
      final normalizedId = type.id.trim();
      if (normalizedId.isEmpty) {
        developer.log(
          'Tipo de transporte ignorado por id vazio.',
          name: 'AdminVehicleFormSheet',
        );
        continue;
      }
      if (unique.containsKey(normalizedId)) {
        developer.log(
          'Tipo de transporte duplicado detetado: $normalizedId.',
          name: 'AdminVehicleFormSheet',
        );
      }
      unique[normalizedId] = VehicleTransportType(
        id: normalizedId,
        name: type.name,
      );
    }
    return unique.values.toList();
  }

  String? _resolveSelectedTransportTypeId(
    List<VehicleTransportType> transportTypes,
    String? selectedTransportTypeId,
  ) {
    if (selectedTransportTypeId == null) {
      return null;
    }
    for (final type in transportTypes) {
      if (type.id == selectedTransportTypeId) {
        return selectedTransportTypeId;
      }
    }
    developer.log(
      'Seleção de tipo de transporte inválida ignorada: $selectedTransportTypeId.',
      name: 'AdminVehicleFormSheet',
    );
    return null;
  }
}
