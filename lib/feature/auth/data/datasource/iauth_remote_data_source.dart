import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

abstract class IauthRemoteDataSource {
  Future<UserCredential> login(String email, String password);
  Future<UserCredential> loginWithGoogle();
  Future<UserCredential> register(String email, String password);
  Future<void> logOut();
  Future<void> resetPassword(String email);
  Future<void> removeAccount();
  User? getCurrentUser();
}

class AuthRemoteDataSourceImpl implements IauthRemoteDataSource {
  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _gsi = GoogleSignIn.instance;

  final String? _clientId;
  final String? _serverClientId;
  bool _initialized = false;

  AuthRemoteDataSourceImpl(
    this._firebaseAuth, {
    String? clientId,
    String? serverClientId,
  }) : _clientId = clientId,
       _serverClientId = serverClientId;

  @override
  User? getCurrentUser() => _firebaseAuth.currentUser;

  @override
  Future<UserCredential> login(String email, String password) {
    return _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  @override
  Future<UserCredential> register(String email, String password) {
    return _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  @override
  Future<void> resetPassword(String email) {
    return _firebaseAuth.sendPasswordResetEmail(email: email);
  }

  @override
  Future<void> logOut() async {
    await _firebaseAuth.signOut();
    try {
      await _gsi.disconnect();
    } catch (_) {}
  }

  @override
  Future<UserCredential> loginWithGoogle() async {
    await _ensureGoogleInitialized();

    try {
      if (!_gsi.supportsAuthenticate()) {
        throw FirebaseAuthException(
          code: 'platform-not-supported',
          message: 'GoogleSignIn.authenticate() bu platformda desteklenmiyor.',
        );
      }

      final GoogleSignInAccount account = await _gsi.authenticate();

      // v7.x: accessToken yok; sadece idToken kullanın.
      final tokens = account.authentication;
      final String? idToken = tokens.idToken;

      if (idToken == null) {
        throw FirebaseAuthException(
          code: 'missing-id-token',
          message:
              'Google idToken alınamadı. Android SHA-1/SHA-256 ve iOS URL Types (REVERSED_CLIENT_ID) ayarlarını kontrol et.',
        );
      }

      final credential = GoogleAuthProvider.credential(idToken: idToken);
      return await _firebaseAuth.signInWithCredential(credential);
    } on GoogleSignInException catch (e) {
      throw FirebaseAuthException(
        code: _mapGoogleSignInErrorCode(e.code),
        message: e.description ?? 'Google ile giriş başarısız.',
      );
    } on FirebaseAuthException {
      rethrow;
    } catch (e) {
      throw FirebaseAuthException(code: 'unknown', message: '$e');
    }
  }

  @override
  Future<void> removeAccount() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'no-current-user',
        message: 'Silinecek kullanıcı bulunamadı.',
      );
    }
    await user.delete();
  }

  Future<void> _ensureGoogleInitialized() async {
    if (_initialized) return;
    await _gsi.initialize(clientId: _clientId, serverClientId: _serverClientId);
    _initialized = true;
  }

  String _mapGoogleSignInErrorCode(GoogleSignInExceptionCode code) {
    switch (code) {
      case GoogleSignInExceptionCode.canceled:
        return 'sign-in-cancelled';
      default:
        return 'unknown';
    }
  }
}
