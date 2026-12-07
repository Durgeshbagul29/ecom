import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecom/data/dummy/dummy_data.dart';
import 'package:ecom/data/repositories/categories/category_repository.dart';
import 'package:ecom/data/services/cloudinary_service.dart';
import 'package:ecom/features/shop/controllers/category_controller.dart';
import 'package:ecom/features/shop/models/banner_model.dart';
import 'package:ecom/features/shop/models/brand_category_model.dart';
import 'package:ecom/features/shop/models/brand_model.dart';
import 'package:ecom/features/shop/models/category_model.dart';
import 'package:ecom/features/shop/models/product_category_model.dart';
import 'package:ecom/features/shop/models/product_model.dart';
import 'package:ecom/features/shop/models/product_variation_model.dart';
import 'package:ecom/utils/exceptions/firebase_exceptions.dart';
import 'package:ecom/utils/exceptions/platform_exceptions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Runnable backend seeder that uploads sample assets to Cloudinary and
/// writes dummy Categories, Sub-Categories, Brands, Banners, Products,
/// BrandCategory, and ProductCategory documents to Cloud Firestore.
class DummyDataSeeder {
  DummyDataSeeder._();

  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Resolves an image path (uploads local asset to Cloudinary once per run).
  static Future<String> _resolveImageUrl(
    String imagePath,
    String folder,
    Map<String, String> cache,
  ) async {
    final trimmed = imagePath.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    if (cache.containsKey(trimmed)) {
      return cache[trimmed]!;
    }
    final url = await CloudinaryService.uploadAssetImage(
      trimmed,
      folder: folder,
    );
    cache[trimmed] = url;
    return url;
  }

  /// Uploads all dummy data (categories, sub-categories, brands, banners,
  /// products, and relational mappings) to Firestore & Cloudinary.
  static Future<void> uploadAllDummyData() async {
    try {
      if (FirebaseAuth.instance.currentUser == null) {
        throw 'Please sign in first before uploading dummy data.';
      }

      final imageCache = <String, String>{};

      if (kDebugMode) {
        debugPrint('[DUMMY SEEDER] Starting backend dummy data upload...');
      }

      await uploadCategories(
        AppDummyData.categories,
        imageCache: imageCache,
      );
      await uploadBrands(
        AppDummyData.brands,
        imageCache: imageCache,
      );
      await uploadBanners(
        AppDummyData.banners,
        imageCache: imageCache,
      );
      await uploadProducts(
        AppDummyData.products,
        imageCache: imageCache,
      );
      await uploadBrandCategories(AppDummyData.brandCategories);
      await uploadProductCategories(AppDummyData.productCategories);

      if (Get.isRegistered<CategoryController>()) {
        await CategoryController.instance.fetchCategories();
      }

      if (kDebugMode) {
        debugPrint('[DUMMY SEEDER] All dummy data uploaded successfully.');
      }
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      if (e is String) rethrow;
      throw 'Failed to upload dummy data: $e';
    }
  }

  /// Uploads categories and sub-categories to the `Categories` collection.
  static Future<void> uploadCategories(
    List<CategoryModel> categories, {
    Map<String, String>? imageCache,
  }) async {
    final cache = imageCache ?? <String, String>{};
    final resolved = <CategoryModel>[];

    for (final category in categories) {
      final imageUrl = await _resolveImageUrl(
        category.image,
        'ecom/categories',
        cache,
      );
      resolved.add(
        CategoryModel(
          id: category.id,
          name: category.name,
          image: imageUrl,
          parentId: category.parentId,
          isFeatured: category.isFeatured,
        ),
      );
    }

    if (Get.isRegistered<CategoryRepository>()) {
      await CategoryRepository.instance.uploadDummyData(resolved);
    } else {
      final batch = _db.batch();
      for (final category in resolved) {
        batch.set(_db.collection('Categories').doc(category.id), category.toJson());
      }
      await batch.commit();
    }
  }

  /// Uploads brands to the `Brands` collection.
  static Future<void> uploadBrands(
    List<BrandModel> brands, {
    Map<String, String>? imageCache,
  }) async {
    final cache = imageCache ?? <String, String>{};
    final batch = _db.batch();

    for (final brand in brands) {
      final imageUrl = await _resolveImageUrl(
        brand.image,
        'ecom/brands',
        cache,
      );
      final updated = BrandModel(
        id: brand.id,
        name: brand.name,
        image: imageUrl,
        isFeatured: brand.isFeatured,
        productsCount: brand.productsCount,
      );
      batch.set(_db.collection('Brands').doc(brand.id), updated.toJson());
    }

    await batch.commit();
  }

