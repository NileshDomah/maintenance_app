import 'package:cloud_firestore/cloud_firestore.dart';

import '../demo/demo_data.dart';
import '../models/checklist_template.dart';

class ChecklistTemplateService {
  ChecklistTemplateService({FirebaseFirestore? firestore}) : _injectedFirestore = firestore;

  final FirebaseFirestore? _injectedFirestore;
  FirebaseFirestore get _firestore => _injectedFirestore ?? FirebaseFirestore.instance;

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
}
