class Facility {
  final int id;
  final String name;
  final String? icon;

  Facility({required this.id, required this.name, this.icon});

  factory Facility.fromJson(Map<String, dynamic> json) {
    return Facility(
      id: json['id'],
      // Backend FacilityResponseDTO field is "facilityName"
      name: json['facilityName'] ?? json['name'],
      icon: json['icon'],
    );
  }
}
