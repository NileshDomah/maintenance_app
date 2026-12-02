import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/checklist_submission.dart';
import '../theme/app_theme.dart';

/// Mutable per-item answer state held by the fill screen; one per
/// template item. Nothing here is pre-selected.
class ItemAnswer {
  ItemResult? result;
  String description = '';
  final List<File> photos = [];
}

/// One inspection line: instruction (+ optional reference photo), the
/// Good/Defective toggle, and — only once Defective is picked — the
/// required fault description and photo controls (up to 3 photos).
class ChecklistItemCard extends StatefulWidget {
  const ChecklistItemCard({
    super.key,
    required this.order,
    required this.instruction,
    required this.referencePhotoUrl,
    required this.answer,
    required this.onChanged,
    this.showValidation = false,
  });

  final int order;
  final String instruction;
  final String? referencePhotoUrl;
  final ItemAnswer answer;
  final VoidCallback onChanged;
  final bool showValidation;

  @override
  State<ChecklistItemCard> createState() => _ChecklistItemCardState();
}

class _ChecklistItemCardState extends State<ChecklistItemCard> {
  final _picker = ImagePicker();

  bool get _invalid =>
      widget.showValidation &&
      (widget.answer.result == null ||
          (widget.answer.result == ItemResult.defective &&
              (widget.answer.description.trim().isEmpty || widget.answer.photos.isEmpty)));

  Future<void> _takePhoto() async {
    if (widget.answer.photos.length >= 3) return;
    final shot = await _picker.pickImage(source: ImageSource.camera, imageQuality: 85);
    if (shot == null) return;
    setState(() => widget.answer.photos.add(File(shot.path)));
    widget.onChanged();
  }

  Future<void> _addFromGallery() async {
    if (widget.answer.photos.length >= 3) return;
    final remaining = 3 - widget.answer.photos.length;
    final shots = await _picker.pickMultiImage(imageQuality: 85);
    if (shots.isEmpty) return;
    setState(() => widget.answer.photos.addAll(shots.take(remaining).map((x) => File(x.path))));
    widget.onChanged();
  }

  void _setResult(ItemResult? result) {
    setState(() {
      widget.answer.result = widget.answer.result == result ? null : result;
      if (widget.answer.result != ItemResult.defective) {
        widget.answer.description = '';
        widget.answer.photos.clear();
      }
    });
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final isDefective = widget.answer.result == ItemResult.defective;
    final isGood = widget.answer.result == ItemResult.good;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: _invalid ? const BorderSide(color: AppTheme.defectRed, width: 1.5) : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: AppTheme.primaryBlue,
                  child: Text('${widget.order}',
                      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(widget.instruction,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            if (widget.referencePhotoUrl != null) ...[
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () => _showEnlarged(context, widget.referencePhotoUrl!),
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: _referenceImage(widget.referencePhotoUrl!, height: 120),
                    ),
                    Positioned(
                      right: 6,
                      bottom: 6,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.zoom_in, color: Colors.white, size: 16),
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              const SizedBox(height: 10),
              Container(
                height: 48,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.flag_outlined, size: 16, color: Colors.orange.shade800),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text('No reference photo on file — flagged for an admin to add one.',
                          style: TextStyle(fontSize: 12, color: Colors.orange.shade900)),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _ResultButton(
                    label: 'Good',
                    icon: Icons.check_circle,
                    color: AppTheme.goodGreen,
                    selected: isGood,
                    onTap: () => _setResult(ItemResult.good),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ResultButton(
                    label: 'Defective',
                    icon: Icons.cancel,
                    color: AppTheme.defectRed,
                    selected: isDefective,
                    onTap: () => _setResult(ItemResult.defective),
                  ),
                ),
              ],
            ),
            if (isDefective) ...[
              const SizedBox(height: 14),
              TextFormField(
                initialValue: widget.answer.description,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Fault description (required)',
                ),
                onChanged: (v) {
                  widget.answer.description = v;
                  widget.onChanged();
                },
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final photo in widget.answer.photos)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.file(photo, width: 72, height: 72, fit: BoxFit.cover),
                    ),
                  if (widget.answer.photos.length < 3)
                    OutlinedButton.icon(
                      onPressed: _takePhoto,
                      icon: const Icon(Icons.camera_alt_outlined, size: 18),
                      label: const Text('Take Photo'),
                    ),
                  if (widget.answer.photos.length < 3)
                    OutlinedButton.icon(
                      onPressed: _addFromGallery,
                      icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                      label: const Text('Add Photos'),
                    ),
                ],
              ),
              if (_invalid && widget.answer.photos.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Text('At least one photo is required.',
                      style: TextStyle(color: AppTheme.defectRed, fontSize: 12)),
                ),
            ],
            if (_invalid && widget.answer.result == null)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text('Select Good or Defective.',
                    style: TextStyle(color: AppTheme.defectRed, fontSize: 12)),
              ),
          ],
        ),
      ),
    );
  }
}

class _ResultButton extends StatelessWidget {
  const _ResultButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, color: selected ? Colors.white : color),
      label: Text(label, style: TextStyle(color: selected ? Colors.white : color)),
      style: OutlinedButton.styleFrom(
        backgroundColor: selected ? color : Colors.transparent,
        side: BorderSide(color: color, width: 1.5),
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}

/// A reference photo may be a bundled asset (checklist templates shipped
/// with the app) or a remote URL (uploaded/replaced by an admin later).
Widget _referenceImage(String path, {double? height}) {
  final isNetwork = path.startsWith('http');
  return isNetwork
      ? Image.network(path, height: height, width: double.infinity, fit: BoxFit.cover)
      : Image.asset(path, height: height, width: double.infinity, fit: BoxFit.cover);
}

void _showEnlarged(BuildContext context, String path) {
  showDialog(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.black,
      insetPadding: const EdgeInsets.all(16),
      child: InteractiveViewer(
        child: _referenceImage(path),
      ),
    ),
  );
}
