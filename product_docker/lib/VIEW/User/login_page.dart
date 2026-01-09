import 'package:flutter/material.dart';
import 'package:product_docker/API/api_users.dart'; // Pastikan path ini benar
import 'package:product_docker/VIEW/product_list_page.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // Tambahkan Controller baru untuk Nama (Hanya untuk tampilan)
  final TextEditingController _nameController = TextEditingController(); 
  final TextEditingController _emailController = TextEditingController();
  bool _isLoading = false;

  // --- PALET WARNA TECH / OS MARKET ---
  final Color bgDark = const Color(0xFF0F172A);      // Slate 900 (Background Utama)
  final Color cardDark = const Color(0xFF1E293B);    // Slate 800 (Card/Input)
  final Color neonCyan = const Color(0xFF06B6D4);    // Cyan 500 (Aksen Utama)
  final Color systemRed = const Color(0xFFEF4444);   // Merah (Error)
  final Color textLight = const Color(0xFFF8FAFC);   // Putih Tulang

  void _handleLogin() async {
    setState(() => _isLoading = true);
    try {
      // Logika login tetap hanya mengecek EMAIL saja
      final users = await ApiUser().getUsers();
      final userExists = users.any((u) => u.email == _emailController.text.trim());

      if (userExists) {
        if (!mounted) return;
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (context) => const ProductListPage()));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: systemRed,
            content: const Text("ACCESS DENIED: Email not found in database."),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: systemRed,
          content: const Text("SERVER ERROR: Connection timeout."),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgDark, // Background Gelap
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // --- TECH LOGO ---
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: cardDark,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: neonCyan.withOpacity(0.3), width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: neonCyan.withOpacity(0.2),
                      blurRadius: 30,
                      spreadRadius: 5,
                    )
                  ],
                ),
                child: Icon(
                  Icons.memory_rounded, // Icon Chip/Processor
                  size: 50,
                  color: neonCyan,
                ),
              ),
              const SizedBox(height: 30),

              // --- TITLE ---
              Text(
                "OS // MARKET",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: textLight,
                  letterSpacing: 2,
                  fontFamily: 'Courier', 
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Upgrade Your System Kernel",
                style: TextStyle(
                  color: Colors.blueGrey,
                  fontSize: 14,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 50),

              // ===============================================
              // 1. INPUT USERNAME (HANYA DESIGN)
              // ===============================================
              Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _nameController,
                  style: TextStyle(color: neonCyan, fontFamily: 'Courier'),
                  cursorColor: neonCyan,
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.badge, color: Colors.blueGrey), // Icon Badge/ID
                    labelText: "usr/bin/username", 
                    hintText: "zacky", // CONTOH ZACKY DI SINI
                    hintStyle: TextStyle(color: Colors.white12),
                    labelStyle: TextStyle(color: Colors.blueGrey),
                    filled: true,
                    fillColor: cardDark,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.blueGrey.withOpacity(0.3)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: neonCyan, width: 2),
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 20), // Jarak antar input

              // ===============================================
              // 2. INPUT EMAIL (LOGIKA LOGIN)
              // ===============================================
              Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _emailController,
                  style: TextStyle(color: neonCyan, fontFamily: 'Courier'),
                  cursorColor: neonCyan,
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.terminal, color: Colors.blueGrey),
                    labelText: "usr/bin/email",
                    labelStyle: TextStyle(color: Colors.blueGrey),
                    filled: true,
                    fillColor: cardDark,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.blueGrey.withOpacity(0.3)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: neonCyan, width: 2),
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 30),

              // --- TOMBOL LOGIN ---
              _isLoading
                  ? CircularProgressIndicator(color: neonCyan)
                  : SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _handleLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: neonCyan,
                    foregroundColor: bgDark,
                    elevation: 10,
                    shadowColor: neonCyan.withOpacity(0.4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.power_settings_new, size: 20),
                      SizedBox(width: 10),
                      Text(
                        "BOOT SYSTEM",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // --- REGISTER LINK ---
              TextButton(
                onPressed: () => Navigator.push(
                    context, MaterialPageRoute(builder: (context) => RegisterPage())),
                child: RichText(
                  text: TextSpan(
                    style: TextStyle(color: Colors.blueGrey, fontSize: 13),
                    children: [
                      const TextSpan(text: "No Root Access? "),
                      TextSpan(
                        text: "[ Create ID ]",
                        style: TextStyle(
                          color: neonCyan,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Courier',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 20),
              Text(
                "v.2.0.4 stable build",
                style: TextStyle(color: Colors.white10, fontSize: 10),
              )
            ],
          ),
        ),
      ),
    );
  }
}
