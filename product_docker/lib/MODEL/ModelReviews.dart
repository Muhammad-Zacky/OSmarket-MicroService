import 'dart:convert';

// Fungsi untuk mengubah string JSON menjadi List of ModelReviews
List<ModelReviews> modelReviewsFromJson(String str) =>
    List<ModelReviews>.from(json.decode(str).map((x) => ModelReviews.fromJson(x)));

// Fungsi untuk mengubah List of ModelReviews kembali menjadi string JSON
String modelReviewsToJson(List<ModelReviews> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class ModelReviews {
  int productId;
  int rating;
  String review;

  ModelReviews({
    required this.productId,
    required this.rating,
    required this.review,
  });

  factory ModelReviews.fromJson(Map<String, dynamic> json) => ModelReviews(
    // Menggunakan key yang sesuai dengan JSON MongoDB anda
    productId: json["product_id"],
    rating: json["rating"],
    review: json["review"],
  );

  Map<String, dynamic> toJson() => {
    "product_id": productId,
    "rating": rating,
    "review": review,
  };
}