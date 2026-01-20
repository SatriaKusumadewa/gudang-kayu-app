class Profile {
  final String id;
  final String username;
  final String role;
  final DateTime? createdAt;

  Profile({
    required this.id,
    required this.username,
    required this.role,
    this.createdAt,
  });

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json["_id"] ?? "",
      username: json["username"] ?? "",
      role: json["role"] ?? "",
      createdAt: json["createdAt"] != null
          ? DateTime.tryParse(json["createdAt"])
          : null,
    );
  }
}
