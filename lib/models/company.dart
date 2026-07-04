class CompanyModel {
  final String id;
  final String companyName;
  final String email;
  final String password;
  final String phone;
  final String address;
  final String city;
  final String description;
  final String image;
  final String createdAt;

  CompanyModel({
    required this.id,
    required this.companyName,
    required this.email,
    this.password = '',
    required this.phone,
    required this.address,
    required this.city,
    required this.description,
    required this.image,
    required this.createdAt,
  });

  factory CompanyModel.fromJson(Map<String, dynamic> json) {
    return CompanyModel(
      id: json['id']?.toString() ?? '',
      companyName: json['companyName']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      password: json['password']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'companyName': companyName,
      'email': email,
      'password': password,
      'phone': phone,
      'address': address,
      'city': city,
      'description': description,
      'image': image,
    };
  }
}
