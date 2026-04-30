class ChatThreadIdCodec {
  const ChatThreadIdCodec();

  String supportThreadId(String clientId) {
    return 'support_client_${_sanitize(clientId)}';
  }

  String supportRequestThreadId(String requestId) {
    return 'support_request_${_sanitize(requestId)}';
  }

  String tripThreadId(String tripId) {
    return 'trip_${_sanitize(tripId)}';
  }

  String _sanitize(String value) {
    return value.trim().replaceAll(RegExp('[^a-zA-Z0-9:_-]'), '_');
  }
}
