class PlaceAutocompletePolicy {
  const PlaceAutocompletePolicy({
    required this.countryCodes,
    required this.usesLocationBias,
  });

  final List<String> countryCodes;
  final bool usesLocationBias;
}
