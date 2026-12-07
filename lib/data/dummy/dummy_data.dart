import 'package:ecom/features/shop/models/banner_model.dart';
import 'package:ecom/features/shop/models/brand_category_model.dart';
import 'package:ecom/features/shop/models/brand_model.dart';
import 'package:ecom/features/shop/models/category_model.dart';
import 'package:ecom/features/shop/models/product_attribute_model.dart';
import 'package:ecom/features/shop/models/product_category_model.dart';
import 'package:ecom/features/shop/models/product_model.dart';
import 'package:ecom/features/shop/models/product_variation_model.dart';
import 'package:ecom/utils/constants/enums.dart';
import 'package:ecom/utils/constants/images.dart';

/// Sample dummy data for testing backend (Firestore + Cloudinary).
/// All image paths reference constants defined in [AppImages].
class AppDummyData {
  AppDummyData._();

  /// Banners
  static final List<BannerModel> banners = [
    BannerModel(
      id: '1',
      imageUrl: AppImages.homeBanner1,
      targetScreen: '/store',
      active: true,
    ),
    BannerModel(
      id: '2',
      imageUrl: AppImages.homeBanner2,
      targetScreen: '/all-products',
      active: true,
    ),
    BannerModel(
      id: '3',
      imageUrl: AppImages.homeBanner3,
      targetScreen: '/cart',
      active: true,
    ),
    BannerModel(
      id: '4',
      imageUrl: AppImages.homeBanner4,
      targetScreen: '/wishlist',
      active: false,
    ),
  ];

  /// Categories & Sub-Categories
  static final List<CategoryModel> categories = [
    // Parent Categories
    CategoryModel(
      id: '1',
      name: 'Shoes',
      image: AppImages.shoes,
      isFeatured: true,
    ),
    CategoryModel(
      id: '2',
      name: 'Fashion',
      image: AppImages.fashion,
      isFeatured: true,
    ),
    CategoryModel(
      id: '3',
      name: 'Electronics',
      image: AppImages.electronics,
      isFeatured: true,
    ),
    CategoryModel(
      id: '4',
      name: 'Furniture',
      image: AppImages.furniture,
      isFeatured: true,
    ),
    CategoryModel(
      id: '5',
      name: 'Home',
      image: AppImages.homeAccessories,
      isFeatured: true,
    ),
    CategoryModel(
      id: '6',
      name: 'Drinks',
      image: AppImages.drinks,
      isFeatured: true,
    ),
    CategoryModel(
      id: '7',
      name: 'Mobiles',
      image: AppImages.mobiles,
      isFeatured: true,
    ),
    CategoryModel(
      id: '8',
      name: 'Laptops',
      image: AppImages.laptops,
      isFeatured: true,
    ),

    // Sub-Categories for Shoes (parentId: '1')
    CategoryModel(
      id: '9',
      name: 'Sports Shoes',
      image: AppImages.shoe1,
      parentId: '1',
      isFeatured: false,
    ),
    CategoryModel(
      id: '10',
      name: 'Casual Shoes',
      image: AppImages.shoe2,
      parentId: '1',
      isFeatured: false,
    ),

    // Sub-Categories for Fashion (parentId: '2')
    CategoryModel(
      id: '11',
      name: 'Shirts',
      image: AppImages.shirt4,
      parentId: '2',
      isFeatured: false,
    ),
    CategoryModel(
      id: '12',
      name: 'Jackets',
      image: AppImages.jacket,
      parentId: '2',
      isFeatured: false,
    ),
    CategoryModel(
      id: '13',
      name: 'Watches',
      image: AppImages.watch1,
      parentId: '2',
      isFeatured: false,
    ),
    CategoryModel(
      id: '14',
      name: 'Sports Wear',
      image: AppImages.sports1,
      parentId: '2',
      isFeatured: false,
    ),

    // Sub-Categories for Electronics (parentId: '3')
    CategoryModel(
      id: '15',
      name: 'Smart Watches',
      image: AppImages.watch3,
      parentId: '3',
      isFeatured: false,
    ),
    CategoryModel(
      id: '16',
      name: 'Accessories',
      image: AppImages.belt,
      parentId: '2',
      isFeatured: false,
    ),
  ];

