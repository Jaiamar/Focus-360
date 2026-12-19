import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';

class GoogleAccountService extends ChangeNotifier {
  bool available = false;
  User? user;
  GoogleSignInAccount? _account;
  Future<void>? _googleReady;

  Future<void> initialize() async {
    await Firebase.initializeApp();
    available = true;
    user = FirebaseAuth.instance.currentUser;
    await (_googleReady ??= GoogleSignIn.instance.initialize());
    _account = await GoogleSignIn.instance.attemptLightweightAuthentication();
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
    _account = account;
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
    _account = null;
    notifyListeners();
  }

  Future<String> driveAccessToken() async {
    if (user == null) throw StateError('Sign in with Google first.');
    await (_googleReady ??= GoogleSignIn.instance.initialize());
    _account ??= await GoogleSignIn.instance.attemptLightweightAuthentication();
    final account = _account;
    if (account == null) throw StateError('Please sign in with Google again.');
    final googleIds = user!.providerData
        .where((provider) => provider.providerId == 'google.com')
        .map((provider) => provider.uid);
    if (!googleIds.contains(account.id)) {
      throw StateError(
        'The Google account changed. Sign out and sign in again.',
      );
    }
    const scopes = ['https://www.googleapis.com/auth/drive.appdata'];
    final authorization =
        await account.authorizationClient.authorizationForScopes(scopes) ??
        await account.authorizationClient.authorizeScopes(scopes);
    return authorization.accessToken;
  }
}

final googleAccount = GoogleAccountService();
