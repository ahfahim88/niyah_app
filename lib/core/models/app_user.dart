/// A Niyyah user profile stored under `/users/{uid}` in Realtime Database.
class AppUser {
  const AppUser({
    required this.uid,
    this.name = '',
    this.email = '',
    this.phone = '',
    this.photo = '',
    this.createdAt,
  });

  final String uid;
  final String name;
  final String email;
  final String phone;
  final String photo;
  final int? createdAt;

  /// A display name, falling back to the email's local part.
  String get displayName {
    if (name.trim().isNotEmpty) return name.trim();
    if (email.contains('@')) return email.split('@').first;
    return 'User';
  }

  factory AppUser.fromMap(String uid, Map<dynamic, dynamic> map) {
    return AppUser(
      uid: uid,
      name: (map['name'] ?? '') as String,
      email: (map['email'] ?? '') as String,
      phone: (map['phone'] ?? '') as String,
      photo: (map['photo'] ?? '') as String,
      createdAt: (map['createdAt'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'email': email,
    'phone': phone,
    'photo': photo,
    if (createdAt != null) 'createdAt': createdAt,
  };

  AppUser copyWith({String? name, String? email, String? phone, String? photo}) {
    return AppUser(
      uid: uid,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      photo: photo ?? this.photo,
      createdAt: createdAt,
    );
  }
}
