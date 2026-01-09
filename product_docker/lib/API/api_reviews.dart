import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:product_docker/MODEL/ModelReviews.dart'; // Pastikan path model ini benar

class ApiReview {
  // =======================================================================
  // KONFIGURASI IP (Review Service - MongoDB)
  // =======================================================================
  // Ganti ke localhost agar konsisten dengan service lain (Chrome friendly)
  // Port 5002 adalah port Python Flask kamu
  static const String baseUrl = "http://localhost:5002"; 
  // =======================================================================

  // 1. AMBIL REVIEW BERDASARKAN PRODUCT ID
  Future<List<ModelReviews>> getReviews(int productId) async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/reviews/product/$productId"));
      
      // Cek status 200 OK
      if (response.statusCode == 200) {
        return modelReviewsFromJson(response.body);
      } else {
        return [];
      }
    } catch (e) {
      print("Error Fetching Reviews: $e");
      return [];
    }
  }

  // 2. KIRIM REVIEW BARU
  Future<bool> postReview(int productId, String review, int rating) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/reviews"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "product_id": productId, 
          "review": review,
          "rating": rating,
        }),
      );
      // Python Flask biasanya return 201 kalau create sukses
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("Error Posting Review: $e");
      return false;
    }
  }

  // 3. HAPUS REVIEW (Opsional)
  Future<bool> deleteReviewsByProduct(int productId) async {
    try {
      final response = await http.delete(
          Uri.parse("$baseUrl/reviews/product/$productId")
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
