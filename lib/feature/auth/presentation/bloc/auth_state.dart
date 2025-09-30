part of 'auth_bloc.dart';

enum AuthStatus {
  unknown,
  authenticated,
  unauthenticated,
  emailNotVerified,
  loading,
}

sealed class AuthState extends Equatable {
  final AuthStatus status;
  final User? user;
  final String? errorMessage;
  final String? successMessage;

  const AuthState._({
    required this.status,
    this.user,
    this.errorMessage,
    this.successMessage,
  });

  @override
  List<Object> get props => [
    status,
    user?.uid ?? 'null',
    errorMessage ?? 'null',
    successMessage ?? 'null',
  ];
}

class AuthInitial extends AuthState {
  const AuthInitial() : super._(status: AuthStatus.unknown);
}

class AuthLoading extends AuthState {
  const AuthLoading() : super._(status: AuthStatus.loading);
}

class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(User user)
    : super._(status: AuthStatus.authenticated, user: user);
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated([String? errorMessage, String? successMessage])
    : super._(
        status: AuthStatus.unauthenticated,
        errorMessage: errorMessage,
        successMessage: successMessage,
      );
}

class AuthEmailNotVerified extends AuthState {
  const AuthEmailNotVerified(User user, [String? successMessage])
    : super._(
        status: AuthStatus.emailNotVerified,
        user: user,
        successMessage: successMessage,
      );
}
