import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'screens/login_screen.dart'; // Imports your login screen

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyCi3329yEdnOgu6_emtXyAJhdFrtggbqto",
      appId: "1:349689748804:web:5699322f5f4ecb3bc3cb11",
      messagingSenderId: "349689748804",
      projectId: "recipeadmin-714ca",
      authDomain: "recipeadmin-714ca.firebaseapp.com",
      storageBucket: "recipeadmin-714ca.firebasestorage.app",
    ),
  );
  runApp(const RecipeAdminApp());
}

class RecipeAdminApp extends StatelessWidget {
  const RecipeAdminApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        primaryColor: const Color(0xFFD35400),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFD35400)),
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      home: const LoginScreen(),
    );
  }
}