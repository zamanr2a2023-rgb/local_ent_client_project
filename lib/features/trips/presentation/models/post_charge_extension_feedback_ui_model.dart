enum PostChargeExtensionFeedbackTone {
  info,
  warning,
  error,
}

class PostChargeExtensionFeedbackUiModel {
  const PostChargeExtensionFeedbackUiModel({
    required this.message,
    this.detail,
    this.tone = PostChargeExtensionFeedbackTone.info,
  });

  final String message;
  final String? detail;
  final PostChargeExtensionFeedbackTone tone;
}
