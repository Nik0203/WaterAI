import 'dart:async';
import 'package:flutter/material.dart';
import 'app_login_page.dart';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Timer(Duration(seconds: 5), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => LoginPage()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea(
        child: Stack(
          children: [
            /// CENTER CONTENT (Icon + App Name)
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/icon/watter.jpg',
                    width: 140,
                    height: 140,
                  ),
                  SizedBox(height: 10),

                  Text(
                    "AI Powered Irrigation\nManagement System",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.teal.shade700,
                    ),
                  ),
                ],
              ),
            ),

            /// BOTTOM COPYRIGHT
            Positioned(
              bottom: 100,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  "© 2025 MOHOD INNOVATIONS PRIVATE LIMITED.\nAll Rights Reserved.",
                  textAlign: TextAlign.center,   // ⬅️ THIS FIXES THE ALIGNMENT
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ),
            ),

          ],
        ),
      ),
    );
  }
}
