import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../demo/demo_data.dart';
import '../models/checklist_submission.dart';

class ChecklistSubmissionService {
  ChecklistSubmissionService({FirebaseFirestore? firestore, FirebaseStorage? storage})
      : _injectedFirestore = firestore,
        _injectedStorage = storage;

  final FirebaseFirestore? _injectedFirestore;
  final FirebaseStorage? _injectedStorage;
  FirebaseFirestore get _firestore => _injectedFirestore ?? FirebaseFirestore.instance;
  FirebaseStorage get _storage => _injectedStorage ?? FirebaseStorage.instance;

  CollectionReference<Map<String, dynamic>> get _submissions =>
      _firestore.collection('checklist_submissions');

  Stream<List<ChecklistSubmission>> watchForMachine(String machineId) {
    if (kDemoMode) {
      final list = demoChecklistSubmissions.where((s) => s.machineId == machineId).toList()
        ..sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
      return Stream.value(list);
    }
    return _submissions
        .where('machineId', isEqualTo: machineId)
        .orderBy('submittedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => ChecklistSubmission.fromMap(d.id, d.data())).toList());
  }

  /// All submissions, for the admin review dashboard.
  Stream<List<ChecklistSubmission>> watchAll() {
    if (kDemoMode) {
      final list = List<ChecklistSubmission>.of(demoChecklistSubmissions)
        ..sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
      return Stream.value(list);
    }
    return _submissions
        .orderBy('submittedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => ChecklistSubmission.fromMap(d.id, d.data())).toList());
  }

  /// Uploads each item's photos (if any aren't already remote URLs) and
  /// saves the submission as a brand-new, immutable record.
  Future<ChecklistSubmission> submit(ChecklistSubmission submission, Map<String, List<File>> photosByItemId) async {
    if (kDemoMode) {
      final withPhotos = ChecklistSubmission(
        id: 'demo-sub-${DateTime.now().millisecondsSinceEpoch}',
        templateId: submission.templateId,
        templateVersion: submission.templateVersion,
        machineId: submission.machineId,
        department: submission.department,
        assetId: submission.assetId,
        location: submission.location,
        maintenanceDate: submission.maintenanceDate,
        engineer: submission.engineer,
        remarks: submission.remarks,
        sparePartsUsed: submission.sparePartsUsed,
        submittedByUid: submission.submittedByUid,
        submittedByClockingCardId: submission.submittedByClockingCardId,
        submittedByName: submission.submittedByName,
        submittedAt: DateTime.now(),
        itemResults: submission.itemResults.map((r) {
          final files = photosByItemId[r.itemId] ?? const [];
          return ChecklistItemResult(
            itemId: r.itemId,
            instruction: r.instruction,
            result: r.result,
            faultDescription: r.faultDescription,
            photoUrls: files.map((f) => f.path).toList(),
          );
        }).toList(),
      );
      demoChecklistSubmissions.add(withPhotos);
      return withPhotos;
    }

    final doc = _submissions.doc();
    final itemResults = <ChecklistItemResult>[];
    for (final r in submission.itemResults) {
      final files = photosByItemId[r.itemId] ?? const [];
      final urls = <String>[];
      for (var i = 0; i < files.length; i++) {
        final ref = _storage.ref('checklist_submissions/${doc.id}/${r.itemId}_$i.jpg');
        await ref.putFile(files[i]);
        urls.add(await ref.getDownloadURL());
      }
      itemResults.add(ChecklistItemResult(
        itemId: r.itemId,
        instruction: r.instruction,
        result: r.result,
        faultDescription: r.faultDescription,
        photoUrls: urls,
      ));
    }
    final record = ChecklistSubmission(
      id: doc.id,
      templateId: submission.templateId,
      templateVersion: submission.templateVersion,
      machineId: submission.machineId,
      department: submission.department,
      assetId: submission.assetId,
      location: submission.location,
      maintenanceDate: submission.maintenanceDate,
      engineer: submission.engineer,
      remarks: submission.remarks,
      sparePartsUsed: submission.sparePartsUsed,
      submittedByUid: submission.submittedByUid,
      submittedByClockingCardId: submission.submittedByClockingCardId,
      submittedByName: submission.submittedByName,
      submittedAt: DateTime.now(),
      itemResults: itemResults,
    );
    await doc.set(record.toMap());
    return record;
  }

  /// Admin-only (enforced by Firestore rules): records who reviewed the
  /// submission, when, and with what comment. Never flips any defect to
  /// "repaired" or the machine to "safe" — that's a separate action.
  Future<void> review(
    ChecklistSubmission submission, {
    required String reviewedByUid,
    required String reviewedByName,
    required String reviewComment,
    String? followUpActions,
  }) async {
    final reviewed = submission.copyWithReview(
      reviewedByUid: reviewedByUid,
      reviewedByName: reviewedByName,
      reviewComment: reviewComment,
      followUpActions: followUpActions,
    );
    if (kDemoMode) {
      final idx = demoChecklistSubmissions.indexWhere((s) => s.id == submission.id);
      if (idx != -1) demoChecklistSubmissions[idx] = reviewed;
      return;
    }
    await _submissions.doc(submission.id).update(reviewed.toMap());
  }
}
