import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../demo/demo_data.dart';
import '../models/checklist_template.dart';

class ChecklistTemplateService {
  ChecklistTemplateService({FirebaseFirestore? firestore, FirebaseStorage? storage})
      : _injectedFirestore = firestore,
        _injectedStorage = storage;

  final FirebaseFirestore? _injectedFirestore;
  final FirebaseStorage? _injectedStorage;
  FirebaseFirestore get _firestore => _injectedFirestore ?? FirebaseFirestore.instance;
  FirebaseStorage get _storage => _injectedStorage ?? FirebaseStorage.instance;

  CollectionReference<Map<String, dynamic>> get _templates =>
      _firestore.collection('checklist_templates');

  /// Only approved templates for the given machine — never applied to
  /// equipment it wasn't built for.
  Stream<List<ChecklistTemplate>> watchApprovedForMachine(String machineId) {
    if (kDemoMode) {
      return Stream.value(
        demoChecklistTemplates.where((t) => t.machineId == machineId && t.approved).toList(),
      );
    }
    return _templates
        .where('machineId', isEqualTo: machineId)
        .where('approved', isEqualTo: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => ChecklistTemplate.fromMap(d.id, d.data())).toList());
  }

  Stream<List<ChecklistTemplate>> watchAll() {
    if (kDemoMode) return Stream.value(List.of(demoChecklistTemplates));
    return _templates
        .snapshots()
        .map((snap) => snap.docs.map((d) => ChecklistTemplate.fromMap(d.id, d.data())).toList());
  }

  Future<void> setApproved(String templateId, bool approved) {
    return _templates.doc(templateId).update({'approved': approved});
  }

  /// Admin-only: creates a template in the shared database. Any item
  /// whose referencePhotoUrl is a local bundled asset (not already an
  /// http URL) is uploaded to Storage first, so every user reads the
  /// same photo from the same shared record rather than each device
  /// needing its own copy of the asset.
  Future<ChecklistTemplate> create(ChecklistTemplate template) async {
    final doc = _templates.doc();
    final uploadedItems = <ChecklistTemplateItem>[];
    for (final item in template.items) {
      var photoUrl = item.referencePhotoUrl;
      if (photoUrl != null && !photoUrl.startsWith('http')) {
        final bytes = (await rootBundle.load(photoUrl)).buffer.asUint8List();
        final ref = _storage.ref('checklist_templates/${doc.id}/${item.id}.png');
        await ref.putData(bytes, SettableMetadata(contentType: 'image/png'));
        photoUrl = await ref.getDownloadURL();
      }
      uploadedItems.add(ChecklistTemplateItem(
        id: item.id,
        order: item.order,
        instruction: item.instruction,
        referencePhotoUrl: photoUrl,
      ));
    }
    final withId = ChecklistTemplate(
      id: doc.id,
      machineId: template.machineId,
      docNumber: template.docNumber,
      version: template.version,
      title: template.title,
      items: uploadedItems,
      approved: template.approved,
      sourcePdfUrl: template.sourcePdfUrl,
    );
    await doc.set(withId.toMap());
    return withId;
  }
}
