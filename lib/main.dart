import 'package:flutter/material.dart';

import 'views/splash_screen.dart';

class TermGuessrApp extends StatelessWidget {
  const TermGuessrApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TermGuessr',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
        fontFamily: 'Inter', // remove if wala ka pang Inter
      ),
      home: const SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

void main() {
  runApp(const TermGuessrApp());
}
