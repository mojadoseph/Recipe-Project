import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'main_dashboard.dart'; 

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _userController = TextEditingController();
  final _passController = TextEditingController();
  bool _isLoading = false;

  Future<void> _tryLogin() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    
    try {
      final query = await FirebaseFirestore.instance
          .collection('admins')
          .where('username', isEqualTo: _userController.text.trim())
          .where('password', isEqualTo: _passController.text.trim())
          .get();

      if (query.docs.isNotEmpty) {
        if (!mounted) return;
        Navigator.pushReplacement(
          context, 
          MaterialPageRoute(builder: (_) => const MainDashboard())
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invalid Credentials'), backgroundColor: Colors.redAccent)
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red)
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF2E9),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Threshold for Desktop/Tablet view
              bool isWide = constraints.maxWidth > 850;

              return AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                width: isWide ? 1000 : 400,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1), 
                      blurRadius: 40, 
                      offset: const Offset(0, 10)
                    )
                  ],
                ),
                child: IntrinsicHeight(
                  child: isWide 
                    ? Row(children: [
                        Expanded(child: _buildBranding(true)), 
                        Expanded(child: _buildLoginForm())
                      ])
                    : Column(children: [
                        _buildBranding(false), 
                        _buildLoginForm()
                      ]),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBranding(bool isWide) {
    return Container(
      // Margin logic for mobile to match your image
      margin: isWide ? EdgeInsets.zero : const EdgeInsets.all(20),
      padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 40),
      decoration: BoxDecoration(
        color: const Color(0xFFD35400),
        borderRadius: isWide 
          ? const BorderRadius.only(topLeft: Radius.circular(30), bottomLeft: Radius.circular(30))
          : BorderRadius.circular(25), 
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.restaurant_menu, color: Colors.white, size: 80),
          const SizedBox(height: 15),
          Text('Welcome to', style: GoogleFonts.poppins(color: Colors.white, fontSize: 20)),
          Text('ChefAdmin', style: GoogleFonts.lobster(color: Colors.white, fontSize: 48)),
        ],
      ),
    );
  }

  Widget _buildLoginForm() {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('ADMIN ACCESS', 
              style: TextStyle(color: Color(0xFFD35400), fontWeight: FontWeight.bold, letterSpacing: 1.5)
            ),
            const SizedBox(height: 30),
            _input(_userController, Icons.person_outline, 'Username'),
            const SizedBox(height: 15),
            _input(_passController, Icons.lock_outline, 'Password', isPass: true),
            const SizedBox(height: 30),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD35400),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 60),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                elevation: 4,
              ),
              onPressed: _isLoading ? null : _tryLogin,
              child: _isLoading 
                ? const SizedBox(width: 25, height: 25, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
                : const Text('LOGIN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _input(TextEditingController c, IconData i, String l, {bool isPass = false}) {
    return TextFormField(
      controller: c,
      obscureText: isPass,
      validator: (v) => v!.isEmpty ? 'Required' : null,
      decoration: InputDecoration(
        prefixIcon: Icon(i, color: const Color(0xFFD35400)),
        hintText: l,
        filled: true,
        fillColor: const Color(0xFFFFF3E0),
        // FIXED BORDER SYNTAX
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15), 
          borderSide: BorderSide.none
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15), 
          borderSide: BorderSide.none
        ),
      ),
    );
  }
}