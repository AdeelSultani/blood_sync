class PatientModel {
  final String uid;

  final String bloodGroup;

  final int age;

  final String gender;

  final String city;

  final String medicalCondition;

  PatientModel({
    required this.uid,

    required this.bloodGroup,

    required this.age,

    required this.gender,

    required this.city,

    required this.medicalCondition,
  });

  factory PatientModel.fromMap(Map<String, dynamic> map) {
    return PatientModel(
      uid: map['uid'] ?? '',

      bloodGroup: map['bloodGroup'] ?? '',

      age: map['age'] ?? 0,

      gender: map['gender'] ?? '',

      city: map['city'] ?? '',

      medicalCondition: map['medicalCondition'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "uid": uid,

      "bloodGroup": bloodGroup,

      "age": age,

      "gender": gender,

      "city": city,

      "medicalCondition": medicalCondition,
    };
  }
}
