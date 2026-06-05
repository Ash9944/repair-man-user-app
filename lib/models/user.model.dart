class User {
  final String id;
  final String? firstName;
  final String? lastName;
  final String mobile;
  final String? email;

  User({
    required this.id,
    this.firstName,
    this.lastName,
    required this.mobile,
    this.email,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      mobile: json['mobile'],
      email: json['email'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'mobile': mobile,
    };
  }
}
