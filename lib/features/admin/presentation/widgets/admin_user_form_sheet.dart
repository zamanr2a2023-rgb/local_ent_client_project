import 'dart:developer' as developer;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../auth/domain/entities/profile_role.dart';
import '../../domain/entities/admin_user.dart';
import 'admin_photo_picker.dart';

enum AdminUserFormMode { create, edit }

class AdminUserFormPayload {
  final String name;
  final String email;
  final String password;
  final String phone;
  final ProfileRole role;
  final bool isActive;
  final bool driverAvailability;
  final Uint8List? photoBytes;
  final String? photoContentType;

  const AdminUserFormPayload({
    required this.name,
    required this.email,
    required this.password,
    required this.phone,
    required this.role,
    required this.isActive,
    required this.driverAvailability,
    required this.photoBytes,
    required this.photoContentType,
  });
}

class AdminUserFormSheet extends StatefulWidget {
  const AdminUserFormSheet({
    required this.mode,
    required this.onSubmit,
    required this.isSubmitting,
    required this.errorMessage,
    this.roleLocked = false,
    this.roleOptions,
    this.user,
    super.key,
  });

  final AdminUserFormMode mode;
  final AdminUser? user;
  final Future<bool> Function(AdminUserFormPayload payload) onSubmit;
  final bool isSubmitting;
  final String? errorMessage;
  final bool roleLocked;
  final List<ProfileRole>? roleOptions;

  @override
  State<AdminUserFormSheet> createState() => _AdminUserFormSheetState();
}

class _AdminUserFormSheetState extends State<AdminUserFormSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  late final TextEditingController _phoneController;
  late ProfileRole _role;
  late bool _isActive;
  late bool _driverAvailability;
  Uint8List? _photoBytes;
  String? _photoContentType;

  @override
  void initState() {
    super.initState();
    final user = widget.user;
    _role = user?.role ?? ProfileRole.client;
    _isActive = user?.isActive ?? true;
    _driverAvailability =
        user?.driverAvailability ?? _role == ProfileRole.driver;
    _nameController = TextEditingController(text: user?.name ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
    _passwordController = TextEditingController();
    _phoneController = TextEditingController(text: user?.phone ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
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
    final isCreate = widget.mode == AdminUserFormMode.create;
    final roleOptions = widget.roleOptions ?? ProfileRole.values;
    final rawBottomInset = MediaQuery.of(context).viewInsets.bottom;
    final safeBottomInset = rawBottomInset.isFinite && rawBottomInset > 0
        ? rawBottomInset
        : 0.0;
    final photoActionLabel =
        (_photoBytes == null && widget.user?.photoUrl == null)
        ? l10n.adminUsersPhotoAddAction
        : l10n.adminUsersPhotoChangeAction;
    final ImageProvider<Object>? photoProvider = _photoBytes != null
        ? MemoryImage(_photoBytes!)
        : (widget.user?.photoUrl != null
              ? NetworkImage(widget.user!.photoUrl!)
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      isCreate
                          ? l10n.adminUsersCreateTitle
                          : l10n.adminUsersEditTitle,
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
              if (!isCreate && widget.user != null) ...[
                Text(
                  widget.user!.name.isNotEmpty
                      ? widget.user!.name
                      : (widget.user!.email ?? ''),
                  style: AppTypography.title,
                ),
                if (widget.user!.email?.isNotEmpty ?? false)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.s4),
                    child: Text(
                      widget.user!.email!,
                      style: AppTypography.bodySmall,
                    ),
                  ),
                const SizedBox(height: AppSpacing.s16),
              ],
              AdminPhotoPicker(
                title: l10n.adminUsersPhotoLabel,
                helperText: l10n.adminUsersPhotoHelper,
                actionLabel: photoActionLabel,
                previewSize: AppSpacing.s72,
                isCircular: true,
                imageProvider: photoProvider,
                onTap: _handlePhotoSelection,
              ),
              const SizedBox(height: AppSpacing.s16),
              TextFormField(
                controller: _nameController,
                decoration: _inputDecoration(l10n.adminUsersNameLabel),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpacing.s12),
              TextFormField(
                controller: _emailController,
                decoration: _inputDecoration(l10n.adminUsersEmailLabel),
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpacing.s12),
              if (isCreate) ...[
                TextFormField(
                  controller: _passwordController,
                  decoration: _inputDecoration(l10n.adminUsersPasswordLabel),
                  obscureText: true,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: AppSpacing.s12),
              ],
              TextFormField(
                controller: _phoneController,
                decoration: _inputDecoration(l10n.adminUsersPhoneLabel),
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.done,
              ),
              const SizedBox(height: AppSpacing.s16),
              DropdownButtonFormField<ProfileRole>(
                initialValue: _role,
                decoration: _inputDecoration(l10n.adminUsersRoleLabel),
                items: roleOptions
                    .map(
                      (role) => DropdownMenuItem(
                        value: role,
                        child: Text(_roleLabel(l10n, role)),
                      ),
                    )
                    .toList(),
                onChanged: widget.roleLocked
                    ? null
                    : (role) {
                        if (role == null) {
                          return;
                        }
                        setState(() {
                          _role = role;
                          if (role != ProfileRole.driver) {
                            _driverAvailability = false;
                          } else if (!_driverAvailability) {
                            _driverAvailability = true;
                          }
                        });
                      },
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
                  l10n.adminUsersActiveToggle,
                  style: AppTypography.body,
                ),
              ),
              if (_role == ProfileRole.driver) ...[
                const SizedBox(height: AppSpacing.s8),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: _driverAvailability,
                  onChanged: (value) {
                    setState(() {
                      _driverAvailability = value;
                    });
                  },
                  title: Text(
                    l10n.adminUsersDriverAvailabilityToggle,
                    style: AppTypography.body,
                  ),
                ),
              ],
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
                    ? l10n.adminUsersCreateAction
                    : l10n.adminUsersSaveAction,
                onPressed: widget.isSubmitting ? null : _handleSubmit,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _roleLabel(AppLocalizations l10n, ProfileRole role) {
    switch (role) {
      case ProfileRole.client:
        return l10n.adminUsersRoleClient;
      case ProfileRole.driver:
        return l10n.adminUsersRoleDriver;
      case ProfileRole.manager:
        return 'Gestor';
      case ProfileRole.admin:
        return l10n.adminUsersRoleAdmin;
    }
  }

  Future<void> _handleSubmit() async {
    developer.log(
      'Submeter formulário de utilizador.',
      name: 'AdminUserFormSheet',
    );
    final payload = AdminUserFormPayload(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      phone: _phoneController.text.trim(),
      role: _role,
      isActive: _isActive,
      driverAvailability: _driverAvailability,
      photoBytes: _photoBytes,
      photoContentType: _photoContentType,
    );
    final success = await widget.onSubmit(payload);
    if (!mounted || !success) {
      return;
    }
    Navigator.of(context).pop();
  }

  Future<void> _handlePhotoSelection() async {
    developer.log(
      'A selecionar fotografia do utilizador.',
      name: 'AdminUserFormSheet',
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
}
