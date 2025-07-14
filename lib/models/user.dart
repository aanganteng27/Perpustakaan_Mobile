class UserProfile {
  final String id;
  final String name;
  final String email;
  final String memberId;

  UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.memberId,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      memberId: json['member_id'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'email': email, 'member_id': memberId};
  }
}
