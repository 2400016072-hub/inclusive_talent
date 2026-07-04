class UserModel {
  final String id;
  final String name;
  final String email;
  final String password;
  final String avatar;
  final String role;
  final String skill;
  final String phone;
  final String disability;
  final String createdAt;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.avatar,
    required this.role,
    required this.skill,
    required this.phone,
    required this.disability,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      password: json['password']?.toString() ?? '',
      avatar: json['avatar']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      skill: json['skill']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      disability: json['disability']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'password': password,
      'avatar': avatar,
      'role': role,
      'skill': skill,
      'phone': phone,
      'disability': disability,
    };
  }

  UserModel copyWith({
    String? name,
    String? email,
    String? password,
    String? avatar,
    String? role,
    String? skill,
    String? phone,
    String? disability,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      avatar: avatar ?? this.avatar,
      role: role ?? this.role,
      skill: skill ?? this.skill,
      phone: phone ?? this.phone,
      disability: disability ?? this.disability,
      createdAt: createdAt,
    );
  }
}
