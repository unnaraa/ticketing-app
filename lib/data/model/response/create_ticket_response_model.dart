import 'dart:convert';

import 'package:ticketingapp/data/model/response/product_response_model.dart';

class CreateTicketResponseModel {
    final String status;
    final Product data;

    CreateTicketResponseModel({
        required this.status,
        required this.data,
    });

    factory CreateTicketResponseModel.fromJson(String str) => CreateTicketResponseModel.fromMap(json.decode(str));

    String toJson() => json.encode(toMap());

    factory CreateTicketResponseModel.fromMap(Map<String, dynamic> json) => CreateTicketResponseModel(
        status: json["status"],
        data: Product.fromMap(json["data"]),
    );

    Map<String, dynamic> toMap() => {
        "status": status,
        "data": data.toMap(),
    };
}

class Data {
    final int id;
    final String name;
    final String description;
    final int price;
    final int stock;
    final int categoryId;
    final dynamic image;
    final String status;
    final String criteria;
    final int favorite;
    final dynamic deletedAt;
    final DateTime createdAt;
    final DateTime updatedAt;
    final Kategori kategori;

    Data({
        required this.id,
        required this.name,
        required this.description,
        required this.price,
        required this.stock,
        required this.categoryId,
        required this.image,
        required this.status,
        required this.criteria,
        required this.favorite,
        required this.deletedAt,
        required this.createdAt,
        required this.updatedAt,
        required this.kategori,
    });

    factory Data.fromJson(String str) => Data.fromMap(json.decode(str));

    String toJson() => json.encode(toMap());

    factory Data.fromMap(Map<String, dynamic> json) => Data(
        id: json["id"],
        name: json["name"],
        description: json["description"],
        price: json["price"],
        stock: json["stock"],
        categoryId: json["category_id"],
        image: json["image"],
        status: json["status"],
        criteria: json["criteria"],
        favorite: json["favorite"],
        deletedAt: json["deleted_at"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        kategori: Kategori.fromMap(json["kategori"]),
    );

    Map<String, dynamic> toMap() => {
        "id": id,
        "name": name,
        "description": description,
        "price": price,
        "stock": stock,
        "category_id": categoryId,
        "image": image,
        "status": status,
        "criteria": criteria,
        "favorite": favorite,
        "deleted_at": deletedAt,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
        "kategori": kategori.toMap(),
    };
}

class Kategori {
    final int id;
    final String name;
    final String description;
    final dynamic createdAt;
    final dynamic updatedAt;

    Kategori({
        required this.id,
        required this.name,
        required this.description,
        required this.createdAt,
        required this.updatedAt,
    });

    factory Kategori.fromJson(String str) => Kategori.fromMap(json.decode(str));

    String toJson() => json.encode(toMap());

    factory Kategori.fromMap(Map<String, dynamic> json) => Kategori(
        id: json["id"],
        name: json["name"],
        description: json["description"],
        createdAt: json["created_at"],
        updatedAt: json["updated_at"],
    );

    Map<String, dynamic> toMap() => {
        "id": id,
        "name": name,
        "description": description,
        "created_at": createdAt,
        "updated_at": updatedAt,
    };
}