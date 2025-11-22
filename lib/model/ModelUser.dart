// File: lib/model/ModelUser.dart

class ModelUser {
  final int? id; // ID bisa null saat membuat user baru
  final String name;
  final String email;
  final String? role;

  ModelUser({
    this.id,
    required this.name,
    required this.email,
    this.role,
  });

  factory ModelUser.fromJson(Map<String, dynamic> json) {
    return ModelUser(
      id: json['id'] as int?,
      name: json['name'] as String,
      email: json['email'] as String,
      role: json['role'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'email': email,
      if (role != null) 'role': role,
    };
  }
}