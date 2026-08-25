class Location {
  final int id;
  final String name;
  final String type; // Division, District, Upazila, Place

  Location({required this.id, required this.name, required this.type});

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      id: json['id'],
      // Backend LocationResponseDTO field is "locationName"
      name: json['locationName'] ?? json['name'],
      type: json['locationType'] ?? 'Place',
    );
  }
}
