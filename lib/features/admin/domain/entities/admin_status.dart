class AdminStatus {
  final bool isAvailable;
  final List<String> missingConfigs;

  const AdminStatus({
    required this.isAvailable,
    required this.missingConfigs,
  });
}
