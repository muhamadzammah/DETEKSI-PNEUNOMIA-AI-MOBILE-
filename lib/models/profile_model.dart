class Profile {
  final String id;
  final String email;
  final String? fullName;
  final int? umur;
  final int? beratBadan;
  final int? tinggiBadan;
  final String? avatarUrl;

  Profile({
    required this.id,
    required this.email,
    this.fullName,
    this.umur,
    this.beratBadan,
    this.tinggiBadan,
    this.avatarUrl,
  });

  factory Profile.fromMap(Map<String, dynamic> map) {
    return Profile(
      id: map['id'] ?? '',
      email: map['email'] ?? '',
      fullName: map['full_name'],
      umur: map['umur'],
      beratBadan: map['berat_badan'],
      tinggiBadan: map['tinggi_badan'],
      avatarUrl: map['avatar_url'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'umur': umur,
      'berat_badan': beratBadan,
      'tinggi_badan': tinggiBadan,
      'avatar_url': avatarUrl,
    };
  }
}
