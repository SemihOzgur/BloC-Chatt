import 'package:bloc_chat_app/feature/auth/data/datasource/iauth_remote_data_source.dart';
import 'package:bloc_chat_app/feature/auth/domain/repository/iauth_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:logger/web.dart';

class AuthRepository implements IauthRepository {
  final IauthRemoteDataSource dataSource;
  final Logger logger;

  AuthRepository({required this.dataSource, required this.logger});

  @override
  User? getCurrentUser() {
    try {
      logger.i('Getting current user');
      final user = dataSource.getCurrentUser();
      if (user != null) {
        logger.i('Current user found: ${user.uid}');
      } else {
        logger.i('No current user found');
      }
      return user;
    } catch (e, stackTrace) {
      logger.e('Error getting current user', error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  @override
  Future<void> logOut() async {
    try {
      logger.i('Logging out user');
      await dataSource.logOut();
      logger.i('User logged out successfully');
    } catch (e, stackTrace) {
      logger.e('Error logging out', error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  @override
  Future<UserCredential> login(String email, String password) async {
    try {
      logger.i('Attempting login for email: $email');
      final userCredential = await dataSource.login(email, password);
      logger.i('Login successful for user: ${userCredential.user?.uid}');
      return userCredential;
    } catch (e, stackTrace) {
      logger.e(
        'Login failed for email: $email',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  @override
  Future<UserCredential> loginWithGoogle() async {
    try {
      logger.i('Attempting Google login');
      final userCredential = await dataSource.loginWithGoogle();
      logger.i('Google login successful for user: ${userCredential.user?.uid}');
      return userCredential;
    } catch (e, stackTrace) {
      logger.e('Google login failed', error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  @override
  Future<UserCredential> register(String email, String password) async {
    try {
      logger.i('Attempting registration for email: $email');
      final userCredential = await dataSource.register(email, password);
      logger.i('Registration successful for user: ${userCredential.user?.uid}');
      return userCredential;
    } catch (e, stackTrace) {
      logger.e(
        'Registration failed for email: $email',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  @override
  Future<void> removeAccount() async {
    try {
      logger.i('Attempting to remove account');
      await dataSource.removeAccount();
      logger.i('Account removal successful');
    } catch (e, stackTrace) {
      logger.e('Account removal failed', error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  @override
  Future<void> resetPassword(String email) async {
    try {
      logger.i('Attempting password reset for email: $email');
      await dataSource.resetPassword(email);
      logger.i('Password reset email sent to: $email');
    } catch (e, stackTrace) {
      logger.e(
        'Password reset failed for email: $email',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }
}
