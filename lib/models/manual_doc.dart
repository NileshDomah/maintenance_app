import 'package:cloud_firestore/cloud_firestore.dart';

enum ManualCategory { mechanical, electrical }

ManualCategory manualCategoryFromString(String value) {
  return value == 'electrical' ? ManualCategory.electrical : ManualCategory.mechanical;
}

String manualCategoryToString(ManualCategory category) {
  return category == ManualCategory.electrical ? 'electrical' : 'mechanical';
}

class ManualDoc {
  final String id;
  final String machineId;
  final String title;
  final ManualCategory category;
  final String fileUrl;
  final DateTime uploadedAt;

  const ManualDoc({
    required this.id,
    required this.machineId,
    required this.title,
    required this.category,
    required this.fileUrl,
    required this.uploadedAt,
  });

  factory ManualDoc.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return ManualDoc(
      id: doc.id,
      machineId: data['machineId'] as String,
      title: data['title'] as String,
      category: manualCategoryFromString(data['category'] as String),
      fileUrl: data['fileUrl'] as String,
      uploadedAt: (data['uploadedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'machineId': machineId,
      'title': title,
      'category': manualCategoryToString(category),
      'fileUrl': fileUrl,
      'uploadedAt': Timestamp.fromDate(uploadedAt),
    };
  }
}
