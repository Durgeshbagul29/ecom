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

  factory ProductModel.fromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    if (data == null) return ProductModel.empty();
    return ProductModel(
      id: document.id,
      sku: data['SKU']?.toString(),
      title: data['Title']?.toString() ?? '',
      stock: int.tryParse(data['Stock']?.toString() ?? '0') ?? 0,
      isFeatured: data['IsFeatured'] is bool ? data['IsFeatured'] as bool : false,
      price: double.tryParse(data['Price']?.toString() ?? '0') ?? 0.0,
      salePrice: double.tryParse(data['SalePrice']?.toString() ?? '0') ?? 0.0,
      thumbnail: data['Thumbnail']?.toString() ?? '',
      categoryId: data['CategoryId']?.toString(),
      subCategoryId: data['SubCategoryId']?.toString(),
      description: data['Description']?.toString(),
      productType: data['ProductType']?.toString() ?? '',
      brand: data['Brand'] != null
          ? BrandModel.fromJson(Map<String, dynamic>.from(data['Brand'] as Map))
          : null,
      images: data['Images'] != null
          ? List<String>.from(data['Images'] as List)
          : [],
      productAttributes: data['ProductAttributes'] != null
          ? (data['ProductAttributes'] as List)
              .map(
                (e) => ProductAttributeModel.fromJson(
                  Map<String, dynamic>.from(e as Map),
                ),
              )
              .toList()
          : [],
      productVariations: data['ProductVariations'] != null
          ? (data['ProductVariations'] as List)
              .map(
                (e) => ProductVariationModel.fromJson(
                  Map<String, dynamic>.from(e as Map),
                ),
              )
              .toList()
          : [],
    );
  }
}


/// Map JSON-Oriented document to Model using fromJson() static method

