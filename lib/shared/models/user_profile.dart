class UserProfile {
  String name;
  String role;
  String location;
  String avatarPath;
  int identifications;
  int species;
  int contributions;

  UserProfile({
    required this.name,
    required this.role,
    required this.location,
    required this.avatarPath,
    required this.identifications,
    required this.species,
    required this.contributions,
  });

  UserProfile copyWith({
    String? name,
    String? location,
    String? avatarPath,
  }) {
    return UserProfile(
      name: name ?? this.name,
      role: role,
      location: location ?? this.location,
      avatarPath: avatarPath ?? this.avatarPath,
      identifications: identifications,
      species: species,
      contributions: contributions,
    );
  }
}
