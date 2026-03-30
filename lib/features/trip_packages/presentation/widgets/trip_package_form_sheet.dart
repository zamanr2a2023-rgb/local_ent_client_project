import 'dart:developer' as developer;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../app/ui/components/app_bottom_sheet.dart';
import '../../../../core/domain/value_objects/money.dart';
import '../../../../core/presentation/validators/app_validators.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../trips/domain/entities/trip_location.dart';
import '../../domain/entities/trip_package.dart';
import '../../domain/entities/trip_package_draft.dart';
import '../../domain/entities/trip_package_meeting_point.dart';
import '../../domain/entities/trip_package_meeting_point_mode.dart';
import '../../domain/entities/trip_package_slot_definition.dart';
import '../../domain/entities/trip_package_weekday.dart';

class TripPackageFormSheet extends StatefulWidget {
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
  State<TripPackageFormSheet> createState() => _TripPackageFormSheetState();
}

class _TripPackageFormSheetState extends State<TripPackageFormSheet> {
  static const String _capeVerdeTimeZone = 'Atlantic/Cape_Verde';
  static const List<_DurationOption> _minimumDeadlineOptions =
      <_DurationOption>[
        _DurationOption(minutes: 60, label: '1 hora antes'),
        _DurationOption(minutes: 120, label: '2 horas antes'),
        _DurationOption(minutes: 180, label: '3 horas antes'),
        _DurationOption(minutes: 360, label: '6 horas antes'),
        _DurationOption(minutes: 720, label: '12 horas antes'),
        _DurationOption(minutes: 1440, label: '1 dia antes'),
        _DurationOption(minutes: 2880, label: '2 dias antes'),
        _DurationOption(minutes: 4320, label: '3 dias antes'),
        _DurationOption(minutes: 10080, label: '7 dias antes'),
        _DurationOption(minutes: 20160, label: '14 dias antes'),
        _DurationOption(minutes: 43200, label: '30 dias antes'),
      ];
  static const List<_DurationOption> _reminderOptions = <_DurationOption>[
    _DurationOption(minutes: 30, label: '30 minutos antes'),
    _DurationOption(minutes: 60, label: '1 hora antes'),
    _DurationOption(minutes: 120, label: '2 horas antes'),
    _DurationOption(minutes: 180, label: '3 horas antes'),
    _DurationOption(minutes: 360, label: '6 horas antes'),
    _DurationOption(minutes: 720, label: '12 horas antes'),
    _DurationOption(minutes: 1440, label: '1 dia antes'),
    _DurationOption(minutes: 2880, label: '2 dias antes'),
    _DurationOption(minutes: 4320, label: '3 dias antes'),
    _DurationOption(minutes: 10080, label: '7 dias antes'),
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _destinationLabelController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _pricePerSeatController;
  late final TextEditingController _defaultSeatsTotalController;
  late final TextEditingController _defaultMinimumConfirmedSeatsController;
  late final TextEditingController _fixedMeetingPointLabelController;

  final List<_SlotDraft> _slotDrafts = <_SlotDraft>[];
  final Set<TripPackageWeekday> _selectedWeekdays = <TripPackageWeekday>{};

  TripPackageMeetingPointMode _meetingPointMode =
      TripPackageMeetingPointMode.definedLater;
  bool _isActive = true;
  Uint8List? _photoBytes;
  String? _photoContentType;
  int _slotCounter = 0;
  late int _minimumDeadlineMinutes;
  late int _reminderOffsetMinutes;
  bool _isSubmittingLocally = false;

  bool get _isSubmitting => widget.isSubmitting || _isSubmittingLocally;

  @override
  void initState() {
    super.initState();
    final package = widget.package;
    _nameController = TextEditingController(text: package?.name ?? '');
    _destinationLabelController = TextEditingController(
      text: package?.destinationLabel ?? '',
    );
    _descriptionController = TextEditingController(
      text: package?.description ?? '',
    );
    _pricePerSeatController = TextEditingController(
      text: package == null
          ? ''
          : _formatMinor(package.pricePerSeat.amountMinor),
    );
    _defaultSeatsTotalController = TextEditingController(
      text: package?.defaultSeatsTotal.toString() ?? '10',
    );
    _defaultMinimumConfirmedSeatsController = TextEditingController(
      text: package?.defaultMinimumConfirmedSeats.toString() ?? '4',
    );
    _fixedMeetingPointLabelController = TextEditingController(
      text: package?.fixedMeetingPoint?.label ?? '',
    );
    _minimumDeadlineMinutes = _resolveDurationSelection(
      value: package?.minimumConfirmedSeatsDeadlineOffsetMinutes ?? 1440,
      options: _minimumDeadlineOptions,
    );
    _reminderOffsetMinutes = _resolveDurationSelection(
      value: package?.defaultReminderOffsetMinutes ?? 180,
      options: _reminderOptions,
      maxExclusive: _minimumDeadlineMinutes,
    );

    _selectedWeekdays.addAll(
      package?.operatingWeekdays ??
          <TripPackageWeekday>[
            TripPackageWeekday.saturday,
            TripPackageWeekday.sunday,
          ],
    );
    _meetingPointMode =
        package?.meetingPointMode ?? TripPackageMeetingPointMode.definedLater;
    _isActive = package?.isActive ?? true;

    final initialSlots =
        package?.slotDefinitions ??
        <TripPackageSlotDefinition>[
          const TripPackageSlotDefinition(
            slotId: 'slot_1',
            label: 'Manhã',
            startMinutesLocal: 8 * 60,
            endMinutesLocal: 12 * 60,
          ),
        ];
    for (final slot in initialSlots) {
      _slotDrafts.add(
        _SlotDraft(
          id: slot.slotId,
          labelController: TextEditingController(text: slot.label),
          startController: TextEditingController(
            text: _formatClock(slot.startMinutesLocal),
          ),
          endController: TextEditingController(
            text: _formatClock(slot.endMinutesLocal),
          ),
        ),
      );
    }
    _slotCounter = _slotDrafts.length;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _destinationLabelController.dispose();
    _descriptionController.dispose();
    _pricePerSeatController.dispose();
    _defaultSeatsTotalController.dispose();
    _defaultMinimumConfirmedSeatsController.dispose();
    _fixedMeetingPointLabelController.dispose();
    for (final slot in _slotDrafts) {
      slot.dispose();
    }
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
      child: Stack(
        children: <Widget>[
          Padding(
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
                            isEditing ? 'Editar pacote' : 'Criar pacote',
                            style: AppTypography.headline,
                          ),
                        ),
                        IconButton(
                          onPressed: _isSubmitting
                              ? null
                              : () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close),
                          color: AppColors.icon,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    _buildPhotoPreview(context),
                    const SizedBox(height: AppSpacing.s12),
                    OutlinedButton.icon(
                      onPressed: _isSubmitting ? null : _pickPhoto,
                      icon: const Icon(Icons.photo_library_outlined),
                      label: Text(l10n.tripPackageManagementPhotoAction),
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Nome do pacote',
                      ),
                      validator: AppValidators.compose(<AppFieldValidator>[
                        AppValidators.requiredTrimmed(
                          message: 'Introduza o nome do pacote.',
                        ),
                        AppValidators.minLength(
                          min: 3,
                          message: 'Introduza pelo menos 3 caracteres.',
                        ),
                      ]),
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    TextFormField(
                      controller: _destinationLabelController,
                      decoration: const InputDecoration(labelText: 'Destino'),
                      validator: AppValidators.requiredTrimmed(
                        message: 'Introduza o destino.',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    _FieldSection(
                      label: 'Descrição',
                      onInfoTap: () => _showFieldInfo(
                        title: 'Descrição',
                        description:
                            'Use este campo para resumir a experiência, as atividades, o que está incluído, o que não está incluído, recomendações e notas de reserva.',
                      ),
                      child: TextFormField(
                        controller: _descriptionController,
                        decoration: const InputDecoration(),
                        maxLines: 6,
                        validator: AppValidators.minLength(
                          min: 10,
                          message: 'Introduza uma descrição mais completa.',
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    _FieldSection(
                      label: 'Fuso horário',
                      onInfoTap: () => _showFieldInfo(
                        title: 'Fuso horário',
                        description:
                            'Este produto usa sempre o fuso horário de Cabo Verde. O horário é fixo para todas as saídas deste pacote.',
                      ),
                      child: InputDecorator(
                        decoration: const InputDecoration(),
                        child: Text(
                          'Cabo Verde ($_capeVerdeTimeZone)',
                          style: AppTypography.body,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    Text('Dias de operação', style: AppTypography.title),
                    const SizedBox(height: AppSpacing.s8),
                    Wrap(
                      spacing: AppSpacing.s8,
                      runSpacing: AppSpacing.s8,
                      children: TripPackageWeekday.values
                          .map(
                            (weekday) => FilterChip(
                              label: Text(_weekdayLabel(weekday)),
                              selected: _selectedWeekdays.contains(weekday),
                              onSelected: _isSubmitting
                                  ? null
                                  : (selected) {
                                      setState(() {
                                        if (selected) {
                                          _selectedWeekdays.add(weekday);
                                        } else {
                                          _selectedWeekdays.remove(weekday);
                                        }
                                      });
                                    },
                            ),
                          )
                          .toList(growable: false),
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text('Horários', style: AppTypography.title),
                        ),
                        TextButton.icon(
                          onPressed: _isSubmitting ? null : _addSlot,
                          icon: const Icon(Icons.add),
                          label: const Text('Adicionar horário'),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    ..._slotDrafts.map(
                      (slot) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.s12),
                        child: _SlotEditor(
                          slot: slot,
                          onRemove: _slotDrafts.length == 1 || _isSubmitting
                              ? null
                              : () => _removeSlot(slot),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    TextFormField(
                      controller: _pricePerSeatController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Preço por pessoa',
                      ),
                      validator: AppValidators.moneyAmount(
                        currency: CurrencyCode.eur,
                        requiredMessage: 'Introduza o preço por pessoa.',
                        invalidMessage: 'Introduza um preço válido.',
                        outOfRangeMessage: 'Introduza um preço válido.',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    TextFormField(
                      controller: _defaultSeatsTotalController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Número total de vagas',
                      ),
                      validator: AppValidators.intRange(
                        min: 1,
                        max: 999,
                        requiredMessage: 'Introduza o número de vagas.',
                        invalidMessage: 'Introduza um número inteiro válido.',
                        outOfRangeMessage: 'Introduza entre 1 e 999 vagas.',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    TextFormField(
                      controller: _defaultMinimumConfirmedSeatsController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Mínimo de pessoas para confirmar',
                      ),
                      validator: AppValidators.intRange(
                        min: 1,
                        max: 999,
                        requiredMessage: 'Introduza o mínimo de confirmação.',
                        invalidMessage: 'Introduza um número inteiro válido.',
                        outOfRangeMessage: 'Introduza um valor entre 1 e 999.',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    _FieldSection(
                      label: 'Prazo para confirmar ou cancelar',
                      onInfoTap: () => _showFieldInfo(
                        title: 'Prazo para confirmar ou cancelar',
                        description:
                            'Escolha quanto tempo antes da saída a decisão mínima fica fechada. Depois desse momento, a saída já não deve ser confirmada nem cancelada automaticamente por falta de participantes.',
                      ),
                      child: DropdownButtonFormField<int>(
                        initialValue: _minimumDeadlineMinutes,
                        decoration: const InputDecoration(),
                        items: _minimumDeadlineOptions
                            .map(
                              (option) => DropdownMenuItem<int>(
                                value: option.minutes,
                                child: Text(option.label),
                              ),
                            )
                            .toList(growable: false),
                        onChanged: _isSubmitting
                            ? null
                            : (value) {
                                if (value == null) {
                                  return;
                                }
                                setState(() {
                                  _minimumDeadlineMinutes = value;
                                  if (_reminderOffsetMinutes >=
                                      _minimumDeadlineMinutes) {
                                    _reminderOffsetMinutes =
                                        _bestReminderFallbackForDeadline(
                                          _minimumDeadlineMinutes,
                                        );
                                  }
                                });
                              },
                        validator: (value) =>
                            value == null ? 'Selecione o prazo mínimo.' : null,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    _FieldSection(
                      label: 'Envio do lembrete',
                      onInfoTap: () => _showFieldInfo(
                        title: 'Envio do lembrete',
                        description:
                            'O lembrete é enviado depois da decisão mínima e antes da saída. Escolha um momento que ainda dê contexto útil ao cliente sem colidir com o cutoff de confirmação.',
                      ),
                      child: DropdownButtonFormField<int>(
                        initialValue: _reminderOffsetMinutes,
                        decoration: const InputDecoration(),
                        items: _availableReminderOptions
                            .map(
                              (option) => DropdownMenuItem<int>(
                                value: option.minutes,
                                child: Text(option.label),
                              ),
                            )
                            .toList(growable: false),
                        onChanged: _isSubmitting
                            ? null
                            : (value) {
                                if (value == null) {
                                  return;
                                }
                                setState(() {
                                  _reminderOffsetMinutes = value;
                                });
                              },
                        validator: (value) => value == null
                            ? 'Selecione quando enviar o lembrete.'
                            : null,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    Text('Ponto de encontro', style: AppTypography.title),
                    const SizedBox(height: AppSpacing.s8),
                    SegmentedButton<TripPackageMeetingPointMode>(
                      segments:
                          const <ButtonSegment<TripPackageMeetingPointMode>>[
                            ButtonSegment<TripPackageMeetingPointMode>(
                              value: TripPackageMeetingPointMode.definedLater,
                              label: Text('Definido depois'),
                            ),
                            ButtonSegment<TripPackageMeetingPointMode>(
                              value: TripPackageMeetingPointMode.fixed,
                              label: Text('Fixo'),
                            ),
                          ],
                      selected: <TripPackageMeetingPointMode>{
                        _meetingPointMode,
                      },
                      onSelectionChanged: _isSubmitting
                          ? null
                          : (selection) {
                              setState(() {
                                _meetingPointMode = selection.first;
                              });
                            },
                    ),
                    if (_meetingPointMode ==
                        TripPackageMeetingPointMode.fixed) ...<Widget>[
                      const SizedBox(height: AppSpacing.s12),
                      TextFormField(
                        controller: _fixedMeetingPointLabelController,
                        decoration: const InputDecoration(
                          labelText: 'Descrição do ponto de encontro fixo',
                        ),
                        validator: AppValidators.requiredTrimmed(
                          message: 'Introduza o ponto de encontro fixo.',
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.s12),
                    SwitchListTile(
                      value: _isActive,
                      onChanged: _isSubmitting
                          ? null
                          : (value) {
                              setState(() {
                                _isActive = value;
                              });
                            },
                      title: const Text('Pacote ativo'),
                      contentPadding: EdgeInsets.zero,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    AppPrimaryButton(
                      label: l10n.saveActionLabel,
                      onPressed: _isSubmitting ? null : _submit,
                    ),
                    if (isEditing && widget.onDelete != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.s12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _isSubmitting ? null : _deletePackage,
                          icon: const Icon(Icons.delete_outline),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.error,
                            side: const BorderSide(color: AppColors.error),
                          ),
                          label: const Text('Eliminar pacote'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (_isSubmitting)
            Positioned.fill(
              child: ColoredBox(
                color: AppColors.overlay.withValues(alpha: 0.24),
                child: const Center(
                  child: CircularProgressIndicator(),
                ),
              ),
            ),
        ],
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
        'Falha ao escolher a fotografia do pacote.',
        name: 'TripPackageFormSheet',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> _deletePackage() async {
    final onDelete = widget.onDelete;
    if (onDelete == null) {
      return;
    }
    setState(() {
      _isSubmittingLocally = true;
    });
    try {
      final wasDeleted = await onDelete();
      if (!mounted || !wasDeleted) {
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

  void _addSlot() {
    setState(() {
      _slotCounter += 1;
      _slotDrafts.add(
        _SlotDraft(
          id: 'slot_$_slotCounter',
          labelController: TextEditingController(text: 'Horário $_slotCounter'),
          startController: TextEditingController(text: '08:00'),
          endController: TextEditingController(text: '12:00'),
        ),
      );
    });
  }

  void _removeSlot(_SlotDraft slot) {
    setState(() {
      _slotDrafts.remove(slot);
      slot.dispose();
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if ((_photoBytes == null) &&
        (widget.package?.photoUrl.trim().isEmpty ?? true)) {
      _showError('A fotografia do pacote é obrigatória.');
      return;
    }
    if (_selectedWeekdays.isEmpty) {
      _showError('Selecione pelo menos um dia de operação.');
      return;
    }

    final slots = <TripPackageSlotDefinition>[];
    for (final slot in _slotDrafts) {
      final label = slot.labelController.text.trim();
      final startMinutes = _parseClock(slot.startController.text);
      final endMinutes = _parseClock(slot.endController.text);
      if (label.isEmpty || startMinutes == null || endMinutes == null) {
        _showError('Preencha todos os horários com um formato HH:mm válido.');
        return;
      }
      if (endMinutes <= startMinutes) {
        _showError('A hora final tem de ser posterior à hora inicial.');
        return;
      }
      slots.add(
        TripPackageSlotDefinition(
          slotId: slot.id,
          label: label,
          startMinutesLocal: startMinutes,
          endMinutesLocal: endMinutes,
        ),
      );
    }

    final seatsTotal = int.tryParse(_defaultSeatsTotalController.text.trim());
    final minimumConfirmedSeats = int.tryParse(
      _defaultMinimumConfirmedSeatsController.text.trim(),
    );
    if (seatsTotal == null || minimumConfirmedSeats == null) {
      _showError('Preencha os campos numéricos com valores válidos.');
      return;
    }
    if (minimumConfirmedSeats > seatsTotal) {
      _showError('O mínimo de confirmação não pode exceder as vagas totais.');
      return;
    }
    if (_reminderOffsetMinutes >= _minimumDeadlineMinutes) {
      _showError(
        'O lembrete tem de acontecer depois da decisão mínima de confirmação.',
      );
      return;
    }

    final description = _descriptionController.text.trim();
    developer.log(
      'A preparar submissao do pacote '
      '(edicao=${widget.package != null}, timezone=$_capeVerdeTimeZone, '
      'prazoMinimo=$_minimumDeadlineMinutes, lembrete=$_reminderOffsetMinutes).',
      name: 'TripPackageFormSheet',
    );

    final fixedMeetingPoint =
        _meetingPointMode == TripPackageMeetingPointMode.fixed
        ? TripPackageMeetingPoint(
            label: _fixedMeetingPointLabelController.text.trim(),
            location: _buildFixedMeetingPointLocation(),
          )
        : null;

    setState(() {
      _isSubmittingLocally = true;
    });
    try {
      await widget.onSubmit(
        TripPackageDraft(
          id: widget.package?.id,
          actorId: widget.actorId,
          name: _nameController.text.trim(),
          photoUrl: widget.package?.photoUrl ?? '',
          destinationLabel: _destinationLabelController.text.trim(),
          description: description,
          experience: description,
          activities: description,
          includesText: description,
          excludesText: description,
          recommendationsText: description,
          bookingAdvice: description,
          timeZone: _capeVerdeTimeZone,
          operatingWeekdays: _selectedWeekdays.toList(growable: false)
            ..sort(
              (left, right) => left.isoWeekday.compareTo(right.isoWeekday),
            ),
          slotDefinitions: slots,
          pricePerSeat: Money(
            amountMinor:
                AppValidators.parseMoneyToMinor(
                  raw: _pricePerSeatController.text,
                  currency: CurrencyCode.eur,
                ) ??
                0,
            currency: CurrencyCode.eur,
          ),
          defaultSeatsTotal: seatsTotal,
          defaultMinimumConfirmedSeats: minimumConfirmedSeats,
          minimumConfirmedSeatsDeadlineOffsetMinutes: _minimumDeadlineMinutes,
          defaultReminderOffsetMinutes: _reminderOffsetMinutes,
          meetingPointMode: _meetingPointMode,
          fixedMeetingPoint: fixedMeetingPoint,
          isActive: _isActive,
          photoBytes: _photoBytes,
          photoContentType: _photoContentType,
          snapshotVersion: widget.package?.snapshotVersion,
          archivedAt: widget.package?.archivedAt,
        ),
      );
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

  TripLocation? _buildFixedMeetingPointLocation() {
    final existingLocation = widget.package?.fixedMeetingPoint?.location;
    if (_meetingPointMode != TripPackageMeetingPointMode.fixed ||
        existingLocation == null) {
      return null;
    }
    return existingLocation;
  }

  int? _parseClock(String rawValue) {
    final match = RegExp(r'^(\d{2}):(\d{2})$').firstMatch(rawValue.trim());
    if (match == null) {
      return null;
    }
    final hours = int.tryParse(match.group(1)!);
    final minutes = int.tryParse(match.group(2)!);
    if (hours == null ||
        minutes == null ||
        hours < 0 ||
        hours > 23 ||
        minutes < 0 ||
        minutes > 59) {
      return null;
    }
    return (hours * 60) + minutes;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  String _formatMinor(int value) {
    return (value / 100).toStringAsFixed(2).replaceAll('.', ',');
  }

  static String _formatClock(int minutes) {
    final hours = (minutes ~/ 60).toString().padLeft(2, '0');
    final mins = (minutes % 60).toString().padLeft(2, '0');
    return '$hours:$mins';
  }

  String _weekdayLabel(TripPackageWeekday weekday) {
    return switch (weekday) {
      TripPackageWeekday.monday => 'Segunda',
      TripPackageWeekday.tuesday => 'Terça',
      TripPackageWeekday.wednesday => 'Quarta',
      TripPackageWeekday.thursday => 'Quinta',
      TripPackageWeekday.friday => 'Sexta',
      TripPackageWeekday.saturday => 'Sábado',
      TripPackageWeekday.sunday => 'Domingo',
    };
  }

  Future<void> _showFieldInfo({
    required String title,
    required String description,
  }) {
    return AppBottomSheet.show(
      context: context,
      title: title,
      description: description,
      primaryActionLabel: 'Fechar',
      onPrimaryAction: () => Navigator.of(context).pop(),
    );
  }

  List<_DurationOption> get _availableReminderOptions {
    return _reminderOptions
        .where((option) => option.minutes < _minimumDeadlineMinutes)
        .toList(growable: false);
  }

  int _resolveDurationSelection({
    required int value,
    required List<_DurationOption> options,
    int? maxExclusive,
  }) {
    final validOptions = maxExclusive == null
        ? options
        : options.where((option) => option.minutes < maxExclusive).toList();
    if (validOptions.any((option) => option.minutes == value)) {
      return value;
    }
    return validOptions.last.minutes;
  }

  int _bestReminderFallbackForDeadline(int deadlineMinutes) {
    final options = _availableReminderOptions;
    return options.isNotEmpty
        ? options.last.minutes
        : _reminderOptions.first.minutes;
  }
}

class _DurationOption {
  const _DurationOption({
    required this.minutes,
    required this.label,
  });

  final int minutes;
  final String label;
}

class _SlotEditor extends StatelessWidget {
  const _SlotEditor({
    required this.slot,
    required this.onRemove,
  });

  final _SlotDraft slot;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        color: AppColors.brandContainer,
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: TextFormField(
                  controller: slot.labelController,
                  decoration: const InputDecoration(labelText: 'Etiqueta'),
                  validator: AppValidators.requiredTrimmed(
                    message: 'Introduza a etiqueta do horário.',
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              IconButton(
                onPressed: onRemove,
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          Row(
            children: <Widget>[
              Expanded(
                child: TextFormField(
                  controller: slot.startController,
                  decoration: const InputDecoration(labelText: 'Início'),
                  validator: AppValidators.timeHHmm(
                    requiredMessage: 'Introduza a hora de início.',
                    invalidMessage: 'Use o formato HH:mm.',
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: TextFormField(
                  controller: slot.endController,
                  decoration: const InputDecoration(labelText: 'Fim'),
                  validator: AppValidators.timeHHmm(
                    requiredMessage: 'Introduza a hora de fim.',
                    invalidMessage: 'Use o formato HH:mm.',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SlotDraft {
  _SlotDraft({
    required this.id,
    required this.labelController,
    required this.startController,
    required this.endController,
  });

  final String id;
  final TextEditingController labelController;
  final TextEditingController startController;
  final TextEditingController endController;

  void dispose() {
    labelController.dispose();
    startController.dispose();
    endController.dispose();
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({
    required this.text,
    this.onInfoTap,
  });

  final String text;
  final VoidCallback? onInfoTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(text),
        if (onInfoTap != null) ...<Widget>[
          const SizedBox(width: AppSpacing.s4),
          GestureDetector(
            onTap: onInfoTap,
            behavior: HitTestBehavior.opaque,
            child: const Icon(
              Icons.info_outline,
              size: 18,
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ],
    );
  }
}

class _FieldSection extends StatelessWidget {
  const _FieldSection({
    required this.label,
    required this.child,
    this.onInfoTap,
  });

  final String label;
  final Widget child;
  final VoidCallback? onInfoTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _FieldLabel(text: label, onInfoTap: onInfoTap),
        const SizedBox(height: AppSpacing.s8),
        child,
      ],
    );
  }
}
