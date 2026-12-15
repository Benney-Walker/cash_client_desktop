/// What a refresh returns: a new access token and, from backends that
/// rotate refresh tokens, the refresh token to use next time.
class RefreshedTokens {
  const RefreshedTokens({required this.accessToken, this.refreshToken});

  final String accessToken;

  /// Null from older backends, which keep the same refresh token.
  final String? refreshToken;
}
