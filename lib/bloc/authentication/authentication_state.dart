abstract class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthSuccess extends AuthState {
  final int userId;
  final String firstName;
  AuthSuccess(this.userId, this.firstName);
}

class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
}
