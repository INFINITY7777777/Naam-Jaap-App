import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// Ensure this path is correct for your project structure
import '../../providers/auth_provider.dart'; 
import '../../widgets/custom_textfield.dart';
import '../home_screen.dart';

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
                  : () async {
                      // 1. Validate inputs first
                      if (_nameController.text.isEmpty || 
                          _emailController.text.isEmpty || 
                          _passController.text.isEmpty) {
                         ScaffoldMessenger.of(context).showSnackBar(
                           const SnackBar(content: Text("Please fill in all fields")),
                         );
                         return;
                      }

                      // 2. Call Signup and CAPTURE the result (true/false)
                      bool isSuccess = await authProvider.signup(
                        _nameController.text.trim(),
                        _emailController.text.trim(),
                        _passController.text.trim(),
                        context,
                      );

                      // 3. ONLY redirect if signup was successful
                      if (isSuccess) {
                        if (!context.mounted) return;
                        
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (context) => const HomeScreen()),
                        );
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrange,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: authProvider.isLoading
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text("REGISTER", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}