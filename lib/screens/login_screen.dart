import 'package:flutter/material.dart';

import 'exam_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final usernameController = TextEditingController();

  final passwordController = TextEditingController();

  final FocusNode passwordFocus = FocusNode();

  String? error;

  bool obscurePassword = true;

  bool isLoading = false;

  // LOCAL USERS
  final Map<String, String> users = {
    "admin": "1234",
    "Chaitanya": "1999",
    "Ajinkya": "2001",
    "teacher": "9999",
  };

  Future<void> login() async {
    setState(() {
      error = null;
      isLoading = true;
    });

    await Future.delayed(const Duration(milliseconds: 500));

    final username = usernameController.text.trim();

    final password = passwordController.text.trim();

    if (users.containsKey(username) && users[username] == password) {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ExamScreen()),
      );
    } else {
      setState(() {
        error = "Invalid username or password";
      });
    }

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A1023),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),

            child: Container(
              constraints: const BoxConstraints(maxWidth: 420),

              padding: const EdgeInsets.all(32),

              decoration: BoxDecoration(
                color: Colors.white,

                borderRadius: BorderRadius.circular(24),

                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.12),

                    blurRadius: 30,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),

              child: Column(
                mainAxisSize: MainAxisSize.min,

                children: [
                  // LOGO
                  Container(
                    width: 90,
                    height: 90,

                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A),

                      borderRadius: BorderRadius.circular(22),
                    ),

                    child: const Icon(
                      Icons.keyboard_alt_rounded,
                      color: Colors.white,
                      size: 46,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // TITLE
                  const Text(
                    "LexiType Pro",

                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,

                      color: Color(0xFF0F172A),
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    "Professional Typing Examination Platform",

                    textAlign: TextAlign.center,

                    style: TextStyle(
                      fontSize: 15,
                      color: Color(0xFF64748B),
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 40),

                  // USERNAME
                  TextField(
                    controller: usernameController,

                    textInputAction: TextInputAction.next,

                    onSubmitted: (_) {
                      FocusScope.of(context).requestFocus(passwordFocus);
                    },

                    decoration: InputDecoration(
                      labelText: "Username",

                      hintText: "Enter username",

                      prefixIcon: const Icon(Icons.person_outline),

                      filled: true,

                      fillColor: const Color(0xFFF8FAFC),

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),

                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // PASSWORD
                  TextField(
                    controller: passwordController,

                    focusNode: passwordFocus,

                    obscureText: obscurePassword,

                    onSubmitted: (_) {
                      login();
                    },

                    decoration: InputDecoration(
                      labelText: "Password",

                      hintText: "Enter password",

                      prefixIcon: const Icon(Icons.lock_outline),

                      suffixIcon: IconButton(
                        icon: Icon(
                          obscurePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),

                        onPressed: () {
                          setState(() {
                            obscurePassword = !obscurePassword;
                          });
                        },
                      ),

                      filled: true,

                      fillColor: const Color(0xFFF8FAFC),

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),

                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ERROR
                  if (error != null)
                    Container(
                      width: double.infinity,

                      padding: const EdgeInsets.all(14),

                      decoration: BoxDecoration(
                        color: Colors.red[50],

                        borderRadius: BorderRadius.circular(14),

                        border: Border.all(color: Colors.red.shade200),
                      ),

                      child: Text(
                        error!,

                        style: TextStyle(
                          color: Colors.red[800],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                  if (error != null) const SizedBox(height: 18),

                  // LOGIN BUTTON
                  SizedBox(
                    width: double.infinity,
                    height: 56,

                    child: ElevatedButton(
                      onPressed: isLoading ? null : login,

                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F172A),

                        foregroundColor: Colors.white,

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),

                      child: isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,

                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,

                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              "LOGIN",

                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,

                                letterSpacing: 1,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // FOOTER
                  const Text(
                    "Court Grade Typing Examination Software",

                    textAlign: TextAlign.center,

                    style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
