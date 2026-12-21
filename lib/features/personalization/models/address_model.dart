import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecom/utils/formatters/formatter.dart';

/// Model class representing a user's shipping/delivery address.
class AddressModel {
  String id;
  final String name;
  final String phoneNumber;
  final String street;
  final String city;
  final String state;
  final String postalCode;
  final String country;
  final DateTime? dateTime;
  bool selectedAddress;

  AddressModel({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.street,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.country,
    this.dateTime,
    this.selectedAddress = true,
  });

  /// Helper getter to format the phone number.
  String get formattedPhoneNo => AppFormatter.formatPhoneNumber(phoneNumber);

  /// Static function to create an empty AddressModel.
  static AddressModel empty() => AddressModel(
        id: '',
        name: '',
        phoneNumber: '',
        street: '',
        city: '',
        state: '',
        postalCode: '',
        country: '',
        selectedAddress: false,
      );

  /// Convert model to JSON structure for storing data in Firestore.
  Map<String, dynamic> toJson() {
    return {
      'Id': id,
      'Name': name,
      'PhoneNumber': phoneNumber,
      'Street': street,
      'City': city,
      'State': state,
      'PostalCode': postalCode,
      'Country': country,
      'DateTime': dateTime ?? DateTime.now(),
      'SelectedAddress': selectedAddress,
    };
  }

  /// Factory constructor to create an AddressModel from a map.
  factory AddressModel.fromMap(Map<String, dynamic> data) {
    return AddressModel(
      id: data['Id']?.toString() ?? '',
      name: data['Name']?.toString() ?? '',
      phoneNumber: data['PhoneNumber']?.toString() ?? '',
      street: data['Street']?.toString() ?? '',
      city: data['City']?.toString() ?? '',
      state: data['State']?.toString() ?? '',
      postalCode: data['PostalCode']?.toString() ?? '',
      country: data['Country']?.toString() ?? '',
      selectedAddress: data['SelectedAddress'] is bool
          ? data['SelectedAddress'] as bool
          : false,
      dateTime: _parseDateTime(data['DateTime']),
    );
  }

  /// Factory constructor to create an AddressModel from a Firestore DocumentSnapshot.
  factory AddressModel.fromDocumentSnapshot(DocumentSnapshot snapshot) {
    final rawData = snapshot.data();
    if (rawData is! Map<String, dynamic>) {
      return AddressModel.empty();
    }

    return AddressModel(
      id: snapshot.id,
      name: rawData['Name']?.toString() ?? '',
      phoneNumber: rawData['PhoneNumber']?.toString() ?? '',
      street: rawData['Street']?.toString() ?? '',
      city: rawData['City']?.toString() ?? '',
      state: rawData['State']?.toString() ?? '',
      postalCode: rawData['PostalCode']?.toString() ?? '',
      country: rawData['Country']?.toString() ?? '',
      dateTime: _parseDateTime(rawData['DateTime']),
      selectedAddress: rawData['SelectedAddress'] is bool
          ? rawData['SelectedAddress'] as bool
          : false,
    );
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  @override
  String toString() {
    final stateAndPostal = '$state $postalCode'.trim();
    return [street, city, stateAndPostal, country]
        .where((part) => part.trim().isNotEmpty)
        .join(', ');
  }
}
