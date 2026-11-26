import 'package:cloud_firestore/cloud_firestore.dart';

enum ItemResult { good, defective }

ItemResult itemResultFromString(String v) => v == 'defective' ? ItemResult.defective : ItemResult.good;
String itemResultToString(ItemResult r) => r == ItemResult.defective ? 'defective' : 'good';

/// One answered checklist line. [instruction] and [itemId] are copied from
/// the template at submission time so a later template edit never changes
/// what an already-submitted record says.
class ChecklistItemResult {
  final String itemId;
  final String instruction;
  final ItemResult result;
  final String? faultDescription;
  final List<String> photoUrls;

  const ChecklistItemResult({
    required this.itemId,
    required this.instruction,
    required this.result,
    this.faultDescription,
    this.photoUrls = const [],
  });

  bool get isDefective => result == ItemResult.defective;

  Map<String, dynamic> toMap() => {
        'itemId': itemId,
        'instruction': instruction,
        'result': itemResultToString(result),
        'faultDescription': faultDescription,
        'photoUrls': photoUrls,
      };

  factory ChecklistItemResult.fromMap(Map<String, dynamic> map) {
    return ChecklistItemResult(
      itemId: map['itemId'] as String,
      instruction: map['instruction'] as String,
      result: itemResultFromString(map['result'] as String),
      faultDescription: map['faultDescription'] as String?,
      photoUrls: List<String>.from(map['photoUrls'] as List? ?? const []),
    );
  }
}

/// One completed inspection/PM event. Every submission is its own
/// immutable record — nothing here is ever overwritten by a later
/// inspection of the same machine.
class ChecklistSubmission {
  final String id;
  final String templateId;
  final String templateVersion;
  final String machineId;
  final String assetId;
  final String department;
  final String location;
  final DateTime maintenanceDate;
  final String engineer;
  final String remarks;
  final String sparePartsUsed;
  final String submittedByUid;
  final String submittedByClockingCardId;
  final String submittedByName;
  final DateTime submittedAt;
  final List<ChecklistItemResult> itemResults;

  // Review state — set only by an explicit admin action, never implied.
  final bool reviewed;
  final String? reviewedByUid;
  final String? reviewedByName;
  final String? reviewComment;
  final String? followUpActions;
  final DateTime? reviewedAt;

  const ChecklistSubmission({
    required this.id,
    required this.templateId,
    required this.templateVersion,
    required this.machineId,
    required this.assetId,
    required this.department,
    required this.location,
    required this.maintenanceDate,
    required this.engineer,
    required this.remarks,
    required this.sparePartsUsed,
    required this.submittedByUid,
    required this.submittedByClockingCardId,
    required this.submittedByName,
    required this.submittedAt,
    required this.itemResults,
    this.reviewed = false,
    this.reviewedByUid,
    this.reviewedByName,
    this.reviewComment,
    this.followUpActions,
    this.reviewedAt,
  });

  bool get hasDefect => itemResults.any((r) => r.isDefective);

  ChecklistSubmission copyWithReview({
    required String reviewedByUid,
    required String reviewedByName,
    required String reviewComment,
    String? followUpActions,
  }) {
    return ChecklistSubmission(
      id: id,
      templateId: templateId,
      templateVersion: templateVersion,
      machineId: machineId,
      department: department,
      assetId: assetId,
      location: location,
      maintenanceDate: maintenanceDate,
      engineer: engineer,
      remarks: remarks,
      sparePartsUsed: sparePartsUsed,
      submittedByUid: submittedByUid,
      submittedByClockingCardId: submittedByClockingCardId,
      submittedByName: submittedByName,
      submittedAt: submittedAt,
      itemResults: itemResults,
      reviewed: true,
      reviewedByUid: reviewedByUid,
      reviewedByName: reviewedByName,
      reviewComment: reviewComment,
      followUpActions: followUpActions,
      reviewedAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'templateId': templateId,
        'templateVersion': templateVersion,
        'machineId': machineId,
        'assetId': assetId,
        'department': department,
        'location': location,
        'maintenanceDate': Timestamp.fromDate(maintenanceDate),
        'engineer': engineer,
        'remarks': remarks,
        'sparePartsUsed': sparePartsUsed,
        'submittedByUid': submittedByUid,
        'submittedByClockingCardId': submittedByClockingCardId,
        'submittedByName': submittedByName,
        'submittedAt': Timestamp.fromDate(submittedAt),
        'itemResults': itemResults.map((r) => r.toMap()).toList(),
        'reviewed': reviewed,
        'reviewedByUid': reviewedByUid,
        'reviewedByName': reviewedByName,
        'reviewComment': reviewComment,
        'followUpActions': followUpActions,
        'reviewedAt': reviewedAt == null ? null : Timestamp.fromDate(reviewedAt!),
      };

  factory ChecklistSubmission.fromMap(String id, Map<String, dynamic> map) {
    return ChecklistSubmission(
      id: id,
      templateId: map['templateId'] as String,
      templateVersion: map['templateVersion'] as String,
      machineId: map['machineId'] as String,
      assetId: map['assetId'] as String,
      department: map['department'] as String? ?? '',
      location: map['location'] as String? ?? '',
      maintenanceDate: (map['maintenanceDate'] as Timestamp).toDate(),
      engineer: map['engineer'] as String? ?? '',
      remarks: map['remarks'] as String? ?? '',
      sparePartsUsed: map['sparePartsUsed'] as String? ?? '',
      submittedByUid: map['submittedByUid'] as String,
      submittedByClockingCardId: map['submittedByClockingCardId'] as String,
      submittedByName: map['submittedByName'] as String,
      submittedAt: (map['submittedAt'] as Timestamp).toDate(),
      itemResults: (map['itemResults'] as List)
          .map((r) => ChecklistItemResult.fromMap(Map<String, dynamic>.from(r as Map)))
          .toList(),
      reviewed: map['reviewed'] as bool? ?? false,
      reviewedByUid: map['reviewedByUid'] as String?,
      reviewedByName: map['reviewedByName'] as String?,
      reviewComment: map['reviewComment'] as String?,
      followUpActions: map['followUpActions'] as String?,
      reviewedAt: map['reviewedAt'] == null ? null : (map['reviewedAt'] as Timestamp).toDate(),
    );
  }
}
