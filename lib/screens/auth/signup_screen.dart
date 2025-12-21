import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// USE THIS EXACT IMPORT LINE:
import 'package:int_project/providers/auth_provider.dart';
import '../../widgets/custom_textfield.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, foregroundColor: Colors.black),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Create Account",
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),
             CustomTextField(
                hint: "Full Name",
                icon: Icons.person,
                controller: _nameController),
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
                      authProvider.signup(
                        _nameController.text.trim(),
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
                  : const Text("REGISTER", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}