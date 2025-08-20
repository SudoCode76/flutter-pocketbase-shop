class Usuario {
  final String id;
  final String email;
  final String name;
  final String? avatar;
  final DateTime created;
  final DateTime updated;

  Usuario({
    required this.id,
    required this.email,
    required this.name,
    this.avatar,
    required this.created,
    required this.updated,
  });

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      name: json['name'] ?? '',
      avatar: json['avatar'],
      created: DateTime.parse(json['created']),
      updated: DateTime.parse(json['updated']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'avatar': avatar,
      'created': created.toIso8601String(),
      'updated': updated.toIso8601String(),
    };
  }
}