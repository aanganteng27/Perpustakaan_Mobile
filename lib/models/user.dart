class UserProfile {
  final String id;
  final String name;
  final String email;
  final String memberId;
  final String role;
  final bool isActive;
  final String? profilePhoto; // Field baru untuk simpan path/URL foto

  UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.memberId,
    required this.role,
    required this.isActive,
    this.profilePhoto, // Bersifat opsional (bisa null kalau belum upload)
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      memberId: json['member_id'] ?? '',
      role: json['role'] ?? 'user',
      isActive: json['is_active'] == true || json['is_active'] == 1,
      // Ambil field profile_photo dari response backend Laravel
      profilePhoto: json['profile_photo']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'member_id': memberId,
      'role': role,
      'is_active': isActive,
      'profile_photo': profilePhoto,
    };
  }
}
