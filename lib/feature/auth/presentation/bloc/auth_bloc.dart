import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:logger/web.dart';
import '../../domain/repository/iauth_repository.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final IauthRepository _authRepository;
  final Logger _logger;
  StreamSubscription<User?>? _authSubscription;

  AuthBloc({required IauthRepository authRepository, required Logger logger})
    : _authRepository = authRepository,
      _logger = logger,
      super(const AuthInitial()) {
    on<AuthStatusRequested>(_onAuthStatusRequested);
    on<AuthUserChanged>(_onAuthUserChanged);
    on<AuthLoginRequested>(_onAuthLoginRequested);
    on<AuthGoogleLoginRequested>(_onAuthGoogleLoginRequested);
    on<AuthRegisterRequested>(_onAuthRegisterRequested);
    on<AuthEmailVerificationRequested>(_onAuthEmailVerificationRequested);
    on<AuthEmailVerificationChecked>(_onAuthEmailVerificationChecked);
    on<AuthLogoutRequested>(_onAuthLogoutRequested);
    on<AuthPasswordResetRequested>(_onAuthPasswordResetRequested);
  }

  void _onAuthStatusRequested(
    AuthStatusRequested event,
    Emitter<AuthState> emit,
  ) {
    emit(const AuthLoading());
    _logger.i('Auth status requested, starting stream');

    _authSubscription?.cancel();

    _authSubscription = FirebaseAuth.instance.authStateChanges().listen(
      (user) {
        _logger.i('Auth state changed: ${user?.uid ?? 'null'}');
        add(AuthUserChanged(user));
      },
      onError: (error) {
        _logger.e('Auth stream error: $error');
        add(const AuthUserChanged(null));
      },
    );
  }

  void _onAuthUserChanged(AuthUserChanged event, Emitter<AuthState> emit) {
    final user = event.user;

    if (user == null) {
      _logger.i('User is null - unauthenticated');
      emit(const AuthUnauthenticated());
    } else if (!user.emailVerified) {
      _logger.i('User email not verified: ${user.email}');
      emit(AuthEmailNotVerified(user));
    } else {
      _logger.i('User authenticated: ${user.email}');
      emit(AuthAuthenticated(user));
    }
  }

  Future<void> _onAuthLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    try {
      await _authRepository.login(event.email, event.password);
    } on FirebaseAuthException catch (e) {
      final errorMessage = _mapFirebaseAuthError(e.code);
      emit(AuthUnauthenticated(errorMessage));
    } catch (e) {
      _logger.e('Login error: $e');
      emit(const AuthUnauthenticated('Beklenmeyen bir hata oluştu'));
    }
  }

  Future<void> _onAuthGoogleLoginRequested(
    AuthGoogleLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    try {
      await _authRepository.loginWithGoogle();
    } on FirebaseAuthException catch (e) {
      final errorMessage = _mapFirebaseAuthError(e.code);
      emit(AuthUnauthenticated(errorMessage));
    } catch (e) {
      _logger.e('Google login error: $e');
      emit(const AuthUnauthenticated('Google ile giriş başarısız'));
    }
  }

  Future<void> _onAuthRegisterRequested(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final cred = await _authRepository.register(event.email, event.password);
      await cred.user?.sendEmailVerification();

      emit(
        AuthEmailNotVerified(
          cred.user!,
          'Doğrulama e-postası gönderildi. Lütfen e-postanı kontrol et.',
        ),
      );
    } on FirebaseAuthException catch (e) {
      emit(AuthUnauthenticated(_mapFirebaseAuthError(e.code)));
    } catch (e) {
      _logger.e('Register error: $e');
      emit(const AuthUnauthenticated('Kayıt işlemi başarısız'));
    }
  }

  Future<void> _onAuthEmailVerificationRequested(
    AuthEmailVerificationRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null && !currentUser.emailVerified) {
        await currentUser.sendEmailVerification();
        emit(
          AuthEmailNotVerified(
            currentUser,
            'Doğrulama e-postası gönderildi. Lütfen e-posta kutunuzu kontrol edin.',
          ),
        );
      }
    } catch (e) {
      _logger.e('Email verification send error: $e');
    }
  }

  Future<void> _onAuthEmailVerificationChecked(
    AuthEmailVerificationChecked event,
    Emitter<AuthState> emit,
  ) async {
    try {
      final auth = FirebaseAuth.instance;
      await auth.currentUser?.reload();
      final u = auth.currentUser;

      if (u != null && u.emailVerified) {
        await auth.signOut();
        emit(
          const AuthUnauthenticated(
            null,
            'E-posta doğrulandı. Giriş yapabilirsiniz.',
          ),
        );
        return;
      }

      if (u != null && !u.emailVerified) {
        if (state.status != AuthStatus.emailNotVerified) {
          emit(AuthEmailNotVerified(u));
        }
      }
    } catch (e) {
      _logger.e('Email verification check error: $e');
    }
  }

  Future<void> _onAuthLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      await _authRepository.logOut();

      emit(const AuthUnauthenticated());
    } catch (e) {
      _logger.e('Logout error: $e');
      emit(const AuthUnauthenticated('Çıkış yaparken bir hata oluştu'));
    }
  }

  Future<void> _onAuthPasswordResetRequested(
    AuthPasswordResetRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      await _authRepository.resetPassword(event.email);
      emit(
        AuthUnauthenticated(
          'Şifre sıfırlama e-postası ${event.email} adresine gönderildi',
        ),
      );
    } catch (e) {
      _logger.e('Password reset error: $e');
      emit(
        const AuthUnauthenticated(
          'Şifre sıfırlama e-postası gönderilirken hata oluştu',
        ),
      );
    }
  }

  String _mapFirebaseAuthError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'Bu e-posta adresiyle kayıtlı kullanıcı bulunamadı';
      case 'wrong-password':
        return 'Şifre yanlış';
      case 'invalid-email':
        return 'Geçersiz e-posta adresi';
      case 'user-disabled':
        return 'Bu hesap devre dışı bırakılmış';
      case 'too-many-requests':
        return 'Çok fazla deneme. Lütfen daha sonra tekrar deneyin';
      case 'operation-not-allowed':
        return 'Bu işlem izin verilmiyor';
      case 'weak-password':
        return 'Şifre çok zayıf. En az 6 karakter olmalı';
      case 'email-already-in-use':
        return 'Bu e-posta adresi zaten kullanımda';
      case 'invalid-credential':
        return 'Geçersiz giriş bilgileri';
      default:
        return 'Bir hata oluştu. Lütfen tekrar deneyin';
    }
  }

  @override
  Future<void> close() {
    _authSubscription?.cancel();
    return super.close();
  }
}
