import 'package:flutter/material.dart';
import 'package:flutter_sample_project/services/auth/database/database_service.dart';
import '../components/my_text_field.dart';
import '../components/my_button.dart';
import '../services/auth/auth_service.dart';

class RegisterPage extends StatefulWidget {
  final void Function()? onTap;
  const RegisterPage({super.key, required this.onTap});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _auth = AuthService();
  final _db = DatabaseService();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  void register() async {
    if (passwordController.text == confirmPasswordController.text) {
      try {
        await _auth.registerWithEmailPassword(emailController.text, passwordController.text);
        await _db.saveUserInfoInFirebase(name: nameController.text, email: emailController.text);
      } catch (e) {
        if (mounted) {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(title: Text(e.toString())),
          );
        }
      }
    } else {
      showDialog(
        context: context,
        builder: (context) => const AlertDialog(title: Text("Passwords don't match!")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.lock_open, size: 72, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 25),
                Text("Create an account for you", style: TextStyle(color: Theme.of(context).colorScheme.primary)),
                const SizedBox(height: 25),
                MyTextField(controller: nameController, hintText: "Name", obscureText: false),
                const SizedBox(height: 10),
                MyTextField(controller: emailController, hintText: "Email", obscureText: false),
                const SizedBox(height: 10),
                MyTextField(controller: passwordController, hintText: "Password", obscureText: true),
                const SizedBox(height: 10),
                MyTextField(controller: confirmPasswordController, hintText: "Confirm Password", obscureText: true),
                const SizedBox(height: 25),
                MyButton(text: "Register", onTap: register),
                const SizedBox(height: 25),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Already a member? ", style: TextStyle(color: Theme.of(context).colorScheme.primary)),
                    GestureDetector(
                      onTap: widget.onTap,
                      child: const Text("Login now", style: TextStyle(fontWeight: FontWeight.bold)),
                    )
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}