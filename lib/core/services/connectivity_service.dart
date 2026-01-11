/// Abstraction for monitoring device connectivity status.
///
/// Provides real-time connectivity information and a stream of connectivity changes.
/// Supports graceful degradation when offline—search results can be cached,
/// estimates degrade to placeholders, and recents/favorites remain accessible.
abstract interface class ConnectivityService {
  /// Whether the device is currently online (has active network connection).
  bool get isOnline;

  /// Stream of connectivity status changes.
  ///
  /// Emits `true` when connectivity is restored, `false` when lost.
  Stream<bool> get onConnectivityChanged;
}
