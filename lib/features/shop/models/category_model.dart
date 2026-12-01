import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class CategoryModel {
  String id;
  String name;
  String image;
  String parentId;
  bool isFeatured;

  CategoryModel({
    required this.id,
    required this.name,
    required this.image,
    this.parentId = '',
    required this.isFeatured,
  });

  /// Empty Helper Function
  static CategoryModel empty() =>
      CategoryModel(id: '', name: '', image: '', isFeatured: false);

  /// Convert model to Json structure so that we can store data in Firebase
  Map<String, dynamic> toJson() {
    return {
      'Name': name,
      'Image': image,
      'ParentId': parentId,
      'IsFeatured': isFeatured,
    };
  }

  /// Map Json oriented document snapshot from Firebase to UserModel
  factory CategoryModel.fromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    if (document.data() != null) {
      final data = document.data()!;
      // Trim field keys in case Firestore keys contain accidental trailing spaces
      final normalizedData = data.map(
        (key, value) => MapEntry(key.trim(), value),
      );
      final rawIsFeatured = normalizedData['IsFeatured'];

      // Map Json Record to Model
      final category = CategoryModel(
        id: document.id,
        name: normalizedData['Name']?.toString().trim() ?? '',
        image: normalizedData['Image']?.toString().trim() ?? '',
        parentId: normalizedData['ParentId']?.toString().trim() ?? '',
        isFeatured: rawIsFeatured is bool
            ? rawIsFeatured
            : rawIsFeatured?.toString().trim().toLowerCase() == 'true',
      );

      if (kDebugMode) {
        debugPrint(
          '[CATEGORY MODEL] Mapped ID: ${category.id} | Name: "${category.name}" | '
          'Image: "${category.image}" | ParentId: "${category.parentId}" | '
          'IsFeatured: ${category.isFeatured}',
        );
      }

      return category;
    } else {
      if (kDebugMode) {
        debugPrint('[CATEGORY MODEL] Document ${document.id} has null data, returning empty.');
      }
      return CategoryModel.empty();
    }
  }
}
