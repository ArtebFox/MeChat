import 'package:flutter/material.dart';
import 'package:mechat/pages/home_page.dart';
import 'package:mechat/pages/loading_page.dart';
import 'package:mechat/pages/onboarding_page.dart';
import 'package:mechat/pages/signin_page.dart';
import 'package:mechat/services/firebase/auth.dart';

class RedirectionPage extends StatefulWidget {
  const RedirectionPage({super.key});

  @override
  State<RedirectionPage> createState() => RedirectionPageState();
}

class RedirectionPageState extends State<RedirectionPage> {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
        stream: AuthService().authStateChanges,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          } else if (snapshot.hasData) {
            return const LoadingPage();
          } else {
            return const OnboardingPage();
          }
        });
  }
}