import 'package:cloud_firestore/cloud_firestore.dart';

import '../demo/demo_data.dart';
import '../models/spare_part.dart';

class SparePartService {
  SparePartService({FirebaseFirestore? firestore}) : _injectedFirestore = firestore;

  final FirebaseFirestore? _injectedFirestore;

  FirebaseFirestore get _firestore => _injectedFirestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _parts =>
      _firestore.collection('spare_parts');

  Stream<List<SparePart>> watchForMachine(String machineId) {
    if (kDemoMode) {
      return Stream.value(
        demoSpareParts.where((p) => p.machineId == machineId).toList(),
      );
    }
    return _parts
        .where('machineId', isEqualTo: machineId)
        .orderBy('name')
        .snapshots()
        .map((snap) => snap.docs.map(SparePart.fromDoc).toList());
  }

  Future<SparePart> create(SparePart part) async {
    final doc = _parts.doc();
    final withId = SparePart(
      id: doc.id,
      machineId: part.machineId,
      name: part.name,
      itemId: part.itemId,
      manufacturerRef: part.manufacturerRef,
      photoUrl: part.photoUrl,
    );
    await doc.set(withId.toMap());
    return withId;
  }

  Future<void> update(SparePart part) {
    return _parts.doc(part.id).update(part.toMap());
  }

  Future<void> delete(String id) {
    return _parts.doc(id).delete();
  }
}
