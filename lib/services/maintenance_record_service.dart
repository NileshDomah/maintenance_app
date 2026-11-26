import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../demo/demo_data.dart';
import '../models/app_user.dart';
import '../models/maintenance_record.dart';

class MaintenanceRecordService {
  MaintenanceRecordService({FirebaseFirestore? firestore, FirebaseStorage? storage})
      : _injectedFirestore = firestore,
        _injectedStorage = storage;

  final FirebaseFirestore? _injectedFirestore;
  final FirebaseStorage? _injectedStorage;

  FirebaseFirestore get _firestore => _injectedFirestore ?? FirebaseFirestore.instance;
  FirebaseStorage get _storage => _injectedStorage ?? FirebaseStorage.instance;

  CollectionReference<Map<String, dynamic>> get _records =>
      _firestore.collection('maintenance_records');

  Stream<List<MaintenanceRecord>> watchForMachine(String machineId) {
    if (kDemoMode) {
      final records = demoMaintenanceRecords.where((r) => r.machineId == machineId).toList()
        ..sort((a, b) => b.maintenanceDate.compareTo(a.maintenanceDate));
      return Stream.value(records);
    }
    return _records
        .where('machineId', isEqualTo: machineId)
        .orderBy('maintenanceDate', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(MaintenanceRecord.fromDoc).toList());
  }

  /// Technicians and admins can both call this; the uploader identity is
  /// always taken from the authenticated AppUser, never from client input,
  /// so the "who uploaded it" trail cannot be spoofed from the UI.
  Future<MaintenanceRecord> submit({
    required String machineId,
    required File pdfFile,
    required String pdfName,
    required DateTime maintenanceDate,
    required AppUser uploadedBy,
    String? remarks,
  }) async {
    if (kDemoMode) {
      final record = MaintenanceRecord(
        id: 'demo-${DateTime.now().millisecondsSinceEpoch}',
        machineId: machineId,
        pdfName: pdfName.trim(),
        fileUrl: pdfFile.path,
        maintenanceDate: maintenanceDate,
        remarks: remarks?.trim().isEmpty == true ? null : remarks?.trim(),
        uploadedByUid: uploadedBy.uid,
        uploadedByClockingCardId: uploadedBy.clockingCardId,
        uploadedByName: uploadedBy.name,
        uploadedAt: DateTime.now(),
      );
      demoMaintenanceRecords.add(record);
      return record;
    }
    final doc = _records.doc();
    final ref = _storage.ref('maintenance_records/$machineId/${doc.id}.pdf');
    await ref.putFile(pdfFile);
    final fileUrl = await ref.getDownloadURL();
    final record = MaintenanceRecord(
      id: doc.id,
      machineId: machineId,
      pdfName: pdfName.trim(),
      fileUrl: fileUrl,
      maintenanceDate: maintenanceDate,
      remarks: remarks?.trim().isEmpty == true ? null : remarks?.trim(),
      uploadedByUid: uploadedBy.uid,
      uploadedByClockingCardId: uploadedBy.clockingCardId,
      uploadedByName: uploadedBy.name,
      uploadedAt: DateTime.now(),
    );
    await doc.set(record.toMap());
    return record;
  }

  /// Admin-only (enforced by Firestore rules): technicians cannot delete
  /// saved maintenance records.
  Future<void> delete(MaintenanceRecord record) async {
    await _storage.refFromURL(record.fileUrl).delete();
    await _records.doc(record.id).delete();
  }
}
