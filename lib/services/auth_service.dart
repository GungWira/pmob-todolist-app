import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const _webClientId =
    '464607355136-o0keh05clls0c4k62vd0h5lai8h9270l.apps.googleusercontent.com';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static bool _googleReady = false;

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<void> _ensureGoogleReady() async {
    if (_googleReady) return;
    await _googleSignIn.initialize(serverClientId: _webClientId);
    _googleReady = true;
  }

  Future<UserCredential> signInWithEmail(String email, String password) {
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<UserCredential> registerWithEmail(
    String email,
    String password,
    String displayName,
  ) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await credential.user!.updateDisplayName(displayName);
    await _createUserDoc(credential.user!, displayName)
        .timeout(const Duration(seconds: 15));
    return credential;
  }

  Future<UserCredential> signInWithGoogle() async {
    if (!_googleSignIn.supportsAuthenticate()) {
      throw UnsupportedError(
        'Login Google hanya jalan di Android/iOS, bukan di web atau desktop.',
      );
    }
    await _ensureGoogleReady();
    final googleUser = await _googleSignIn.authenticate();
    final credential = GoogleAuthProvider.credential(
      idToken: googleUser.authentication.idToken,
    );
    final userCredential = await _auth.signInWithCredential(credential);
    final user = userCredential.user!;
    final doc = await _firestore.collection('users').doc(user.uid).get();
    if (!doc.exists) {
      await _createUserDoc(user, user.displayName ?? '');
    }
    return userCredential;
  }

  Future<void> _createUserDoc(User user, String displayName) {
    return _firestore.collection('users').doc(user.uid).set({
      'displayName': displayName,
      'email': user.email ?? '',
      'darkMode': false,
      'defaultReminderMinutes': null,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> resetPassword(String email) {
    return _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> signOut() async {
    if (_googleReady) await _googleSignIn.signOut();
    await _auth.signOut();
  }
}
