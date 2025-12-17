import 'package:flutter/material.dart';

class AuthProvider with ChangeNotifier {
  bool _isAuthenticated = false;
  bool _isLoading = false;

  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;

  // Simulate a Login process
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners(); // Tells UI to show a loading spinner

    // SIMULATING NETWORK DELAY (Remove this when adding Firebase)
    await Future.delayed(const Duration(seconds: 2));

    // Simple validation logic (Replace with Firebase later)
    if (email.isNotEmpty && password.length >= 6) {
      _isAuthenticated = true;
      _isLoading = false;
      notifyListeners();
      return true; // Success
    } else {
      _isLoading = false;
      notifyListeners();
      return false; // Failed
    }
  }

  // Simulate a Signup process
  Future<bool> signup(String name, String email, String password) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 2));

    if (email.isNotEmpty && password.length >= 6 && name.isNotEmpty) {
      _isAuthenticated = true;
      _isLoading = false;
      notifyListeners();
      return true;
    } else {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void logout() {
    _isAuthenticated = false;
    notifyListeners();
  }
}