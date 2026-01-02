/// Domain entity representing an authenticated user.
///
/// This is deliberately small for the PoC but can be extended with additional
/// profile information without impacting the data or presentation layers.
class User {
  final String id;
  final String name;
  final String email;

  const User({
    required this.id,
    required this.name,
    required this.email,
  });
}


