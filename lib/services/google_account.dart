import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';

class GoogleAccountService extends ChangeNotifier {
  bool available = false;
  User? user;
  Future<void>? _googleReady;

  Future<void> initialize() async {
    await Firebase.initializeApp();
    available = true;
    user = FirebaseAuth.instance.currentUser;
    FirebaseAuth.instance.authStateChanges().listen((next) {
      user = next;
      notifyListeners();
    });
    notifyListeners();
  }

  Future<User> signIn() async {
    if (!available) throw StateError('Google sign-in is not configured yet.');
    await (_googleReady ??= GoogleSignIn.instance.initialize());
    final account = await GoogleSignIn.instance.authenticate();
    final idToken = account.authentication.idToken;
    if (idToken == null) {
      throw StateError('Google did not return a sign-in token.');
    }
    final credential = GoogleAuthProvider.credential(idToken: idToken);
    final signedIn = await FirebaseAuth.instance.signInWithCredential(
      credential,
    );
    user = signedIn.user;
    notifyListeners();
    return signedIn.user!;
  }

  Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();
    if (_googleReady != null) await GoogleSignIn.instance.signOut();
    user = null;
    notifyListeners();
  }
}

final googleAccount = GoogleAccountService();
