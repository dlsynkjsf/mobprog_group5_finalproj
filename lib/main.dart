import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'views/auth_gate.dart';

class TermGuessrApp extends StatelessWidget {
  const TermGuessrApp({super.key});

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
      home: AuthGate(),
      debugShowCheckedModeBanner: false,
    );
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
    debugPrint("✅ Firebase initialized successfully");
  } catch (e) {
    debugPrint("❌ Firebase initialization failed: $e");
  }
  runApp(const TermGuessrApp());
}
