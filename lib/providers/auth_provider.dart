import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  // Login (Keep as is, or update to return bool if you want consistent logic later)
 // Updated Login: Returns TRUE if successful, FALSE if failed
  Future<bool> login(String email, String password, BuildContext context) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      _isLoading = false;
      notifyListeners();
      return true; // <--- SUCCESS!
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      notifyListeners();
      if (!context.mounted) return false;
      
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message ?? "Login Failed"),
          backgroundColor: Colors.red,
        ),
      );
      return false; // <--- FAILED
    }
  }

  // --- UPDATED SIGNUP FUNCTION ---
  // Returns true if successful, false if failed
  Future<bool> signup(String name, String email, String password, BuildContext context) async {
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
        // 3. FORCE REFRESH
        await cred.user!.reload(); 
      }

      _isLoading = false;
      notifyListeners();
      return true; // <--- SUCCESS! Return true

    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      notifyListeners();
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message ?? "Signup Failed"),
            backgroundColor: Colors.red,
          ),
        );
      }
      return false; // <--- FAILED! Return false
    }
  }

  // Logout
  Future<void> logout() async {
    await _auth.signOut();
    notifyListeners();
  }
}