  /// Brands
  static final List<BrandModel> brands = [
    BrandModel(
      id: '1',
      name: 'Nike',
      image: AppImages.nike,
      productsCount: 4,
      isFeatured: true,
    ),
    BrandModel(
      id: '2',
      name: 'Zara',
      image: AppImages.brandBlack,
      productsCount: 3,
      isFeatured: true,
    ),
    BrandModel(
      id: '3',
      name: 'UrbanWear',
      image: AppImages.brandWhite,
      productsCount: 2,
      isFeatured: true,
    ),
    BrandModel(
      id: '4',
      name: 'ChronoTech',
      image: AppImages.watch2,
      productsCount: 2,
      isFeatured: false,
    ),
  ];

  /// Brand-Category Mappings
  static final List<BrandCategoryModel> brandCategories = [
    BrandCategoryModel(brandId: '1', categoryId: '1'),
    BrandCategoryModel(brandId: '1', categoryId: '9'),
    BrandCategoryModel(brandId: '2', categoryId: '2'),
    BrandCategoryModel(brandId: '2', categoryId: '11'),
    BrandCategoryModel(brandId: '2', categoryId: '12'),
    BrandCategoryModel(brandId: '3', categoryId: '2'),
    BrandCategoryModel(brandId: '4', categoryId: '3'),
    BrandCategoryModel(brandId: '4', categoryId: '15'),
  ];

