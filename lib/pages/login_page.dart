import 'package:flutter/material.dart';
import '../components/my_text_field.dart';
import '../components/my_button.dart';
import '../services/auth/auth_service.dart';

class LoginPage extends StatefulWidget {
  final void Function()? onTap;
  const LoginPage({super.key, required this.onTap});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _auth = AuthService();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  void login() async {
    try {
      await _auth.loginWithEmailPassword(emailController.text, passwordController.text);
    } catch (e) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(title: Text(e.toString())),
        );
      }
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
                Text("Welcome back, you've been missed!", style: TextStyle(color: Theme.of(context).colorScheme.primary)),
                const SizedBox(height: 25),
                MyTextField(controller: emailController, hintText: "Email", obscureText: false),
                const SizedBox(height: 10),
                MyTextField(controller: passwordController, hintText: "Password", obscureText: true),
                const SizedBox(height: 25),
                MyButton(text: "Login", onTap: login),
                const SizedBox(height: 25),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Not a member? ", style: TextStyle(color: Theme.of(context).colorScheme.primary)),
                    GestureDetector(
                      onTap: widget.onTap,
                      child: const Text("Register now", style: TextStyle(fontWeight: FontWeight.bold)),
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