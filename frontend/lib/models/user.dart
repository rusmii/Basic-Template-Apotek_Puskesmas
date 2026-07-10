class User {
  final int id;
  final String username;
  final String role;
  final String? nama;
  final String? email;

  User({
    required this.id,
    required this.username,
    required this.role,
    this.nama,
    this.email,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      username: json['username'] ?? '',
      role: json['role'] ?? 'pasien',
      nama: json['nama'],
      email: json['email'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'role': role,
      'nama': nama,
      'email': email,
    };
  }
}
