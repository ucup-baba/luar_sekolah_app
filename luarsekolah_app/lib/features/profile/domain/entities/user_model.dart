class UserModel {
  String name;
  String email;
  String dateOfBirth;
  String gender;
  String jobStatus;
  String address;
  String profileImagePath;

  UserModel({
    required this.name,
    required this.email,
    this.dateOfBirth = '',
    this.gender = '',
    this.jobStatus = '',
    this.address = '',
    this.profileImagePath = '',
  });

  // Konversi dari Map (untuk Load dari Storage)
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      dateOfBirth: json['dateOfBirth'] ?? '',
      gender: json['gender'] ?? '',
      jobStatus: json['jobStatus'] ?? '',
      address: json['address'] ?? '',
      profileImagePath: json['profileImagePath'] ?? '',
    );
  }

  // Konversi ke Map (untuk Save ke Storage)
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'dateOfBirth': dateOfBirth,
      'gender': gender,
      'jobStatus': jobStatus,
      'address': address,
      'profileImagePath': profileImagePath,
    };
  }
}
