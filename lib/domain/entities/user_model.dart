class UserModel {
  final String uid;
  final String email;
  final String username;
  final String role; // 'guest', 'user', 'creator', 'admin'
  final String avatar;

  UserModel({
    required this.uid,
    required this.email,
    required this.username,
    required this.role,
    required this.avatar,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] ?? '',
      email: json['email'] ?? '',
      username: json['username'] ?? 'Ẩn danh',
      role: json['role'] ?? 'user',
      avatar: json['avatar'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'uid': uid,
    'email': email,
    'username': username,
    'role': role,
    'avatar': avatar,
  };
}