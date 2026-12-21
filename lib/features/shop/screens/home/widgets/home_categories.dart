import 'package:ecom/common/widgets/images_design/vertical_image_text.dart';
import 'package:ecom/common/widgets/shimmers/category_shimmer.dart';
import 'package:ecom/features/shop/controllers/category_controller.dart';
import 'package:ecom/features/shop/screens/sub_category/sub_categories.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeCategories extends StatelessWidget {
  const HomeCategories({super.key});

  @override
  Widget build(BuildContext context) {
    final categoryController = Get.put(CategoryController());

    return Obx(() {
      if (kDebugMode) {
        debugPrint(
          '[HOME CATEGORIES UI] isLoading: ${categoryController.isLoading.value} | '
          'all: ${categoryController.allCategories.length} | '
          'featured: ${categoryController.featuredCategories.length}',
        );
      }

      if (categoryController.isLoading.value) return const AppCategoryShimmer();

       if(categoryController.featuredCategories.isEmpty) {
        if (kDebugMode) {
          debugPrint('[HOME CATEGORIES UI] Showing empty state: No Categories Found!');
        }
        return Center(child: Text('No Categories Found!', style: Theme.of(context).textTheme.bodyMedium!.apply(color: Colors.white)));
      }

      return SizedBox(
        height: 80,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: categoryController.featuredCategories.length,
          scrollDirection: Axis.horizontal,
          itemBuilder: (_, index) {
            final category = categoryController.featuredCategories[index];
            if (kDebugMode) {
              debugPrint('[HOME CATEGORIES UI] Rendering[$index]: ${category.name} | image: ${category.image}');
            }

            return AppVerticalImageText(
              image: category.image,
              title: category.name,
              onTap: () => Get.to(() => SubCategoriesScreen(catrgory: category,)),
            );
          },
        ),
      );
    });
  }
}
