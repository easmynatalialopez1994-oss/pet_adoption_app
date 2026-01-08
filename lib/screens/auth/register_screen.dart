import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool isLoading = false;

  // 🔐 REGISTER USER
  Future<void> registerUser() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      // 1️⃣ Create user in FirebaseAuth
      UserCredential userCredential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      // 2️⃣ Save user details in Firestore
      await FirebaseFirestore.instance
          .collection("users")
          .doc(userCredential.user!.uid)
          .set({
        "fullName": _nameController.text.trim(),
        "email": _emailController.text.trim(),
        "phone": _phoneController.text.trim(),
        "createdAt": Timestamp.now(),
      });

      if (!mounted) return;

      // 3️⃣ Success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("🎉 Registration Successful! Please login."),
          backgroundColor: Colors.green,
        ),
      );

      // 4️⃣ Navigate to Login screen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message ?? "Registration failed"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  // 🎨 Input Decoration
  InputDecoration inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.brown),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.brown, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF1E6),

      appBar: AppBar(
        backgroundColor: Colors.brown,
        title: const Text("Pet Owner Registration 🐾"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const LoginScreen()),
            );
          },
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Card(
          elevation: 6,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  // 👤 Full Name
                  TextFormField(
                    controller: _nameController,
                    decoration:
                        inputDecoration("Full Name", Icons.person),
                    validator: (v) =>
                        v!.isEmpty ? "Enter full name" : null,
                  ),

                  const SizedBox(height: 15),

                  // 📧 Email
                  TextFormField(
                    controller: _emailController,
                    decoration: inputDecoration("Email", Icons.email),
                    validator: (v) =>
                        !v!.contains("@") ? "Enter valid email" : null,
                  ),

                  const SizedBox(height: 15),

                  // 📞 Phone Number
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration:
                        inputDecoration("Phone Number", Icons.phone),
                    validator: (v) {
                      if (v!.isEmpty) return "Enter phone number";
                      if (!RegExp(r'^[6-9]\d{9}$').hasMatch(v)) {
                        return "Enter valid 10-digit Indian number";
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 15),

                  // 🔑 Password
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration:
                        inputDecoration("Password", Icons.lock),
                    validator: (v) =>
                        v!.length < 6 ? "Minimum 6 characters" : null,
                  ),

                  const SizedBox(height: 15),

                  // 🔐 Confirm Password
                  TextFormField(
                    controller: _confirmPasswordController,
                    obscureText: true,
                    decoration: inputDecoration(
                        "Confirm Password", Icons.lock_outline),
                    validator: (v) =>
                        v != _passwordController.text
                            ? "Passwords do not match"
                            : null,
                  ),

                  const SizedBox(height: 25),

                  // 🟤 Register Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : registerUser,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.brown,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: isLoading
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                          : const Text(
                              "Register",
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // 💬 Description
                  const Text(
                    "🐶 Join our pet-loving community and find your perfect companion today!",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.brown,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
