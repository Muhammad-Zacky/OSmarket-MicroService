import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:product_docker/MODEL/ModelCart.dart';     
import 'package:product_docker/MODEL/ModelProducts.dart'; 

class ApiProduct {
  // =======================================================================
  // KONFIGURASI IP (SOLUSI CHROME & LINUX)
  // =======================================================================
  // Kita ganti ke localhost biar konsisten dengan User Service
  static const String baseUrl = "http://localhost:3000"; // MySQL Service
  static const String cartUrl = "http://localhost:8080"; // Cart Service (PHP)
  // =======================================================================

  // --- 1. GET PRODUCTS (MySQL) ---
  Future<List<Datum>> getProducts() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/products"));
      
      if (response.statusCode == 200) {
        // Parse JSON
        ModelProducts result = modelProductsFromJson(response.body);
        return result.data; 
      } else {
        throw Exception("Gagal load produk");
      }
    } catch (e) {
      print("Error Get Products: $e");
      return []; 
    }
  }

  // --- 2. ADD PRODUCT (MySQL) ---
  Future<bool> postProduct(String name, int price, String desc) async {
    try {
      print("Mengirim data ke: $baseUrl/products"); // Debugging
      final response = await http.post(
        Uri.parse("$baseUrl/products"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"name": name, "price": price, "description": desc}),
      );
      print("Status Add Product: ${response.statusCode}"); // Debugging
      
      // Mengizinkan 200 (OK) atau 201 (Created)
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("Error Add Product: $e");
      return false;
    }
  }

  // --- 3. UPDATE PRODUCT (MySQL) ---
  Future<bool> updateProduct(int id, String name, int price, String desc) async {
    try {
      final response = await http.put(
        Uri.parse("$baseUrl/products/$id"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"name": name, "price": price, "description": desc}),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // --- 4. DELETE PRODUCT (MySQL) ---
  Future<bool> deleteProduct(int id) async {
    try {
      final response = await http.delete(Uri.parse("$baseUrl/products/$id"));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // ==========================================
  // CART SERVICES (PHP)
  // ==========================================

  // --- 5. GET CART ---
  Future<List<ModelCart>> getCartItems() async {
    try {
      final response = await http.get(Uri.parse("$cartUrl/index.php?action=view_cart"));
      if (response.statusCode == 200) {
        return modelCartFromJson(response.body);
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // --- 6. ADD TO CART ---
  Future<bool> addToCart(int productId, int qty) async {
    try {
      final response = await http.get(
        Uri.parse("$cartUrl/index.php?action=add_to_cart&product_id=$productId&quantity=$qty"),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // --- 7. DELETE CART ITEM ---
  Future<bool> deleteCartItem(int productId) async {
    try {
      final response = await http.get(
        Uri.parse("$cartUrl/index.php?action=delete_from_cart&product_id=$productId"),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
