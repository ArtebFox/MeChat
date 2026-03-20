import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:mechat/colors/colors.dart';
import 'package:mechat/pages/quiz_page.dart';
import 'package:mechat/services/firebase/auth.dart';
import 'package:mechat/pages/help_page.dart';

class SigninPage extends StatefulWidget {
  const SigninPage({Key? key}) : super(key: key);

  @override
  State<SigninPage> createState() => _SigninPageState();
}

class _SigninPageState extends State<SigninPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _passwordConfirmController =
  TextEditingController();

  bool _isObscure = true;
  bool _isLoading = false;
  bool _forLogin = true;

  void _handleAuth(Function authAction) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await authAction();

      // Naviguer vers le quiz seulement si la connexion est réussie
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const QuizPage()),
      );
    } on FirebaseException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          showCloseIcon: true,
          content: Text(e.message ?? "Une erreur est survenue"),
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.PrimApp,
      appBar: AppBar(
        foregroundColor: AppColors.thirdApp,
        centerTitle: true,
        backgroundColor: AppColors.PrimApp,
        title: const Image(
          width: 260,
          height: 100,
          image: AssetImage("assets/images/logo_mechat_drc.png"),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const HelpPage()),
              );
            },
            child: Text(
              "Help",
              style: TextStyle(color: AppColors.thirdApp, fontSize: 18),
            ),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 60),
              // Email
              TextFormField(
                validator: (value) {
                  if (value!.isEmpty) return "Please enter your email";
                  if (!value.contains("@") || !value.contains("."))
                    return "Please enter a valid email";
                  return null;
                },
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: "Email",
                  prefixIcon: const Icon(Icons.email),
                  filled: true,
                  fillColor: AppColors.thirdApp,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5.0),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // Password
              TextFormField(
                validator: (value) {
                  if (value!.isEmpty) return "Please enter your password";
                  if (value.length < 6)
                    return "Password must be at least 6 characters";
                  return null;
                },
                obscureText: _isObscure,
                controller: _passwordController,
                decoration: InputDecoration(
                  labelText: "Password",
                  prefixIcon: const Icon(Icons.lock),
                  filled: true,
                  fillColor: AppColors.thirdApp,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5.0),
                    borderSide: BorderSide.none,
                  ),
                  suffixIcon: IconButton(
                    onPressed: () =>
                        setState(() => _isObscure = !_isObscure),
                    icon: Icon(
                      _isObscure ? Icons.visibility : Icons.visibility_off,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // Confirm password (only sign-up)
              if (!_forLogin)
                TextFormField(
                  validator: (value) {
                    if (value!.isEmpty) return "Please confirm your password";
                    if (value != _passwordController.text)
                      return "The passwords do not match";
                    return null;
                  },
                  obscureText: _isObscure,
                  controller: _passwordConfirmController,
                  decoration: InputDecoration(
                    labelText: "Confirm password",
                    prefixIcon: const Icon(Icons.lock),
                    filled: true,
                    fillColor: AppColors.thirdApp,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                      borderSide: BorderSide.none,
                    ),
                    suffixIcon: IconButton(
                      onPressed: () =>
                          setState(() => _isObscure = !_isObscure),
                      icon: Icon(
                        _isObscure ? Icons.visibility : Icons.visibility_off,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 20),
              // Login / Sign-up button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.SecApp,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5)),
                  ),
                  onPressed: _isLoading
                      ? null
                      : () {
                    _handleAuth(() async {
                      if (_forLogin) {
                        await AuthService().loginWithEmailAndPassword(
                            _emailController.text,
                            _passwordController.text);
                      } else {
                        await AuthService()
                            .createUserWithEmailAndPassword(
                            _emailController.text,
                            _passwordController.text);
                      }
                    });
                  },
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : Text(
                    _forLogin ? "Log in" : "Sign Up",
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "OR",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, color: Colors.white),
              ),
              const SizedBox(height: 20),
              // Toggle Login / Sign-up
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5)),
                  ),
                  onPressed: () {
                    _formKey.currentState!.reset();
                    setState(() => _forLogin = !_forLogin);
                  },
                  child: Text(
                    _forLogin
                        ? "Don't have an account?"
                        : "Already have an account?",
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Divider(),
              // Google Sign-In
              ElevatedButton.icon(
                icon: Image.asset(
                  "assets/images/google_logo.png",
                  width: 30,
                  height: 30,
                ),
                onPressed: _isLoading
                    ? null
                    : () async {
                  setState(() => _isLoading = true);
                  try {
                    await AuthService().signInWithGoogle();
                    if (!mounted) return;
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const QuizPage()),
                    );
                  } on FirebaseException catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        behavior: SnackBarBehavior.floating,
                        showCloseIcon: true,
                        content: Text(e.message ?? "Erreur Google Sign-In"),
                      ),
                    );
                  } finally {
                    if (mounted) setState(() => _isLoading = false);
                  }
                },
                label: const Text(
                  "Sign in with Google",
                  style: TextStyle(color: Colors.black, fontSize: 18),
                ),
              ),

              const SizedBox(height: 20),
              const Text(
                "Sign in is protected by Google reCAPTCHA to ensure you're not a bot. Learn more.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 14),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
