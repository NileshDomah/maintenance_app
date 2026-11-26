import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/checklist_submission.dart';
import '../../models/checklist_template.dart';
import '../../models/machine.dart';
import '../../services/app_session.dart';
import '../../services/checklist_submission_service.dart';
import '../../widgets/checklist_item_card.dart';

/// The structured digital checklist: one card per template item (Good /
/// Defective, with required description + photo once Defective is
/// picked), plus the event-level fields (engineer, remarks, spare parts,
/// maintenance date). Submitting creates one brand-new, immutable record.
class ChecklistFillScreen extends StatefulWidget {
  const ChecklistFillScreen({super.key, required this.machine, required this.template});

  final Machine machine;
  final ChecklistTemplate template;

  @override
  State<ChecklistFillScreen> createState() => _ChecklistFillScreenState();
}

class _ChecklistFillScreenState extends State<ChecklistFillScreen> {
  late final Map<String, ItemAnswer> _answers = {
    for (final item in widget.template.items) item.id: ItemAnswer(),
  };
  final _engineerController = TextEditingController();
  final _remarksController = TextEditingController();
  final _sparePartsController = TextEditingController();
  DateTime _maintenanceDate = DateTime.now();
  bool _showValidation = false;
  bool _submitting = false;

  @override
  void dispose() {
    _engineerController.dispose();
    _remarksController.dispose();
    _sparePartsController.dispose();
    super.dispose();
  }

  bool get _allValid => _answers.values.every((a) =>
      a.result != null &&
      (a.result != ItemResult.defective || (a.description.trim().isNotEmpty && a.photos.isNotEmpty)));

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _maintenanceDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _maintenanceDate = picked);
  }

  Future<void> _submit() async {
    setState(() => _showValidation = true);
    if (!_allValid) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Answer every item; defective items need a description and a photo.'),
      ));
      return;
    }
    final user = context.read<AppSession>().currentUser;
    if (user == null) return;

    setState(() => _submitting = true);
    final sortedItems = List.of(widget.template.items)..sort((a, b) => a.order.compareTo(b.order));
    final submission = ChecklistSubmission(
      id: '',
      templateId: widget.template.id,
      templateVersion: widget.template.version,
      machineId: widget.machine.id,
      assetId: widget.machine.assetId,
      department: widget.machine.department,
      location: widget.machine.location,
      maintenanceDate: _maintenanceDate,
      engineer: _engineerController.text.trim(),
      remarks: _remarksController.text.trim(),
      sparePartsUsed: _sparePartsController.text.trim(),
      submittedByUid: user.uid,
      submittedByClockingCardId: user.clockingCardId,
      submittedByName: user.name,
      submittedAt: DateTime.now(),
      itemResults: [
        for (final item in sortedItems)
          ChecklistItemResult(
            itemId: item.id,
            instruction: item.instruction,
            result: _answers[item.id]!.result!,
            faultDescription:
                _answers[item.id]!.result == ItemResult.defective ? _answers[item.id]!.description.trim() : null,
            photoUrls: const [],
          ),
      ],
    );
    final photosByItemId = {
      for (final entry in _answers.entries) entry.key: entry.value.photos,
    };

    try {
      await ChecklistSubmissionService().submit(submission, photosByItemId);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Checklist submitted.')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Could not submit checklist: $e')));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sortedItems = List.of(widget.template.items)..sort((a, b) => a.order.compareTo(b.order));
    return Scaffold(
      appBar: AppBar(title: Text(widget.template.title)),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            children: [
              Text('${widget.template.docNumber} • ${widget.template.version}',
                  style: const TextStyle(color: Colors.grey, fontSize: 13)),
              const SizedBox(height: 12),
              for (final item in sortedItems) ...[
                ChecklistItemCard(
                  order: item.order,
                  instruction: item.instruction,
                  referencePhotoUrl: item.referencePhotoUrl,
                  answer: _answers[item.id]!,
                  showValidation: _showValidation,
                  onChanged: () => setState(() {}),
                ),
                const SizedBox(height: 12),
              ],
              const Divider(height: 32),
              Text('Maintenance details', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: 'Maintenance date'),
                  child: Text(
                      '${_maintenanceDate.year}-${_maintenanceDate.month.toString().padLeft(2, '0')}-${_maintenanceDate.day.toString().padLeft(2, '0')}'),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _engineerController,
                decoration: const InputDecoration(labelText: 'Engineer'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _sparePartsController,
                decoration: const InputDecoration(labelText: 'Spare parts / consumables used'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _remarksController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Remarks'),
              ),
            ],
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: FilledButton(
              onPressed: _submitting ? null : _submit,
              child: _submitting
                  ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                  : const Text('Submit Checklist'),
            ),
          ),
        ],
      ),
    );
  }
}
