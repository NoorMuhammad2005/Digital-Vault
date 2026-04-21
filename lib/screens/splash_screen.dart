import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/chat_app_state.dart';
import 'home_shell.dart';
import 'login_screen.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(milliseconds: 1800), _next);
  }

  void _next() {
    if (!mounted) {
      return;
    }
    final state = context.read<ChatAppState>();
    final Widget screen;
    if (!state.onboardingComplete) {
      screen = const OnboardingScreen();
    } else if (!state.isLoggedIn) {
      screen = const LoginScreen();
    } else {
      screen = const HomeShell();
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0B7165), Color(0xFF10B7A2), Color(0xFF65D5C6)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 48,
                backgroundColor: Colors.white24,
                child: Icon(
                  Icons.chat_bubble_rounded,
                  size: 44,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 20),
              Text(
                'ChatApp',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 10),
              Text(
                'Connect instantly from anywhere.',
                style: TextStyle(color: Colors.white70, fontSize: 15),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
