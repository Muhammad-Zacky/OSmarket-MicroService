import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:product_docker/MODEL/ModelUsers.dart'; // Pastikan path model ini benar

class ApiUser {
  // =======================================================================
  // KONFIGURASI IP (User Service - PostgreSQL)
  // =======================================================================
  // KITA UBAH KE LOCALHOST (Solusi untuk Chrome & Linux Desktop)
  // Port 4000 adalah port User Service di Docker Compose kamu.
  static const String baseUrl = "http://localhost:4000"; 
  // =======================================================================

  // 1. GET ALL USERS
  Future<List<ModelUsers>> getUsers() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/users"));
      
      // Jika server response OK (200)
      if (response.statusCode == 200) {
        return modelUsersFromJson(response.body);
      }
      return [];
    } catch (e) {
      print("Error Get Users: $e");
      return [];
    }
  }

  // 2. REGISTER / CREATE USER
  Future<bool> registerUser(String name, String email) async {
    try {
      print("Mencoba register ke: $baseUrl/users"); // Debugging
      final response = await http.post(
        Uri.parse("$baseUrl/users"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"name": name, "email": email}),
      );
      
      print("Status Code Register: ${response.statusCode}"); // Debugging
      
      // PostgreSQL service biasanya return 201 (Created) atau 200
      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      print("Error Register: $e");
      return false;
    }
  }

  // 3. UPDATE USER
  Future<bool> updateUser(int id, String name, String email) async {
    try {
      final response = await http.put(
        Uri.parse("$baseUrl/users/$id"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"name": name, "email": email}),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Error Update: $e");
      return false;
    }
  }

  // 4. DELETE USER
  Future<bool> deleteUser(int id) async {
    try {
      final response = await http.delete(Uri.parse("$baseUrl/users/$id"));
      // Kadang server mengembalikan 200 atau 204 (No Content)
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      print("Error Delete: $e");
      return false;
    }
  }
}
