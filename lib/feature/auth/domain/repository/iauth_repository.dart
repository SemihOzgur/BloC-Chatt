import 'package:firebase_auth/firebase_auth.dart';

abstract class IauthRepository {
  Future<UserCredential> login(String email, String password);
  Future<UserCredential> loginWithGoogle();
  Future<UserCredential> register(String email, String password);
  Future<void> logOut();
  Future<void> resetPassword(String email);
  Future<void> removeAccount();
  User? getCurrentUser();
}
