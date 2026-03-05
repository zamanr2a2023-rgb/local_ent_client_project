class DisplayIdentity {
  const DisplayIdentity({
    required this.title,
    this.subtitle,
    this.shortReference,
  });

  final String title;
  final String? subtitle;
  final String? shortReference;

  bool get hasSubtitle => subtitle?.trim().isNotEmpty ?? false;
}