  /// Uploads banners to the `Banners` collection.
  static Future<void> uploadBanners(
    List<BannerModel> banners, {
    Map<String, String>? imageCache,
  }) async {
    final cache = imageCache ?? <String, String>{};
    final batch = _db.batch();

    for (final banner in banners) {
      final imageUrl = await _resolveImageUrl(
        banner.imageUrl,
        'ecom/banners',
        cache,
      );
      final updated = BannerModel(
        id: banner.id,
        imageUrl: imageUrl,
        targetScreen: banner.targetScreen,
        active: banner.active,
      );
      final docRef = banner.id.isNotEmpty
          ? _db.collection('Banners').doc(banner.id)
          : _db.collection('Banners').doc();
      batch.set(docRef, updated.toJson());
    }

    await batch.commit();
  }

  /// Uploads products (with thumbnails, gallery images, brand, and variations)
  /// to the `Products` collection.
  static Future<void> uploadProducts(
    List<ProductModel> products, {
    Map<String, String>? imageCache,
  }) async {
    final cache = imageCache ?? <String, String>{};
    final batch = _db.batch();

    for (final product in products) {
      final thumbnailUrl = await _resolveImageUrl(
        product.thumbnail,
        'ecom/products',
        cache,
      );

      final galleryUrls = <String>[];
      if (product.images != null) {
        for (final img in product.images!) {
          galleryUrls.add(await _resolveImageUrl(img, 'ecom/products', cache));
        }
      }

      BrandModel? resolvedBrand;
      if (product.brand != null) {
        final brandImgUrl = await _resolveImageUrl(
          product.brand!.image,
          'ecom/brands',
          cache,
        );
        resolvedBrand = BrandModel(
          id: product.brand!.id,
          name: product.brand!.name,
          image: brandImgUrl,
          isFeatured: product.brand!.isFeatured,
          productsCount: product.brand!.productsCount,
        );
      }

      List<ProductVariationModel>? resolvedVariations;
      if (product.productVariations != null) {
        resolvedVariations = [];
        for (final variation in product.productVariations!) {
          final varImgUrl = await _resolveImageUrl(
            variation.image,
            'ecom/products',
            cache,
          );
          resolvedVariations.add(
            ProductVariationModel(
              id: variation.id,
              sku: variation.sku,
              image: varImgUrl,
              description: variation.description,
              price: variation.price,
              salePrice: variation.salePrice,
              stock: variation.stock,
              attributeValues: variation.attributeValues,
            ),
          );
        }
      }

      final updated = ProductModel(
        id: product.id,
        title: product.title,
        stock: product.stock,
        price: product.price,
        salePrice: product.salePrice,
        isFeatured: product.isFeatured,
        thumbnail: thumbnailUrl,
        description: product.description,
        brand: resolvedBrand,
        images: galleryUrls,
        sku: product.sku,
        categoryId: product.categoryId,
        subCategoryId: product.subCategoryId,
        productType: product.productType,
        productAttributes: product.productAttributes,
        productVariations: resolvedVariations,
        date: product.date,
      );

      batch.set(_db.collection('Products').doc(product.id), updated.toJson());
    }

    await batch.commit();
  }

  /// Uploads brand-to-category links to the `BrandCategory` collection.
  static Future<void> uploadBrandCategories(
    List<BrandCategoryModel> brandCategories,
  ) async {
    final batch = _db.batch();
    for (final item in brandCategories) {
      final docId = '${item.brandId}_${item.categoryId}';
      batch.set(_db.collection('BrandCategory').doc(docId), item.toJson());
    }
    await batch.commit();
  }

  /// Uploads product-to-category links to the `ProductCategory` collection.
  static Future<void> uploadProductCategories(
    List<ProductCategoryModel> productCategories,
  ) async {
    final batch = _db.batch();
    for (final item in productCategories) {
      final docId = '${item.productId}_${item.categoryId}';
      batch.set(_db.collection('ProductCategory').doc(docId), item.toJson());
    }
    await batch.commit();
  }
}
