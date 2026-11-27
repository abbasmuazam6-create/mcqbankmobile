class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    required this.name,
    required this.role,
    required this.active,
  });

  final String uid;
  final String email;
  final String name;
  final String role;
  final bool active;
}