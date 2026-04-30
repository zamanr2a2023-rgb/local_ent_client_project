import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import 'shared_chat_thread_screen.dart';

class TripChatReadOnlyScreen extends StatelessWidget {
  const TripChatReadOnlyScreen({
    required this.threadId,
    super.key,
  });

  final String threadId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Chat da viagem')),
      body: SharedChatThreadScreen(
        threadId: threadId,
        emptyTitle: 'Chat da viagem',
        emptyDescription: 'Ainda não existem mensagens nesta viagem.',
        readOnly: true,
      ),
    );
  }
}
