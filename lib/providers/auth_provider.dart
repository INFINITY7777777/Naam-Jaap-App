import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  // Real Firebase Login
  Future<void> login(String email, String password, BuildContext context) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      // We do NOT navigate here manually anymore. 
      // main.dart listening to the stream will handle it automatically.
      _isLoading = false;
      notifyListeners();
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      notifyListeners();
      if (!context.mounted) return;
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? "Login Failed")),
      );
    }
  }

  // Real Firebase Signup
 Future<void> signup(String name, String email, String password, BuildContext context) async {
  _isLoading = true;
  notifyListeners();

  try {
    // 1. Create User
    UserCredential cred = await _auth.createUserWithEmailAndPassword(
      email: email, 
      password: password
    );

    // 2. Set Name
    if (cred.user != null) {
      await cred.user!.updateDisplayName(name);
      
      // 3. FORCE REFRESH (Crucial Step)
      // This makes sure Firebase knows the name before we move to the next screen
      await cred.user!.reload(); 
    }

    _isLoading = false;
    notifyListeners();
  } on FirebaseAuthException catch (e) {
    _isLoading = false;
    notifyListeners();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(e.message ?? "Signup Failed")),
    );
  }
}

  // Logout
  Future<void> logout() async {
    await _auth.signOut();
    notifyListeners();
  }
}