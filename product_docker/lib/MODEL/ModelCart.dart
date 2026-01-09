import 'dart:convert';

// Fungsi untuk parsing list dari JSON string
List<ModelCart> modelCartFromJson(String str) =>
    List<ModelCart>.from(json.decode(str).map((x) => ModelCart.fromJson(x)));

class ModelCart {
  int productId;
  String productName;
  int price;
  int quantity;
  List<ModelCartReview>? reviews;

  ModelCart({
    required this.productId,
    required this.productName,
    required this.price,
    this.quantity = 1,
    this.reviews,
  });

  factory ModelCart.fromJson(Map<String, dynamic> json) => ModelCart(
    // Trik aman: toString() lalu parse ke int untuk menghindari error type mismatch
    productId: int.parse(json["product_id"].toString()),
    productName: json["product_name"] ?? "Produk",
    price: int.parse(json["price"].toString()),
    quantity: int.parse(json["quantity"].toString()),
    reviews: json["reviews"] == null
        ? []
        : List<ModelCartReview>.from(
        json["reviews"].map((x) => ModelCartReview.fromJson(x))),
  );
}

class ModelCartReview {
  String reviewText;
  int rating;

  ModelCartReview({required this.reviewText, required this.rating});

  factory ModelCartReview.fromJson(Map<String, dynamic> json) => ModelCartReview(
    reviewText: json["review"] ?? "",
    rating: int.parse(json["rating"].toString()),
  );
}