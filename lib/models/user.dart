class UserModel {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String? token;
  final String? avatar;
  final String? googleId;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.token,
    this.avatar,
    this.googleId,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      token: json['token'],
      avatar: json['avatar'],
      googleId: json['googleId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'token': token,
      'avatar': avatar,
      'googleId': googleId,
    };
  }
}
