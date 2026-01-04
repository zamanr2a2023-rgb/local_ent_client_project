class AppConfig {
  const AppConfig({
    this.useMockData = true,
  });

  /// Single switch point for selecting mock vs. backend repositories.
  final bool useMockData;
}
