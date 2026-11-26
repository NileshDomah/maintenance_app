class ChecklistTemplateItem {
  final String id;
  final int order;
  final String instruction;
  final String? referencePhotoUrl;

  const ChecklistTemplateItem({
    required this.id,
    required this.order,
    required this.instruction,
    this.referencePhotoUrl,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'order': order,
        'instruction': instruction,
        'referencePhotoUrl': referencePhotoUrl,
      };

  factory ChecklistTemplateItem.fromMap(Map<String, dynamic> map) {
    return ChecklistTemplateItem(
      id: map['id'] as String,
      order: map['order'] as int,
      instruction: map['instruction'] as String,
      referencePhotoUrl: map['referencePhotoUrl'] as String?,
    );
  }
}

/// A preventive-maintenance (or daily-inspection) checklist template.
/// Templates created from an uploaded paper checklist start unapproved
/// ([approved] = false) until an admin reviews and approves them, per
/// the requirement that templates must be checked before use.
class ChecklistTemplate {
  final String id;
  final String machineId;
  final String docNumber;
  final String version;
  final String title;
  final List<ChecklistTemplateItem> items;
  final bool approved;
  final String? sourcePdfUrl;

  const ChecklistTemplate({
    required this.id,
    required this.machineId,
    required this.docNumber,
    required this.version,
    required this.title,
    required this.items,
    this.approved = false,
    this.sourcePdfUrl,
  });

  Map<String, dynamic> toMap() => {
        'machineId': machineId,
        'docNumber': docNumber,
        'version': version,
        'title': title,
        'items': items.map((i) => i.toMap()).toList(),
        'approved': approved,
        'sourcePdfUrl': sourcePdfUrl,
      };

  factory ChecklistTemplate.fromMap(String id, Map<String, dynamic> map) {
    return ChecklistTemplate(
      id: id,
      machineId: map['machineId'] as String,
      docNumber: map['docNumber'] as String,
      version: map['version'] as String,
      title: map['title'] as String,
      items: (map['items'] as List)
          .map((i) => ChecklistTemplateItem.fromMap(Map<String, dynamic>.from(i as Map)))
          .toList(),
      approved: map['approved'] as bool? ?? false,
      sourcePdfUrl: map['sourcePdfUrl'] as String?,
    );
  }
}
