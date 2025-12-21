import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// USE THIS EXACT IMPORT LINE:
import 'package:int_project/providers/auth_provider.dart'; 
import '../../widgets/custom_textfield.dart'; // Adjust if needed, or use package:int_project/...
import 'signup_screen.dart';


class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.temple_hindu, size: 80, color: Colors.deepOrange),
            const SizedBox(height: 20),
            const Text(
              "Welcome Back",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),
            CustomTextField(
                hint: "Email ID",
                icon: Icons.email,
                controller: _emailController),
            CustomTextField(
                hint: "Password",
                icon: Icons.lock,
                isPassword: true,
                controller: _passController),
            const SizedBox(height: 20),
            
            ElevatedButton(
              onPressed: authProvider.isLoading
                  ? null
                  : () {
                      // Call the provider. Navigation happens automatically on success.
                      authProvider.login(
                        _emailController.text.trim(),
                        _passController.text.trim(),
                        context,
                      );
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrange,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: authProvider.isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("LOGIN", style: TextStyle(color: Colors.white)),
            ),
            
            const SizedBox(height: 20),
            TextButton(
              onPressed: () {
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const SignupScreen()));
              },
              child: const Text("New Devotee? Register Here"),
            )
          ],
        ),
      ),
    );
  }
}