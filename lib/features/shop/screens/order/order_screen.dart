import 'package:ecom/common/widgets/appbar/appbar.dart';
import 'package:ecom/features/shop/screens/order/widgets/order_list.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:flutter/material.dart';

class OrderScreen extends StatelessWidget {
  const OrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: Text(
          'My Orders',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        showBackArrow: true,
      ),
      body: const SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSizes.defaultSpace),

          /// My Orders
          child: OrderList(),
        ),
      ),
    );
  }
}
