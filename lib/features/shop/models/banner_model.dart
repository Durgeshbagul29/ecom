import 'package:cloud_firestore/cloud_firestore.dart';

class BannerModel {
  String id;
  String imageUrl;
  final String targetScreen;
  final bool active;

  BannerModel({
    this.id = '',
    required this.imageUrl,
    required this.targetScreen,
    required this.active,
  });

  static BannerModel empty() =>
      BannerModel(imageUrl: '', targetScreen: '', active: false);

  Map<String, dynamic> toJson() {
    return {
      'ImageUrl': imageUrl,
      'TargetScreen': targetScreen,
      'Active': active,
    };
  }

  factory BannerModel.fromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    if (data == null) return BannerModel.empty();
    return BannerModel(
      id: document.id,
      imageUrl: data['ImageUrl']?.toString() ?? '',
      targetScreen: data['TargetScreen']?.toString() ?? '',
      active: data['Active'] is bool ? data['Active'] as bool : false,
    );
  }
}
