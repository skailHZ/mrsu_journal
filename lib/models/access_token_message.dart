class AccessTokenMessage {
  final String accessToken;
  final String tokenType;
  final int expiresIn;
  final String refreshToken;

  AccessTokenMessage({
    required this.accessToken,
    required this.tokenType,
    required this.expiresIn,
    required this.refreshToken,
  });

  factory AccessTokenMessage.fromJson(Map<String, dynamic> json) {
    return AccessTokenMessage(
      accessToken: json['access_token'] ?? '',
      tokenType: json['token_type'] ?? '',
      expiresIn: json['expires_in'] ?? 0,
      refreshToken: json['refresh_token'] ?? '',
    );
  }
}