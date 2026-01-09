// To parse this JSON data, do
//
//     final modelProducts = modelProductsFromJson(jsonString);

import 'dart:convert';

ModelProducts modelProductsFromJson(String str) => ModelProducts.fromJson(json.decode(str));

String modelProductsToJson(ModelProducts data) => json.encode(data.toJson());

class ModelProducts {
  bool success;
  String message;
  List<Datum> data;

  ModelProducts({
    required this.success,
    required this.message,
    required this.data,
  });

  factory ModelProducts.fromJson(Map<String, dynamic> json) => ModelProducts(
    success: json["success"],
    message: json["message"],
    data: List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

class Datum {
  int id;
  String name;
  int price;
  String description;
  DateTime createdAt;
  DateTime updatedAt;

  Datum({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
    id: json["id"],
    name: json["name"],
    price: json["price"],
    description: json["description"],
    createdAt: DateTime.parse(json["createdAt"]),
    updatedAt: DateTime.parse(json["updatedAt"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "price": price,
    "description": description,
    "createdAt": createdAt.toIso8601String(),
    "updatedAt": updatedAt.toIso8601String(),
  };
}
