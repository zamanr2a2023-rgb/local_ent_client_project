import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/presentation/navigation/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/chat_ops_thread_filter.dart';
import '../../domain/entities/chat_thread.dart';
import '../../domain/entities/chat_thread_type.dart';
import '../providers/chat_thread_provider.dart';

class OpsChatsScreen extends ConsumerStatefulWidget {
  const OpsChatsScreen({super.key});

  @override
  ConsumerState<OpsChatsScreen> createState() => _OpsChatsScreenState();
}

class _OpsChatsScreenState extends ConsumerState<OpsChatsScreen> {
  ChatThreadType? _selectedType;
  bool _onlyNeedsAttention = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final filter = ChatOpsThreadFilter(
      type: _selectedType,
      onlyNeedsAttention: _onlyNeedsAttention,
    );
    final threadsAsync = ref.watch(opsChatThreadsProvider(filter));
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.chatOpsListTitle)),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.s16),
              child: Wrap(
                spacing: AppSpacing.s8,
                runSpacing: AppSpacing.s8,
                children: [
                  ChoiceChip(
                    label: Text(l10n.chatOpsFilterAll),
                    selected: _selectedType == null,
                    onSelected: (_) => setState(() => _selectedType = null),
                  ),
                  ChoiceChip(
                    label: Text(l10n.chatOpsFilterSupport),
                    selected: _selectedType == ChatThreadType.supportClientOps,
                    onSelected: (_) => setState(
                      () => _selectedType = ChatThreadType.supportClientOps,
                    ),
                  ),
                  ChoiceChip(
                    label: Text(l10n.chatOpsFilterTrip),
                    selected: _selectedType == ChatThreadType.tripClientDriver,
                    onSelected: (_) => setState(
                      () => _selectedType = ChatThreadType.tripClientDriver,
                    ),
                  ),
                  FilterChip(
                    label: Text(l10n.chatOpsFilterNeedsAttention),
                    selected: _onlyNeedsAttention,
                    onSelected: (value) =>
                        setState(() => _onlyNeedsAttention = value),
                  ),
                ],
              ),
            ),
            Expanded(
              child: threadsAsync.when(
                data: (threads) {
                  if (threads.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.s24),
                        child: Text(
                          l10n.chatOpsEmptyState,
                          style: AppTypography.body,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.s16,
                      0,
                      AppSpacing.s16,
                      AppSpacing.s24,
                    ),
                    itemBuilder: (context, index) {
                      final thread = threads[index];
                      return ListTile(
                        tileColor: AppColors.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppSpacing.s12),
                          side: const BorderSide(color: AppColors.border),
                        ),
                        title: Text(_titleForThread(l10n, thread)),
                        subtitle: Text(
                          thread.lastMessageText?.trim().isNotEmpty ?? false
                              ? thread.lastMessageText!
                              : l10n.chatOpsNoMessages,
                        ),
                        trailing: thread.needsOpsAttention
                            ? const Icon(Icons.mark_chat_unread_outlined)
                            : const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).pushNamed(
                          AppRoutes.opsChatDetail(thread.id),
                        ),
                      );
                    },
                    separatorBuilder: (_, index) =>
                        const SizedBox(height: AppSpacing.s12),
                    itemCount: threads.length,
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.s24),
                    child: Text(
                      l10n.chatOpsLoadError,
                      style: AppTypography.body,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _titleForThread(AppLocalizations l10n, ChatThread thread) {
    switch (thread.type) {
      case ChatThreadType.supportClientOps:
        return l10n.chatOpsSupportThreadTitle(thread.clientId);
      case ChatThreadType.tripClientDriver:
        return l10n.chatOpsTripThreadTitle(thread.tripId ?? thread.id);
      case ChatThreadType.unknown:
        return thread.id;
    }
  }
}
