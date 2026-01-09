import 'package:flutter/material.dart';
import 'package:product_docker/API/api_products.dart';
import 'package:product_docker/API/api_reviews.dart';
import 'package:product_docker/MODEL/ModelProducts.dart';
import 'package:product_docker/VIEW/product_detail_page.dart';
import 'package:product_docker/VIEW/user_list_page.dart';
import 'package:product_docker/VIEW/cart_page.dart';

class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  late Future<List<Datum>> _futureProducts;

  // --- PALET WARNA TECH (OS MARKET) ---
  final Color bgDark = const Color(0xFF0F172A);      // Slate 900
  final Color cardDark = const Color(0xFF1E293B);    // Slate 800
  final Color neonCyan = const Color(0xFF06B6D4);    // Aksen Utama
  final Color neonGreen = const Color(0xFF10B981);   // Harga/Sukses
  final Color systemRed = const Color(0xFFEF4444);   // Delete
  final Color textLight = const Color(0xFFF8FAFC);   // Putih Tulang

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  void _refreshData() {
    setState(() {
      _futureProducts = ApiProduct().getProducts();
    });
  }

  // --- FORM ADD/EDIT (STYLE TERMINAL) ---
  void _showForm(Datum? product) {
    final nameController = TextEditingController(text: product?.name ?? "");
    final priceController = TextEditingController(text: product?.price.toString() ?? "");
    final descController = TextEditingController(text: product?.description ?? "");

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cardDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: neonCyan.withOpacity(0.5)),
        ),
        title: Text(
          product == null ? "INITIALIZE NEW MODULE" : "UPDATE KERNEL",
          style: TextStyle(color: neonCyan, fontFamily: 'Courier', fontWeight: FontWeight.bold)
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTechInput(nameController, "Module Name", Icons.memory),
              const SizedBox(height: 10),
              _buildTechInput(priceController, "License Cost", Icons.attach_money, isNumber: true),
              const SizedBox(height: 10),
              _buildTechInput(descController, "System Description", Icons.description, maxLines: 2),
            ],
          ),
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
              if (nameController.text.isEmpty || priceController.text.isEmpty) return;
              try {
                int price = int.parse(priceController.text);
                bool success = product == null
                    ? await ApiProduct().postProduct(nameController.text, price, descController.text)
                    : await ApiProduct().updateProduct(product.id, nameController.text, price, descController.text);

                if (success && mounted) {
                  Navigator.pop(context);
                  _refreshData();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: const Text("SYSTEM UPDATED SUCCESSFULLY"), backgroundColor: neonGreen)
                  );
                }
              } catch (e) {
                print(e);
              }
            },
            child: const Text("EXECUTE", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildTechInput(TextEditingController controller, String label, IconData icon, {bool isNumber = false, int maxLines = 1}) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      maxLines: maxLines,
      style: TextStyle(color: textLight, fontFamily: 'Courier'),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: neonCyan),
        labelText: label,
        labelStyle: TextStyle(color: Colors.blueGrey),
        filled: true,
        fillColor: bgDark,
        enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.blueGrey.withOpacity(0.3))),
        focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: neonCyan)),
      ),
    );
  }

  void _confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cardDark,
        title: Text("PURGE MODULE?", style: TextStyle(color: systemRed, fontFamily: 'Courier', fontWeight: FontWeight.bold)),
        content: Text("This action will permanently delete the module from the repository.", style: TextStyle(color: textLight)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCEL", style: TextStyle(color: Colors.blueGrey))),
          TextButton(
            onPressed: () async {
              final success = await ApiProduct().deleteProduct(id);
              if (success) {
                await ApiReview().deleteReviewsByProduct(id);
                if (!mounted) return;
                Navigator.pop(context);
                _refreshData();
              }
            },
            child: Text("DELETE", style: TextStyle(color: systemRed, fontWeight: FontWeight.bold)),
          ),
        ],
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
        centerTitle: false,
        title: Text("OS // MARKET",
            style: TextStyle(color: textLight, fontFamily: 'Courier', fontWeight: FontWeight.w900, letterSpacing: 2)),
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const UserListPage())),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: neonCyan),
              ),
              child: Icon(Icons.person, color: neonCyan, size: 20),
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.sd_storage_outlined, color: neonCyan),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CartPage())),
          ),
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: neonCyan),
            onPressed: _refreshData,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: neonCyan.withOpacity(0.3), height: 1.0),
        ),
      ),
      body: FutureBuilder<List<Datum>>(
        future: _futureProducts,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return Center(child: CircularProgressIndicator(color: neonCyan));
          
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.cloud_off, size: 60, color: Colors.blueGrey),
                  const SizedBox(height: 10),
                  Text("REPOSITORY EMPTY", style: TextStyle(color: neonCyan, fontFamily: 'Courier', fontSize: 18)),
                ],
              )
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final p = snapshot.data![index];
              return Container(
                margin: const EdgeInsets.only(bottom: 15),
                decoration: BoxDecoration(
                  color: cardDark,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: neonCyan.withOpacity(0.2)),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))
                  ],
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ProductDetailPage(product: p))),
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: bgDark, borderRadius: BorderRadius.circular(8), border: Border.all(color: neonCyan.withOpacity(0.5))),
                    child: Icon(Icons.developer_board, color: neonCyan),
                  ),
                  title: Text(p.name, style: TextStyle(color: textLight, fontFamily: 'Courier', fontWeight: FontWeight.bold, fontSize: 16)),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Text("Rp ${p.price}", style: TextStyle(color: neonGreen, fontFamily: 'Courier', fontWeight: FontWeight.w600)),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.save_alt_rounded, color: Colors.grey),
                        onPressed: () async {
                          bool success = await ApiProduct().addToCart(p.id, 1);
                          if (success && mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("MODULE [${p.name}] CACHED"),
                                behavior: SnackBarBehavior.floating,
                                backgroundColor: neonGreen,
                              ),
                            );
                          }
                        },
                      ),
                      PopupMenuButton(
                        icon: Icon(Icons.more_vert, color: neonCyan),
                        color: cardDark,
                        itemBuilder: (context) => [
                          PopupMenuItem(child: ListTile(leading: const Icon(Icons.edit, color: Colors.blue), title: Text("MODIFY", style: TextStyle(color: textLight, fontFamily: 'Courier'))), onTap: () => Future.delayed(Duration.zero, () => _showForm(p))),
                          PopupMenuItem(child: ListTile(leading: Icon(Icons.delete, color: systemRed), title: Text("PURGE", style: TextStyle(color: textLight, fontFamily: 'Courier'))), onTap: () => Future.delayed(Duration.zero, () => _confirmDelete(p.id))),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: neonCyan,
        foregroundColor: bgDark,
        onPressed: () => _showForm(null),
        icon: const Icon(Icons.add_to_queue),
        label: const Text("INSTALL MODULE", style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Courier')),
      ),
    );
  }
}
