enum AuthMode { online, restoredOnline, offline, unauthenticated }

class AuthState {
  final String? token;
  final String? role;
  final String? username;
  final int? userId;
  final int? storeId;
  final AuthMode mode;
  final bool isLoading;
  final String? error;
  final DateTime? offlineSessionExpiry;

  AuthState({
    this.token,
    this.role,
    this.username,
    this.userId,
    this.storeId,
    this.mode = AuthMode.unauthenticated,
    this.isLoading = false,
    this.error,
    this.offlineSessionExpiry,
  });

  factory AuthState.initial() => AuthState(isLoading: true);

  factory AuthState.unauthenticated() =>
      AuthState(mode: AuthMode.unauthenticated);

  bool get isAuthenticated => mode != AuthMode.unauthenticated;
  bool get isOffline => mode == AuthMode.offline;
  bool get isOnline =>
      mode == AuthMode.online || mode == AuthMode.restoredOnline;
  bool get canPerformPrivilegedOperations => isOnline;

  AuthState copyWith({
    String? token,
    String? role,
    String? username,
    int? userId,
    int? storeId,
    AuthMode? mode,
    bool? isLoading,
    String? error,
    DateTime? offlineSessionExpiry,
  }) {
    return AuthState(
      token: token ?? this.token,
      role: role ?? this.role,
      username: username ?? this.username,
      userId: userId ?? this.userId,
      storeId: storeId ?? this.storeId,
      mode: mode ?? this.mode,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      offlineSessionExpiry: offlineSessionExpiry ?? this.offlineSessionExpiry,
    );
  }
}
