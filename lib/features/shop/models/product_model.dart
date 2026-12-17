import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecom/features/shop/models/brand_model.dart';
import 'package:ecom/features/shop/models/product_attribute_model.dart';
import 'package:ecom/features/shop/models/product_variation_model.dart';

class ProductModel {
  String id;
  int stock;
  String? sku;
  double price;
  String title;
  DateTime? date;
  double salePrice;
  String thumbnail;
  bool? isFeatured;
  BrandModel? brand;
  String? description;
  String? categoryId;
  String? subCategoryId;
  List<String>? images;
  String productType;
  List<ProductAttributeModel>? productAttributes;
  List<ProductVariationModel>? productVariations;

  ProductModel({
    required this.id,
    required this.title,
    required this.stock,
    required this.price,
    required this.thumbnail,
    required this.productType,
    this.sku,
    this.brand,
    this.date,
    this.images,
    this.salePrice = 0.0,
    this.isFeatured,
    this.categoryId,
    this.subCategoryId,
    this.description,
    this.productAttributes,
    this.productVariations,
  });

  static ProductModel empty() => ProductModel(
        id: '',
        title: '',
        stock: 0,
        price: 0,
        thumbnail: '',
        productType: '',
      );

  Map<String, dynamic> toJson() {
    return {
      'SKU': sku,
      'Title': title,
      'Stock': stock,
      'Price': price,
      'Images': images ?? [],
      'Thumbnail': thumbnail,
      'SalePrice': salePrice,
      'IsFeatured': isFeatured ?? false,
      'CategoryId': categoryId ?? '',
      'SubCategoryId': subCategoryId ?? '',
      'Brand': brand?.toJson(),
      'Description': description ?? '',
      'ProductType': productType,
      'ProductAttributes':
          productAttributes?.map((e) => e.toJson()).toList() ?? [],
      'ProductVariations':
          productVariations?.map((e) => e.toJson()).toList() ?? [],
      'Date': date != null ? Timestamp.fromDate(date!) : FieldValue.serverTimestamp(),
    };
  }


  /// Map JSON-Oriented document Snapshot from Firestore to Model
  factory ProductModel.fromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    if (data == null) return ProductModel.empty();
    return ProductModel._fromMap(document.id, data);
  }

  /// Map JSON-Oriented query document Snapshot from Firestore to Model
  factory ProductModel.fromQuerySnapshot(
    QueryDocumentSnapshot<Object?> document,
  ) {
    final raw = document.data();
    if (raw is! Map) return ProductModel.empty();
    return ProductModel._fromMap(document.id, Map<String, dynamic>.from(raw));
  }

  factory ProductModel._fromMap(String id, Map<String, dynamic> data) {
    return ProductModel(
      id: id,
      sku: data['SKU']?.toString(),
      title: data['Title']?.toString() ?? '',
      stock: data['Stock'] is num
          ? (data['Stock'] as num).toInt()
          : int.tryParse(data['Stock']?.toString() ?? '') ?? 0,
      isFeatured: data['IsFeatured'] is bool ? data['IsFeatured'] as bool : false,
      price: double.tryParse(data['Price']?.toString() ?? '') ?? 0.0,
      salePrice: double.tryParse(data['SalePrice']?.toString() ?? '') ?? 0.0,
      thumbnail: data['Thumbnail']?.toString() ?? '',
      date: data['Date'] is Timestamp
          ? (data['Date'] as Timestamp).toDate()
          : (data['Date'] is DateTime ? data['Date'] as DateTime : null),
      categoryId: data['CategoryId']?.toString(),
      subCategoryId: data['SubCategoryId']?.toString(),
      description: data['Description']?.toString(),
      productType: data['ProductType']?.toString() ?? '',
      brand: data['Brand'] is Map
          ? BrandModel.fromJson(Map<String, dynamic>.from(data['Brand'] as Map))
          : null,
      images: data['Images'] is List
          ? (data['Images'] as List).map((e) => e.toString()).toList()
          : [],
      productAttributes: data['ProductAttributes'] is List
          ? (data['ProductAttributes'] as List)
              .whereType<Map>()
              .map(
                (e) => ProductAttributeModel.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              )
              .toList()
          : [],
      productVariations: data['ProductVariations'] is List
          ? (data['ProductVariations'] as List)
              .whereType<Map>()
              .map(
                (e) => ProductVariationModel.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              )
              .toList()
          : [],
    );
  }
}

