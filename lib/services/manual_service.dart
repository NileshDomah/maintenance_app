import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../demo/demo_data.dart';
import '../models/manual_doc.dart';

class ManualService {
  ManualService({FirebaseFirestore? firestore, FirebaseStorage? storage})
      : _injectedFirestore = firestore,
        _injectedStorage = storage;

  final FirebaseFirestore? _injectedFirestore;
  final FirebaseStorage? _injectedStorage;

  FirebaseFirestore get _firestore => _injectedFirestore ?? FirebaseFirestore.instance;
  FirebaseStorage get _storage => _injectedStorage ?? FirebaseStorage.instance;

  CollectionReference<Map<String, dynamic>> get _manuals =>
      _firestore.collection('manuals');

  Stream<List<ManualDoc>> watchForMachine(String machineId) {
    if (kDemoMode) {
      return Stream.value(
        demoManuals.where((m) => m.machineId == machineId).toList(),
      );
    }
    return _manuals
        .where('machineId', isEqualTo: machineId)
        .orderBy('uploadedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(ManualDoc.fromDoc).toList());
  }

  Future<ManualDoc> upload({
    required String machineId,
    required String title,
    required ManualCategory category,
    required File file,
  }) async {
    final doc = _manuals.doc();
    final ref = _storage.ref('manuals/$machineId/${doc.id}.pdf');
    await ref.putFile(file);
    final fileUrl = await ref.getDownloadURL();
    final manual = ManualDoc(
      id: doc.id,
      machineId: machineId,
      title: title.trim(),
      category: category,
      fileUrl: fileUrl,
      uploadedAt: DateTime.now(),
    );
    await doc.set(manual.toMap());
    return manual;
  }

  /// Admin-only: records a manual entry with no backing file yet (e.g.
  /// seeding a title placeholder before the real PDF is uploaded).
  Future<ManualDoc> createPlaceholder({
    required String machineId,
    required String title,
    required ManualCategory category,
  }) async {
    final doc = _manuals.doc();
    final manual = ManualDoc(
      id: doc.id,
      machineId: machineId,
      title: title.trim(),
      category: category,
      fileUrl: '',
      uploadedAt: DateTime.now(),
    );
    await doc.set(manual.toMap());
    return manual;
  }

  Future<void> delete(ManualDoc manual) async {
    await _storage.refFromURL(manual.fileUrl).delete();
    await _manuals.doc(manual.id).delete();
  }
}
