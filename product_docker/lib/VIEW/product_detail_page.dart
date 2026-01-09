import 'package:flutter/material.dart';
import 'package:product_docker/API/api_products.dart'; // Import untuk fungsi Add to Cart
import 'package:product_docker/API/api_reviews.dart';
import 'package:product_docker/MODEL/ModelProducts.dart';
import 'package:product_docker/MODEL/ModelReviews.dart';

class ProductDetailPage extends StatefulWidget {
  final Datum product;
  const ProductDetailPage({super.key, required this.product});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  late Future<List<ModelReviews>> _futureReviews;

  // --- PALET WARNA TECH (Konsisten dengan halaman lain) ---
  final Color bgDark = const Color(0xFF0F172A);      // Slate 900
  final Color cardDark = const Color(0xFF1E293B);    // Slate 800
  final Color neonCyan = const Color(0xFF06B6D4);    // Aksen Utama
  final Color neonGreen = const Color(0xFF10B981);   // Harga/Sukses
  final Color textLight = const Color(0xFFF8FAFC);   // Putih Tulang

  @override
  void initState() {
    super.initState();
    _refreshReviews();
  }

  void _refreshReviews() {
    setState(() {
      _futureReviews = ApiReview().getReviews(widget.product.id);
    });
  }

  void _showAddReviewDialog() {
    final reviewController = TextEditingController();
    int selectedRating = 5;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: cardDark,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          title: Text("RATE KERNEL PERFORMANCE", style: TextStyle(color: neonCyan, fontFamily: 'Courier', fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("How stable is this OS build?", style: TextStyle(color: textLight)),
              const SizedBox(height: 15),
              DropdownButtonFormField<int>(
                value: selectedRating,
                dropdownColor: bgDark,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: bgDark,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: neonCyan)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.blueGrey)),
                ),
                items: [5, 4, 3, 2, 1].map((int value) {
                  return DropdownMenuItem<int>(
                    value: value,
                    child: Text("$value Cores ⭐", style: TextStyle(color: textLight, fontWeight: FontWeight.bold)),
                  );
                }).toList(),
                onChanged: (val) => setDialogState(() => selectedRating = val!),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: reviewController,
                maxLines: 3,
                style: TextStyle(color: textLight),
                decoration: InputDecoration(
                  hintText: "Write benchmark logs...",
                  hintStyle: TextStyle(color: Colors.blueGrey),
                  filled: true,
                  fillColor: bgDark,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.blueGrey)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: neonCyan)),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCEL", style: TextStyle(color: Colors.blueGrey))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: neonCyan, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
              onPressed: () async {
                if (reviewController.text.isEmpty) return;
                final success = await ApiReview().postReview(widget.product.id, reviewController.text, selectedRating);
                if (success && mounted) {
                  Navigator.pop(context);
                  _refreshReviews();
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("LOGS SUBMITTED TO SERVER")));
                }
              },
              child: const Text("UPLOAD LOGS", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: neonCyan,
        title: const Text("MODULE SPECIFICATION", style: TextStyle(fontFamily: 'Courier', fontWeight: FontWeight.bold)),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: neonCyan.withOpacity(0.3), height: 1.0),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- HEADER VISUAL (TECH CHIP) ---
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                color: bgDark,
                image: DecorationImage(
                  // Ganti dengan asset gambar sirkuit/cyberpunk kalau ada
                  image: const NetworkImage("https://img.freepik.com/free-vector/circuit-board-pattern_23-2147739543.jpg?w=1380&t=st=1705601234~exp=1705601834~hmac=..."), // Contoh URL (Opsional)
                  fit: BoxFit.cover,
                  opacity: 0.1,
                  colorFilter: ColorFilter.mode(neonCyan, BlendMode.srcATop),
                ),
              ),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: neonCyan, width: 2),
                    boxShadow: [BoxShadow(color: neonCyan.withOpacity(0.4), blurRadius: 30, spreadRadius: 5)],
                  ),
                  child: Icon(Icons.memory_rounded, size: 80, color: neonCyan),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // NAMA & HARGA
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(widget.product.name,
                                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: textLight, fontFamily: 'Courier')),
                            const SizedBox(height: 5),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(color: neonCyan.withOpacity(0.2), borderRadius: BorderRadius.circular(4)),
                              child: Text("STABLE BUILD", style: TextStyle(color: neonCyan, fontSize: 10, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      ),
                      Text("Rp ${widget.product.price}",
                          style: TextStyle(fontSize: 22, color: neonGreen, fontWeight: FontWeight.bold, fontFamily: 'Courier')),
                    ],
                  ),
                  const SizedBox(height: 30),
                  
                  // DESKRIPSI
                  Text("// SYSTEM_DESCRIPTION:", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blueGrey, fontFamily: 'Courier')),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: cardDark,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.blueGrey.withOpacity(0.2)),
                    ),
                    child: Text(widget.product.description,
                        style: TextStyle(fontSize: 14, color: textLight, height: 1.5, fontFamily: 'Courier')),
                  ),

                  const SizedBox(height: 40),

                  // HEADER ULASAN
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("USER BENCHMARKS", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textLight, fontFamily: 'Courier')),
                      TextButton.icon(
                        onPressed: _showAddReviewDialog,
                        icon: const Icon(Icons.rate_review_outlined),
                        label: const Text("UPLOAD LOG"),
                        style: TextButton.styleFrom(foregroundColor: neonCyan),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),

                  FutureBuilder<List<ModelReviews>>(
                    future: _futureReviews,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) return Center(child: CircularProgressIndicator(color: neonCyan));
                      if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(30),
                          decoration: BoxDecoration(color: cardDark, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.blueGrey.withOpacity(0.2))),
                          child: Center(child: Text("No benchmarks yet. Be the first tester!", style: TextStyle(color: Colors.blueGrey, fontFamily: 'Courier'))),
                        );
                      }

                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: snapshot.data!.length,
                        itemBuilder: (context, index) {
                          final rev = snapshot.data![index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: cardDark,
                              border: Border.all(color: neonCyan.withOpacity(0.3)),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(color: bgDark, borderRadius: BorderRadius.circular(8)),
                                  child: Text("${rev.rating}", style: TextStyle(color: neonCyan, fontWeight: FontWeight.bold, fontFamily: 'Courier')),
                                ),
                                const SizedBox(width: 15),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: List.generate(5, (i) => Icon(
                                          Icons.star, size: 14,
                                          color: i < rev.rating ? neonCyan : Colors.blueGrey,
                                        )),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(rev.review, style: TextStyle(color: textLight, fontSize: 14, fontFamily: 'Courier')),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 100), 
                ],
              ),
            ),
          ],
        ),
      ),
      // --- TOMBOL BELI (COMPILE MODULE) ---
      bottomSheet: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: cardDark,
          border: Border(top: BorderSide(color: neonCyan.withOpacity(0.5))),
        ),
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: neonCyan,
            foregroundColor: bgDark,
            minimumSize: const Size(double.infinity, 55),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            elevation: 10,
            shadowColor: neonCyan.withOpacity(0.5),
          ),
          onPressed: () async {
            bool success = await ApiProduct().addToCart(widget.product.id, 1);
            if (success && mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("MODULE [${widget.product.name}] COMPILED TO CACHE"),
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: neonGreen,
                ),
              );
            }
          },
          icon: const Icon(Icons.save_alt_rounded),
          label: const Text("COMPILE TO STORAGE", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'Courier')),
        ),
      ),
    );
  }
}
