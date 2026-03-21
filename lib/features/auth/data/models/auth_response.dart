class AuthResponse {
  final String accessToken;
  final String refreshToken;
  final String userId;
  final String role;

  const AuthResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.userId,
    required this.role,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    // Handle both wrapped { data: {...} } and flat responses
    final d = json['data'] is Map ? json['data'] as Map<String, dynamic> : json;
    return AuthResponse(
      accessToken: d['accessToken'] as String,
      refreshToken: d['refreshToken'] as String,
      userId: d['userId']?.toString() ?? '',
      role: d['role'] as String? ?? 'SUPPLIER',
    );
  }
}
