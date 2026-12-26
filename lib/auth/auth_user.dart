class AuthUser {
  const AuthUser({
    required this.uid,
    required this.email,
    this.isGuest = false,
  });

  final String uid;
  final String? email;
  final bool isGuest;
}
