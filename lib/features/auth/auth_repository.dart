abstract interface class AuthRepository {
  /// Returns an access token, or throws UnauthorizedException.
  Future<String> login(String username, String password);
}
