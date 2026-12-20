import 'dart:convert';

import 'package:ecom/data/repositories/product/product_repository.dart';
import 'package:ecom/features/shop/models/product_model.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/local_storage/storage_utility.dart';
import 'package:ecom/utils/popups/loaders.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class FavouritesController extends GetxController {
  static FavouritesController get instance =>
      Get.isRegistered<FavouritesController>()
          ? Get.find<FavouritesController>()
          : Get.put<FavouritesController>(FavouritesController());

  static const String _storageKeyPrefix = 'favourites';

  /// Reactive map of favourited product IDs.
  final RxMap<String, bool> favourites = <String, bool>{}.obs;

  /// Reactive list of favourited product models shown on the Wishlist screen.
  final RxList<ProductModel> favouriteProducts = <ProductModel>[].obs;

  /// Loading and error state for wishlist fetches.
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  final AppLocalStorage _storage = AppLocalStorage();
  String? _activeStorageKey;
  int _fetchGeneration = 0;

  @override
  void onInit() {
    super.onInit();
    initFavourites();
    fetchFavouriteProducts();
  }

  /// Resolves a user-scoped storage key so different accounts do not share wishlists.
  String _currentStorageKey() {
    if (Firebase.apps.isNotEmpty) {
      final uid = FirebaseAuth.instance.currentUser?.uid.trim();
      if (uid != null && uid.isNotEmpty) {
        return '${_storageKeyPrefix}_$uid';
      }
    }
    return '${_storageKeyPrefix}_guest';
  }

  /// Loads favourites from local storage for the current user scope.
  void initFavourites() {
    final key = _currentStorageKey();
    _activeStorageKey = key;

    final json = _storage.readData<String>(key);
    favourites.clear();

    if (json != null && json.isNotEmpty) {
      try {
        final decoded = jsonDecode(json);
        if (decoded is Map) {
          final parsed = <String, bool>{};
          decoded.forEach((rawKey, rawValue) {
            final id = rawKey.toString().trim();
            if (id.isNotEmpty && rawValue == true) {
              parsed[id] = true;
            }
          });
          favourites.assignAll(parsed);
        }
      } catch (e) {
        if (kDebugMode) {
          debugPrint('[FAVOURITES CONTROLLER] Failed to decode storage: $e');
        }
      }
    }
  }

  /// Re-syncs local favourites if the authenticated user changed.
  bool syncUserScope() {
    final currentKey = _currentStorageKey();
    if (_activeStorageKey == currentKey) return false;

    _fetchGeneration++;
    favouriteProducts.clear();
    errorMessage.value = null;
    initFavourites();
    return true;
  }

  /// Returns whether a product is currently favourited.
  bool isFavourite(String productId) {
    final id = productId.trim();
    // Always read the RxMap so Obx registers a dependency even when id is empty.
    final isFav = favourites[id] ?? false;
    return id.isNotEmpty && isFav;
  }

  /// Toggles a product's wishlist state and persists it locally.
  void toggleFavouriteProduct(String productId, {ProductModel? product}) {
    syncUserScope();

    final id = productId.trim();
    if (id.isEmpty) return;

    if (!favourites.containsKey(id)) {
      favourites[id] = true;
      if (product != null && product.id.trim().isNotEmpty) {
        final alreadyListed =
            favouriteProducts.any((item) => item.id.trim() == id);
        if (!alreadyListed) {
          favouriteProducts.insert(0, product);
        }
        errorMessage.value = null;
      } else {
        fetchFavouriteProducts(showLoader: favouriteProducts.isEmpty);
      }
      saveFavouritesToStorage();
      AppLoaders.customSnackBar(
        message: 'Product has been added to the Wishlist.',
        backgroundColor: AppColors.success,
      );
    } else {
      favourites.remove(id);
      favouriteProducts.removeWhere((item) => item.id.trim() == id);
      saveFavouritesToStorage();
      favourites.refresh();
      AppLoaders.customSnackBar(
        message: 'Product has been removed from the Wishlist.',
        backgroundColor: AppColors.error,
      );
    }
  }

  /// Persists the current favourites map to GetStorage.
  void saveFavouritesToStorage() {
    final key = _activeStorageKey ?? _currentStorageKey();
    _activeStorageKey = key;
    final encodedJson = jsonEncode(favourites);
    _storage.saveData(key, encodedJson);
  }

  /// Fetches favourited products from Firestore and updates reactive state.
  Future<List<ProductModel>> fetchFavouriteProducts({
    bool showLoader = true,
  }) async {
    syncUserScope();
    final generation = ++_fetchGeneration;

    final productIds = favourites.keys.toList();
    if (productIds.isEmpty) {
      favouriteProducts.clear();
      errorMessage.value = null;
      isLoading.value = false;
      return [];
    }

    try {
      if (showLoader) isLoading.value = true;
      errorMessage.value = null;

      final productRepository = Get.isRegistered<ProductRepository>()
          ? ProductRepository.instance
          : Get.put<ProductRepository>(ProductRepository());

      final products = await productRepository.getFavouriteProducts(productIds);

      // Ignore stale responses if the user toggled items or switched accounts mid-flight.
      if (generation != _fetchGeneration) return favouriteProducts.toList();

      // Keep only items that are still favourited locally and preserve any
      // product added optimistically while this request was in flight.
      final activeIds = favourites.keys.toSet();
      final requestedIds = productIds.toSet();
      final fetchedById = <String, ProductModel>{
        for (final item in products)
          if (activeIds.contains(item.id.trim())) item.id.trim(): item,
      };
      final newlyAdded = favouriteProducts
          .where((item) {
            final id = item.id.trim();
            return activeIds.contains(id) &&
                !requestedIds.contains(id) &&
                !fetchedById.containsKey(id);
          })
          .toList();

      final merged = <ProductModel>[...newlyAdded, ...fetchedById.values];
      favouriteProducts.assignAll(merged);
      return merged;
    } catch (e) {
      if (generation != _fetchGeneration) return favouriteProducts.toList();
      errorMessage.value = e.toString();
      if (kDebugMode) {
        debugPrint('[FAVOURITES CONTROLLER] Error fetching wishlist: $e');
      }
      return [];
    } finally {
      if (generation == _fetchGeneration) {
        isLoading.value = false;
      }
    }
  }

  /// Clears in-memory wishlist state when signing out or deleting an account.
  void resetFavouritesState() {
    _fetchGeneration++;
    _activeStorageKey = null;
    favourites.clear();
    favouriteProducts.clear();
    errorMessage.value = null;
    isLoading.value = false;
  }
}
