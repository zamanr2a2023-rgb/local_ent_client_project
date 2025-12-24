class MapStyle {
  const MapStyle._();

  static const String premium = '''
[
  {"elementType":"geometry","stylers":[{"color":"#f3f5f2"}]},
  {"elementType":"labels.icon","stylers":[{"visibility":"off"}]},
  {"elementType":"labels.text.fill","stylers":[{"color":"#4b4f4c"}]},
  {"elementType":"labels.text.stroke","stylers":[{"color":"#f3f5f2"}]},
  {"featureType":"administrative","elementType":"geometry","stylers":[{"color":"#d7dcd6"}]},
  {"featureType":"landscape.man_made","elementType":"geometry","stylers":[{"color":"#eef1ea"}]},
  {"featureType":"poi","elementType":"geometry","stylers":[{"color":"#e6ebe2"}]},
  {"featureType":"poi.park","elementType":"geometry","stylers":[{"color":"#dbe6d7"}]},
  {"featureType":"road","elementType":"geometry","stylers":[{"color":"#ffffff"}]},
  {"featureType":"road","elementType":"geometry.stroke","stylers":[{"color":"#cfd6ce"}]},
  {"featureType":"road.arterial","elementType":"geometry","stylers":[{"color":"#f8f9f6"}]},
  {"featureType":"transit","elementType":"geometry","stylers":[{"color":"#dfe5dc"}]},
  {"featureType":"water","elementType":"geometry","stylers":[{"color":"#c9dde8"}]}
]
''';
}