  /// Products (linked to categories and sub-categories)
  static final List<ProductModel> products = [
    ProductModel(
      id: '001',
      title: 'Nike Air Runner Shoes',
      stock: 25,
      price: 135.0,
      salePrice: 99.0,
      isFeatured: true,
      thumbnail: AppImages.shoe1,
      description: 'Lightweight breathable running shoes built for daily training and comfort.',
      brand: brands[0],
      images: [AppImages.shoe1, AppImages.shoe1_1, AppImages.shoe3],
      sku: 'NIKE-SHOE-001',
      categoryId: '1',
      subCategoryId: '9',
      productType: ProductType.variable.name,
      productAttributes: [
        ProductAttributeModel(name: 'Color', values: ['Black', 'Blue']),
        ProductAttributeModel(name: 'Size', values: ['EU 40', 'EU 42', 'EU 44']),
      ],
      productVariations: [
        ProductVariationModel(
          id: '1',
          stock: 10,
          price: 135.0,
          salePrice: 99.0,
          image: AppImages.shoe1,
          description: 'Black Edition - EU 42',
          attributeValues: {'Color': 'Black', 'Size': 'EU 42'},
        ),
        ProductVariationModel(
          id: '2',
          stock: 15,
          price: 135.0,
          salePrice: 109.0,
          image: AppImages.shoe1_1,
          description: 'Blue Edition - EU 44',
          attributeValues: {'Color': 'Blue', 'Size': 'EU 44'},
        ),
      ],
    ),
    ProductModel(
      id: '002',
      title: 'Classic Street Sneakers',
      stock: 18,
      price: 89.0,
      salePrice: 69.0,
      isFeatured: true,
      thumbnail: AppImages.shoe2,
      description: 'Everyday casual sneakers with cushioned sole and durable canvas upper.',
      brand: brands[0],
      images: [AppImages.shoe2, AppImages.shoe2_1, AppImages.shoe4],
      sku: 'NIKE-SHOE-002',
      categoryId: '1',
      subCategoryId: '10',
      productType: ProductType.single.name,
    ),
    ProductModel(
      id: '003',
      title: 'Men Slim Fit Casual Shirt',
      stock: 30,
      price: 49.0,
      salePrice: 39.0,
      isFeatured: true,
      thumbnail: AppImages.shirt4,
      description: 'Soft cotton slim-fit shirt suitable for office and weekend wear.',
      brand: brands[1],
      images: [AppImages.shirt4, AppImages.shirt5, AppImages.shirt],
      sku: 'ZARA-SHRT-003',
      categoryId: '2',
      subCategoryId: '11',
      productType: ProductType.variable.name,
      productAttributes: [
        ProductAttributeModel(name: 'Size', values: ['M', 'L', 'XL']),
      ],
      productVariations: [
        ProductVariationModel(
          id: '1',
          stock: 15,
          price: 49.0,
          salePrice: 39.0,
          image: AppImages.shirt4,
          attributeValues: {'Size': 'M'},
        ),
        ProductVariationModel(
          id: '2',
          stock: 15,
          price: 49.0,
          salePrice: 39.0,
          image: AppImages.shirt5,
          attributeValues: {'Size': 'L'},
        ),
      ],
    ),
    ProductModel(
      id: '004',
      title: 'Winter Biker Leather Jacket',
      stock: 12,
      price: 179.0,
      salePrice: 139.0,
      isFeatured: true,
      thumbnail: AppImages.jacket,
      description: 'Premium faux-leather biker jacket with zip pockets and warm inner lining.',
      brand: brands[1],
      images: [AppImages.jacket, AppImages.jacket2, AppImages.jacket3],
      sku: 'ZARA-JCKT-004',
      categoryId: '2',
      subCategoryId: '12',
      productType: ProductType.single.name,
    ),
    ProductModel(
      id: '005',
      title: "Men's Brown Leather Belt",
      stock: 40,
      price: 35.0,
      salePrice: 25.0,
      isFeatured: false,
      thumbnail: AppImages.belt,
      description: 'Genuine leather formal & casual belt with brushed metal buckle.',
      brand: brands[2],
      images: [AppImages.belt],
      sku: 'URB-BELT-005',
      categoryId: '2',
      subCategoryId: '16',
      productType: ProductType.single.name,
    ),
    ProductModel(
      id: '006',
      title: 'ChronoTech Smart Watch Pro',
      stock: 20,
      price: 199.0,
      salePrice: 159.0,
      isFeatured: true,
      thumbnail: AppImages.watch3,
      description: 'AMOLED fitness & notification smart watch with 7-day battery life.',
      brand: brands[3],
      images: [AppImages.watch3, AppImages.watch4, AppImages.watch1],
      sku: 'CHRN-WTCH-006',
      categoryId: '3',
      subCategoryId: '15',
      productType: ProductType.single.name,
    ),
    ProductModel(
      id: '007',
      title: 'Pro Training Sports Tracksuit',
      stock: 22,
      price: 95.0,
      salePrice: 75.0,
      isFeatured: false,
      thumbnail: AppImages.sports1,
      description: 'Moisture-wicking athletic tracksuit designed for gym and outdoor runs.',
      brand: brands[0],
      images: [AppImages.sports1, AppImages.sports2, AppImages.sports3],
      sku: 'NIKE-SPRT-007',
      categoryId: '2',
      subCategoryId: '14',
      productType: ProductType.single.name,
    ),
    ProductModel(
      id: '008',
      title: 'Signature Eau De Parfum',
      stock: 35,
      price: 65.0,
      salePrice: 52.0,
      isFeatured: false,
      thumbnail: AppImages.perfume,
      description: 'Long-lasting woody and citrus fragrance for everyday elegance.',
      brand: brands[2],
      images: [AppImages.perfume, AppImages.shampoo],
      sku: 'URB-PERF-008',
      categoryId: '2',
      subCategoryId: '16',
      productType: ProductType.single.name,
    ),
  ];

  /// Product-Category Mappings (links each product to its parent category and sub-category)
  static final List<ProductCategoryModel> productCategories = [
    ProductCategoryModel(productId: '001', categoryId: '1'),
    ProductCategoryModel(productId: '001', categoryId: '9'),
    ProductCategoryModel(productId: '002', categoryId: '1'),
    ProductCategoryModel(productId: '002', categoryId: '10'),
    ProductCategoryModel(productId: '003', categoryId: '2'),
    ProductCategoryModel(productId: '003', categoryId: '11'),
    ProductCategoryModel(productId: '004', categoryId: '2'),
    ProductCategoryModel(productId: '004', categoryId: '12'),
    ProductCategoryModel(productId: '005', categoryId: '2'),
    ProductCategoryModel(productId: '005', categoryId: '16'),
    ProductCategoryModel(productId: '006', categoryId: '3'),
    ProductCategoryModel(productId: '006', categoryId: '15'),
    ProductCategoryModel(productId: '007', categoryId: '2'),
    ProductCategoryModel(productId: '007', categoryId: '14'),
    ProductCategoryModel(productId: '008', categoryId: '2'),
    ProductCategoryModel(productId: '008', categoryId: '16'),
  ];
}
