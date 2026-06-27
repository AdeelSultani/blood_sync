class DonorModel {
  final String uid;

  final String bloodGroup;

  final int age;

  final String gender;

  final String city;

  final double latitude;

  final double longitude;

  final DateTime? lastDonation;

  final bool eligible;

  final int donationCount;

  final double reliabilityScore;

  DonorModel({
    required this.uid,

    required this.bloodGroup,

    required this.age,

    required this.gender,

    required this.city,

    required this.latitude,

    required this.longitude,

    this.lastDonation,

    this.eligible = true,

    this.donationCount = 0,

    this.reliabilityScore = 100,
  });

  factory DonorModel.fromMap(Map<String, dynamic> map) {
    return DonorModel(
      uid: map['uid'] ?? '',

      bloodGroup: map['bloodGroup'] ?? '',

      age: map['age'] ?? 0,

      gender: map['gender'] ?? '',

      city: map['city'] ?? '',

      latitude: map['latitude'] ?? 0.0,

      longitude: map['longitude'] ?? 0.0,

      eligible: map['eligible'] ?? true,

      donationCount: map['donationCount'] ?? 0,

      reliabilityScore: map['reliabilityScore'] ?? 100,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "uid": uid,

      "bloodGroup": bloodGroup,

      "age": age,

      "gender": gender,

      "city": city,

      "latitude": latitude,

      "longitude": longitude,

      "lastDonation": lastDonation,

      "eligible": eligible,

      "donationCount": donationCount,

      "reliabilityScore": reliabilityScore,
    };
  }
}
