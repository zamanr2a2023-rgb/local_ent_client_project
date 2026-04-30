class SupportTicketMessageResult {
  const SupportTicketMessageResult({
    required this.requestId,
    required this.threadId,
    required this.messageId,
    required this.duplicated,
  });

  final String requestId;
  final String threadId;
  final String messageId;
  final bool duplicated;
}
