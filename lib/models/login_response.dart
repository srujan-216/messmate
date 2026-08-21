class LoginResponse {
  final String message;
  final String token;
  final User user;

  LoginResponse({
    required this.message,
    required this.token,
    required this.user,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      message: json["message"],
      token: json["token"],
      user: User.fromJson(json["user"]),
    );
  }
}

class User {
  final String id;
  final String userId;
  final String fullName;
  final String email;
  final String role;
  final String? rollNumber;
  final String? department;
  final String? hostelRoomNumber;
  final bool mustChangePassword;

  User({
    required this.id,
    required this.userId,
    required this.fullName,
    required this.email,
    required this.role,
    this.rollNumber,
    this.department,
    this.hostelRoomNumber,
    required this.mustChangePassword,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json["id"],
      userId: json["userId"],
      fullName: json["fullName"],
      email: json["email"],
      role: json["role"],
      rollNumber: json["rollNumber"],
      department: json["department"],
      hostelRoomNumber: json["hostelRoomNumber"],
      mustChangePassword: json["mustChangePassword"],
    );
  }
}