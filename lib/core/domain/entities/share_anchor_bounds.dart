class ShareAnchorBounds {
  const ShareAnchorBounds({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
  }) : assert(width >= 0, 'width must be non-negative'),
       assert(height >= 0, 'height must be non-negative');

  final double left;
  final double top;
  final double width;
  final double height;
}
