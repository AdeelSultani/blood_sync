class HospitalModel {
  final String uid;

  final String licenseNumber;

  final String address;

  final double latitude;

  final double longitude;

  final String contactPerson;

  final bool verified;

  HospitalModel({
    required this.uid,

    required this.licenseNumber,

    required this.address,

    required this.latitude,

    required this.longitude,

    required this.contactPerson,

    this.verified = false,
  });

  factory HospitalModel.fromMap(Map<String, dynamic> map) {
    return HospitalModel(
      uid: map['uid'] ?? '',
      licenseNumber: map['licenseNumber'] ?? '',
      address: map['address'] ?? '',
      latitude: map['latitude'] ?? 0.0,
      longitude: map['longitude'] ?? 0.0,
      contactPerson: map['contactPerson'] ?? '',
      verified: map['verified'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "uid": uid,
      "licenseNumber": licenseNumber,
      "address": address,
      "latitude": latitude,
      "longitude": longitude,
      "contactPerson": contactPerson,
      "verified": verified,
    };
  }
}
