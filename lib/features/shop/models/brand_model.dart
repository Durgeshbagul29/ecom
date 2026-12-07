import 'package:cloud_firestore/cloud_firestore.dart';

class BrandModel {
  String id;
  String name;
  String image;
  bool? isFeatured;
  int? productsCount;

  BrandModel({
    required this.id,
    required this.name,
    required this.image,
    this.isFeatured,
    this.productsCount,
  });

  static BrandModel empty() => BrandModel(id: '', name: '', image: '');

  Map<String, dynamic> toJson() {
    return {
      'Id': id,
      'Name': name,
      'Image': image,
      'IsFeatured': isFeatured ?? false,
      'ProductsCount': productsCount ?? 0,
    };
  }

  factory BrandModel.fromJson(Map<String, dynamic> document) {
    if (document.isEmpty) return BrandModel.empty();
    return BrandModel(
      id: document['Id']?.toString() ?? '',
      name: document['Name']?.toString() ?? '',
      image: document['Image']?.toString() ?? '',
      isFeatured: document['IsFeatured'] is bool
          ? document['IsFeatured'] as bool
          : false,
      productsCount: int.tryParse(document['ProductsCount']?.toString() ?? '0'),
    );
  }

  factory BrandModel.fromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    if (data == null) return BrandModel.empty();
    return BrandModel(
      id: document.id,
      name: data['Name']?.toString() ?? '',
      image: data['Image']?.toString() ?? '',
      isFeatured: data['IsFeatured'] is bool ? data['IsFeatured'] as bool : false,
      productsCount: int.tryParse(data['ProductsCount']?.toString() ?? '0'),
    );
  }
}
