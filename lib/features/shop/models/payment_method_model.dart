import 'package:flutter/material.dart';

class PaymentMethodModel {
  const PaymentMethodModel({
    required this.id,
    required this.name,
    this.subtitle = '',
    this.category = '',
    this.image = '',
    this.icon,
    this.iconColor,
  });

  final String id;
  final String name;
  final String subtitle;
  final String category;
  final String image;
  final IconData? icon;
  final Color? iconColor;

  bool get hasImage => image.isNotEmpty;

  static PaymentMethodModel empty() =>
      const PaymentMethodModel(id: '', name: '');
}
