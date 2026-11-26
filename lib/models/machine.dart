import 'package:cloud_firestore/cloud_firestore.dart';

class Machine {
  final String id;
  final String assetId;
  final String name;
  final String brand;
  final String model;
  final String serialNumber;
  final String department;
  final String location;
  final String description;
  final String? photoUrl;
  final String qrCodeData;

  const Machine({
    required this.id,
    required this.assetId,
    required this.name,
    required this.brand,
    required this.model,
    required this.serialNumber,
    required this.qrCodeData,
    this.department = '',
    this.location = '',
    this.description = '',
    this.photoUrl,
  });

  factory Machine.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return Machine(
      id: doc.id,
      assetId: data['assetId'] as String,
      name: data['name'] as String,
      brand: data['brand'] as String? ?? '',
      model: data['model'] as String? ?? '',
      serialNumber: data['serialNumber'] as String? ?? '',
      department: data['department'] as String? ?? '',
      location: data['location'] as String? ?? '',
      description: data['description'] as String? ?? '',
      photoUrl: data['photoUrl'] as String?,
      qrCodeData: data['qrCodeData'] as String? ?? doc.id,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'assetId': assetId,
      'name': name,
      'brand': brand,
      'model': model,
      'serialNumber': serialNumber,
      'department': department,
      'location': location,
      'description': description,
      'photoUrl': photoUrl,
      'qrCodeData': qrCodeData,
    };
  }
}
