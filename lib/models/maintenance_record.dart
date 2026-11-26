import 'package:cloud_firestore/cloud_firestore.dart';

class MaintenanceRecord {
  final String id;
  final String machineId;
  final String pdfName;
  final String fileUrl;
  final DateTime maintenanceDate;
  final String? remarks;
  final String uploadedByUid;
  final String uploadedByClockingCardId;
  final String uploadedByName;
  final DateTime uploadedAt;

  const MaintenanceRecord({
    required this.id,
    required this.machineId,
    required this.pdfName,
    required this.fileUrl,
    required this.maintenanceDate,
    required this.uploadedByUid,
    required this.uploadedByClockingCardId,
    required this.uploadedByName,
    required this.uploadedAt,
    this.remarks,
  });

  factory MaintenanceRecord.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return MaintenanceRecord(
      id: doc.id,
      machineId: data['machineId'] as String,
      pdfName: data['pdfName'] as String,
      fileUrl: data['fileUrl'] as String,
      maintenanceDate: (data['maintenanceDate'] as Timestamp).toDate(),
      remarks: data['remarks'] as String?,
      uploadedByUid: data['uploadedByUid'] as String,
      uploadedByClockingCardId: data['uploadedByClockingCardId'] as String,
      uploadedByName: data['uploadedByName'] as String,
      uploadedAt: (data['uploadedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'machineId': machineId,
      'pdfName': pdfName,
      'fileUrl': fileUrl,
      'maintenanceDate': Timestamp.fromDate(maintenanceDate),
      'remarks': remarks,
      'uploadedByUid': uploadedByUid,
      'uploadedByClockingCardId': uploadedByClockingCardId,
      'uploadedByName': uploadedByName,
      'uploadedAt': Timestamp.fromDate(uploadedAt),
    };
  }
}
