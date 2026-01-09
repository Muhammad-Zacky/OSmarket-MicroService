import 'package:flutter/material.dart';
import 'package:product_docker/API/api_products.dart';
import 'package:product_docker/MODEL/ModelCart.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  // --- PALET WARNA TECH (Konsisten dengan Login/Register) ---
  final Color bgDark = const Color(0xFF0F172A);      // Slate 900
  final Color cardDark = const Color(0xFF1E293B);    // Slate 800
  final Color neonCyan = const Color(0xFF06B6D4);    // Cyan 500 (Aksen Utama)
  final Color neonGreen = const Color(0xFF10B981);   // Emerald 500 (Uang/Total)
  final Color systemRed = const Color(0xFFEF4444);   // Delete
  final Color textLight = const Color(0xFFF8FAFC);   // Putih Tulang

  void _refresh() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgDark,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: neonCyan,
        title: const Text(
            "SYSTEM STORAGE", 
            style: TextStyle(fontFamily: 'Courier', fontWeight: FontWeight.bold, letterSpacing: 1.5)
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: neonCyan.withOpacity(0.3), height: 1.0),
        ),
      ),
      body: FutureBuilder<List<ModelCart>>(
        future: ApiProduct().getCartItems(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: neonCyan));
          }

          // --- EMPTY STATE ---
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.sd_storage_outlined, size: 80, color: Colors.blueGrey.withOpacity(0.5)),
                  const SizedBox(height: 20),
                  Text(
                      "MEMORY_EMPTY", 
                      style: TextStyle(color: neonCyan, fontSize: 18, fontFamily: 'Courier', fontWeight: FontWeight.bold)
                  ),
                  const SizedBox(height: 5),
                  Text("No modules installed in cache.", style: TextStyle(color: Colors.blueGrey)),
                ],
              ),
            );
          }

          final cartItems = snapshot.data!;
          int totalHarga = cartItems.fold(0, (sum, item) => sum + (item.price * item.quantity));

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(15),
                  itemCount: cartItems.length,
                  itemBuilder: (context, index) {
                    final item = cartItems[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: cardDark,
                        borderRadius: BorderRadius.circular(10), // Sudut lebih tajam ala tech
                        border: Border.all(color: Colors.blueGrey.withOpacity(0.2)),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))
                        ],
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: bgDark,
                            border: Border.all(color: neonCyan.withOpacity(0.5)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(Icons.memory, color: neonCyan),
                        ),
                        // Nama Produk
                        title: Text(
                            item.productName,
                            style: TextStyle(fontWeight: FontWeight.bold, color: textLight, fontFamily: 'Courier')
                        ),
                        // Detail Qty
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: neonCyan.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text("QTY: ${item.quantity}", style: TextStyle(color: neonCyan, fontSize: 10, fontWeight: FontWeight.bold)),
                              ),
                              const SizedBox(width: 10),
                              Text("@ Rp ${item.price}", style: TextStyle(color: Colors.blueGrey, fontSize: 12)),
                            ],
                          ),
                        ),
                        // Harga Total per Item & Delete
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                                "Rp ${item.price * item.quantity}",
                                style: TextStyle(color: neonGreen, fontWeight: FontWeight.bold, fontSize: 14, fontFamily: 'Courier')
                            ),
                            const SizedBox(height: 5),
                            GestureDetector(
                              onTap: () async {
                                bool success = await ApiProduct().deleteCartItem(item.productId);
                                if (success) {
                                  _refresh();
                                  if (!mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: const Text("MODULE UNINSTALLED"),
                                        backgroundColor: systemRed,
                                        behavior: SnackBarBehavior.floating,
                                      )
                                  );
                                }
                              },
                              child: Icon(Icons.delete_forever, color: systemRed.withOpacity(0.8), size: 20),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // --- TOTAL SUMMARY SECTION (TERMINAL FOOTER) ---
              Container(
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: cardDark,
                  border: Border(top: BorderSide(color: neonGreen.withOpacity(0.3), width: 1)),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 20, spreadRadius: 1)],
                ),
                child: SafeArea(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("TOTAL_BUFFER_COST:", style: TextStyle(fontSize: 10, color: Colors.blueGrey, fontFamily: 'Courier')),
                          const SizedBox(height: 5),
                          Text("Rp $totalHarga",
                              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: neonGreen, fontFamily: 'Courier')),
                        ],
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: neonGreen,
                          foregroundColor: bgDark, // Teks gelap di atas hijau
                          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          elevation: 5,
                          shadowColor: neonGreen.withOpacity(0.4),
                        ),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("COMPILING ORDER..."),
                              backgroundColor: Colors.black,
                            ),
                          );
                        },
                        child: Row(
                          children: const [
                            Icon(Icons.code, size: 18),
                            SizedBox(width: 8),
                            Text("COMPILE_ORDER();",
                                style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Courier')),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
