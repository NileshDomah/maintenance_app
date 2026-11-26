import 'package:cloud_firestore/cloud_firestore.dart';

class SparePart {
  final String id;
  final String machineId;
  final String name;
  final String itemId;
  final String? manufacturerRef;
  final String? photoUrl;

  const SparePart({
    required this.id,
    required this.machineId,
    required this.name,
    required this.itemId,
    this.manufacturerRef,
    this.photoUrl,
  });

  factory SparePart.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return SparePart(
      id: doc.id,
      machineId: data['machineId'] as String,
      name: data['name'] as String,
      itemId: data['itemId'] as String,
      manufacturerRef: data['manufacturerRef'] as String?,
      photoUrl: data['photoUrl'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'machineId': machineId,
      'name': name,
      'itemId': itemId,
      'manufacturerRef': manufacturerRef,
      'photoUrl': photoUrl,
    };
  }
}
