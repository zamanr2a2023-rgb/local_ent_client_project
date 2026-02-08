class TripDriverContact {
  final String driverId;
  final String name;
  final String phone;
  final String? photoUrl;

  const TripDriverContact({
    required this.driverId,
    required this.name,
    required this.phone,
    this.photoUrl,
  });
}
