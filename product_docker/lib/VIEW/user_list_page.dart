import 'package:flutter/material.dart';
import 'package:product_docker/API/api_users.dart';
import 'package:product_docker/MODEL/ModelUsers.dart';

class UserListPage extends StatefulWidget {
  const UserListPage({super.key});

  @override
  State<UserListPage> createState() => _UserListPageState();
}

class _UserListPageState extends State<UserListPage> {
  // --- PALET WARNA TECH (Konsisten) ---
  final Color bgDark = const Color(0xFF0F172A);      // Slate 900
  final Color cardDark = const Color(0xFF1E293B);    // Slate 800
  final Color neonCyan = const Color(0xFF06B6D4);    // Aksen Utama
  final Color neonGreen = const Color(0xFF10B981);   // Sukses
  final Color systemRed = const Color(0xFFEF4444);   // Delete/Error
  final Color textLight = const Color(0xFFF8FAFC);   // Putih Tulang

  void _refresh() => setState(() {});

  // --- EDIT USER DIALOG (TECH STYLE) ---
  void _showEditUser(ModelUsers user) {
    final nameController = TextEditingController(text: user.name);
    final emailController = TextEditingController(text: user.email);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cardDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: neonCyan.withOpacity(0.5)),
        ),
        title: Text("MODIFY PERMISSIONS",
            style: TextStyle(color: neonCyan, fontWeight: FontWeight.bold, fontFamily: 'Courier')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildTechField(nameController, "usr/id_name", Icons.badge),
            const SizedBox(height: 15),
            _buildTechField(emailController, "usr/contact_mail", Icons.alternate_email),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("ABORT", style: TextStyle(color: Colors.blueGrey))
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: neonCyan,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5))
            ),
            onPressed: () async {
              bool success = await ApiUser().updateUser(user.id, nameController.text, emailController.text);
              if (success && mounted) {
                Navigator.pop(context);
                _refresh();
                ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: const Text("USER REGISTRY UPDATED"), backgroundColor: neonGreen)
                );
              }
            },
            child: const Text("UPDATE", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  Widget _buildTechField(TextEditingController controller, String label, IconData icon) {
    return TextField(
      controller: controller,
      style: TextStyle(color: textLight, fontFamily: 'Courier'),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.blueGrey),
        prefixIcon: Icon(icon, color: neonCyan),
        filled: true,
        fillColor: bgDark,
        enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.blueGrey.withOpacity(0.3))),
        focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: neonCyan)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgDark,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: neonCyan,
        centerTitle: true,
        title: const Text("USER DATABASE",
            style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5, fontFamily: 'Courier')),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: neonCyan.withOpacity(0.3), height: 1.0),
        ),
        actions: [
          IconButton(onPressed: _refresh, icon: const Icon(Icons.sync_rounded)),
        ],
      ),
      body: FutureBuilder<List<ModelUsers>>(
        future: ApiUser().getUsers(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: neonCyan));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.person_off, size: 60, color: Colors.blueGrey),
                  const SizedBox(height: 10),
                  Text("NO USERS FOUND", style: TextStyle(color: neonCyan, fontFamily: 'Courier')),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final user = snapshot.data![index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: cardDark,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.blueGrey.withOpacity(0.2)),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))
                  ],
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  // Icon User Tech
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: bgDark,
                      shape: BoxShape.circle,
                      border: Border.all(color: neonCyan.withOpacity(0.5)),
                    ),
                    child: Icon(Icons.fingerprint, color: neonCyan),
                  ),
                  // Nama & Email
                  title: Text(user.name,
                      style: TextStyle(fontWeight: FontWeight.bold, color: textLight, fontFamily: 'Courier')),
                  subtitle: Text("ID: ${user.email}",
                      style: TextStyle(color: Colors.blueGrey, fontSize: 12)),
                  // Tombol Aksi
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _showEditUser(user)
                      ),
                      IconButton(
                        icon: Icon(Icons.delete_forever, color: systemRed),
                        onPressed: () async {
                          bool confirm = await showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              backgroundColor: cardDark,
                              title: Text("TERMINATE USER?", style: TextStyle(color: systemRed, fontFamily: 'Courier', fontWeight: FontWeight.bold)),
                              content: Text("User access will be revoked permanently.", style: TextStyle(color: textLight)),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("CANCEL", style: TextStyle(color: Colors.blueGrey))),
                                TextButton(
                                    onPressed: () => Navigator.pop(context, true),
                                    child: Text("TERMINATE", style: TextStyle(color: systemRed, fontWeight: FontWeight.bold))
                                ),
                              ],
                            ),
                          ) ?? false;

                          if (confirm) {
                            bool success = await ApiUser().deleteUser(user.id);
                            if (success) {
                              _refresh();
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: const Text("USER REMOVED FROM DATABASE"), backgroundColor: systemRed)
                              );
                            }
                          }
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
