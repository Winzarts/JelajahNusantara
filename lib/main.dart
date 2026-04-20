import 'package:flutter/material.dart';
import '../screens/splash/splash_screen.dart';

void main() {
  runApp(const Myapp());
}

class Myapp extends StatelessWidget {
  const Myapp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Jelajah Nusantara',
      home: SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}