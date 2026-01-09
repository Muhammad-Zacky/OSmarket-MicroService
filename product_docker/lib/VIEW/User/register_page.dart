import 'package:flutter/material.dart';
import 'package:product_docker/API/api_users.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  _RegisterPageState createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  bool _isLoading = false;

  // --- PALET WARNA TECH (Konsisten dengan Login) ---
  final Color bgDark = const Color(0xFF0F172A);      // Slate 900
  final Color cardDark = const Color(0xFF1E293B);    // Slate 800
  final Color neonGreen = const Color(0xFF10B981);   // Emerald 500 (Warna Register/Success)
  final Color neonCyan = const Color(0xFF06B6D4);    // Cyan 500 (Aksen Border)
  final Color systemRed = const Color(0xFFEF4444);   // Error
  final Color textLight = const Color(0xFFF8FAFC);   // Putih Tulang

  void _handleRegister() async {
    if (_nameController.text.isEmpty || _emailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: systemRed,
          content: const Text("SYNTAX ERROR: Fields cannot be empty."),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final success = await ApiUser().registerUser(
          _nameController.text.trim(),
          _emailController.text.trim()
      );

      if (success) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text("USER CREATED: Please login to verify."),
              backgroundColor: neonGreen,
              behavior: SnackBarBehavior.floating,
            ));
        Navigator.pop(context);
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text("WRITE ERROR: Database rejected entry."),
              backgroundColor: systemRed,
              behavior: SnackBarBehavior.floating,
            ));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("NETWORK ERROR: Server unreachable."),
            backgroundColor: systemRed,
            behavior: SnackBarBehavior.floating,
          ));
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgDark,
      appBar: AppBar(
        title: const Text(
            "NEW USER PROTOCOL",
            style: TextStyle(fontFamily: 'Courier', fontSize: 16, fontWeight: FontWeight.bold)
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: neonCyan,
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // --- HEADER ICON ---
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: neonGreen.withOpacity(0.5), width: 2),
                  boxShadow: [
                    BoxShadow(
                        color: neonGreen.withOpacity(0.1),
                        blurRadius: 20,
                        spreadRadius: 5
                    )
                  ],
                ),
                child: Icon(Icons.fingerprint, size: 60, color: neonGreen),
              ),
              const SizedBox(height: 20),

              Text(
                "INITIALIZE ID",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: textLight,
                  letterSpacing: 2,
                  fontFamily: 'Courier',
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Write new user to system registry",
                style: TextStyle(color: Colors.blueGrey, fontSize: 12),
              ),
              const SizedBox(height: 40),

              // --- INPUT NAMA ---
              _buildTechInput(
                controller: _nameController,
                label: "usr/bin/admin_name",
                icon: Icons.badge,
                color: neonCyan,
              ),
              const SizedBox(height: 20),

              // --- INPUT EMAIL ---
              _buildTechInput(
                controller: _emailController,
                label: "usr/bin/contact_mail",
                icon: Icons.alternate_email,
                color: neonCyan,
              ),
              const SizedBox(height: 40),

              // --- TOMBOL DAFTAR ---
              _isLoading
                  ? CircularProgressIndicator(color: neonGreen)
                  : SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _handleRegister,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: neonGreen, // Pakai Hijau Neon untuk Create
                    foregroundColor: bgDark,
                    elevation: 10,
                    shadowColor: neonGreen.withOpacity(0.4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.save_alt, size: 20),
                      SizedBox(width: 10),
                      Text(
                        "EXECUTE_REGISTER();",
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                            fontFamily: 'Courier'
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // --- BACK TO LOGIN ---
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: RichText(
                  text: TextSpan(
                    style: TextStyle(color: Colors.blueGrey, fontSize: 13),
                    children: [
                      const TextSpan(text: "Already exist? "),
                      TextSpan(
                        text: "[ Login System ]",
                        style: TextStyle(
                          color: neonGreen,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Courier',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget Helper biar kodingan rapi
  Widget _buildTechInput({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    return Container(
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
        controller: controller,
        style: TextStyle(color: color, fontFamily: 'Courier'),
        cursorColor: color,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.blueGrey),
          labelText: label,
          labelStyle: TextStyle(color: Colors.blueGrey),
          filled: true,
          fillColor: cardDark,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.blueGrey.withOpacity(0.3)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: color, width: 2),
          ),
        ),
      ),
    );
  }
}
