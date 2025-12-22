sealed class MapEvent {
  const MapEvent();
}

class MapInitialized extends MapEvent {
  const MapInitialized();
}

class MapCameraUpdated extends MapEvent {
  const MapCameraUpdated({required this.zoom});

  final double zoom;
}
