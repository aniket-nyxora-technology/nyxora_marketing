import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../login_page/login_page.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginPage()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Pick your solid background color here
    const backgroundColor = Colors.white; // Royal Blue (or Color(0xFF0F172A), Colors.white, etc.)

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            const SizedBox(height: 130),

            // --- Company Logo ---
            Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipOval(
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Image.asset(
                    'assets/images/name_logo.png',
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),

            // --- Company Name ---
            Text(
              'Nyxora Technology',
              style: GoogleFonts.dancingScript(
                fontSize: 55,
                fontWeight: FontWeight.bold,
                color: Colors.black, // Changed to white for dark backgrounds
              ),
            ),
            const SizedBox(height: 8),

            // --- Tagline ---
            Text(
              'Secure access to your dashboard.',
              style: GoogleFonts.montserrat(
                fontSize: 19,
                color: Colors.black45, // Light slate text
                letterSpacing: 0.2,
              ),
            ),

            const Spacer(),
          ],
        ),
      ),
    );
  }
}