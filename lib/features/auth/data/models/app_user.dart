/// The signed-in person.
class AppUser {
  const AppUser({
    required this.id,
    this.name = '',
    this.email = '',
    this.hasPassword = false,
    this.hasGoogle = false,
  });

  final String id;
  final String name;
  final String email;
  final bool hasPassword;
  final bool hasGoogle;

  @override
  bool operator ==(Object other) =>
      other is AppUser &&
      other.id == id &&
      other.name == name &&
      other.email == email &&
      other.hasPassword == hasPassword &&
      other.hasGoogle == hasGoogle;

  @override
  int get hashCode => Object.hash(id, name, email, hasPassword, hasGoogle);
}
