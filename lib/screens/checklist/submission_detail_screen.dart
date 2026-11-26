import 'dart:io';

import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';

import '../../models/checklist_submission.dart';
import '../../services/app_session.dart';
import '../../services/checklist_submission_service.dart';
import '../../theme/app_theme.dart';

class SubmissionDetailScreen extends StatefulWidget {
  const SubmissionDetailScreen({super.key, required this.submission});

  final ChecklistSubmission submission;

  @override
  State<SubmissionDetailScreen> createState() => _SubmissionDetailScreenState();
}

class _SubmissionDetailScreenState extends State<SubmissionDetailScreen> {
  late ChecklistSubmission _submission = widget.submission;
  bool _generatingPdf = false;

  String _fmtDate(DateTime d) => '${d.day}/${d.month}/${d.year}';
  String _fmtDateTime(DateTime d) => '${_fmtDate(d)} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  Future<void> _openReviewDialog() async {
    final commentController = TextEditingController();
    final followUpController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Review checklist'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: commentController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Review comment'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: followUpController,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Follow-up action (optional)'),
            ),
            const SizedBox(height: 8),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Reviewing records that you checked this submission — it does not '
                'mark any defect as repaired or the machine as safe.',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Confirm review')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    if (commentController.text.trim().isEmpty) return;

    final admin = context.read<AppSession>().currentUser;
    if (admin == null) return;
    await ChecklistSubmissionService().review(
      _submission,
      reviewedByUid: admin.uid,
      reviewedByName: admin.name,
      reviewComment: commentController.text.trim(),
      followUpActions: followUpController.text.trim().isEmpty ? null : followUpController.text.trim(),
    );
    setState(() {
      _submission = _submission.copyWithReview(
        reviewedByUid: admin.uid,
        reviewedByName: admin.name,
        reviewComment: commentController.text.trim(),
        followUpActions: followUpController.text.trim().isEmpty ? null : followUpController.text.trim(),
      );
    });
  }

  Future<void> _downloadPdf() async {
    setState(() => _generatingPdf = true);
    try {
      final doc = pw.Document();
      final s = _submission;
      doc.addPage(
        pw.MultiPage(
          build: (context) => [
            pw.Header(level: 0, text: 'Maintenance Checklist Report'),
            pw.Text('Asset ID: ${s.assetId}    Location: ${s.location}'),
            pw.Text('Maintenance date: ${_fmtDate(s.maintenanceDate)}    Engineer: ${s.engineer}'),
            pw.Text('Submitted by: ${s.submittedByName} (${s.submittedByClockingCardId}) on ${_fmtDateTime(s.submittedAt)}'),
            pw.Text('Template: ${s.templateId} ${s.templateVersion}'),
            if (s.remarks.isNotEmpty) pw.Text('Remarks: ${s.remarks}'),
            if (s.sparePartsUsed.isNotEmpty) pw.Text('Spare parts used: ${s.sparePartsUsed}'),
            pw.SizedBox(height: 16),
            pw.Text('Inspection results', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 8),
            for (final r in s.itemResults) ...[
              pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 10),
                padding: const pw.EdgeInsets.all(8),
                decoration: pw.BoxDecoration(border: pw.Border.all(width: 0.5)),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(r.instruction, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.Text('Result: ${r.isDefective ? 'DEFECTIVE' : 'Good'}'),
                    if (r.faultDescription != null) pw.Text('Fault: ${r.faultDescription}'),
                    if (r.photoUrls.isNotEmpty)
                      pw.Wrap(
                        children: [
                          for (final path in r.photoUrls)
                            if (File(path).existsSync())
                              pw.Container(
                                margin: const pw.EdgeInsets.only(top: 6, right: 6),
                                width: 90,
                                height: 90,
                                child: pw.Image(pw.MemoryImage(File(path).readAsBytesSync()), fit: pw.BoxFit.cover),
                              ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
            pw.SizedBox(height: 12),
            pw.Text('Review', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            pw.Text(s.reviewed
                ? 'Reviewed by ${s.reviewedByName} on ${_fmtDateTime(s.reviewedAt!)}\nComment: ${s.reviewComment}'
                    '${s.followUpActions != null ? '\nFollow-up: ${s.followUpActions}' : ''}'
                : 'Not yet reviewed.'),
          ],
        ),
      );
      await Printing.layoutPdf(onLayout: (format) async => doc.save());
    } finally {
      if (mounted) setState(() => _generatingPdf = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AppSession>().isAdmin;
    final s = _submission;
    final sortedResults = s.itemResults;

    return Scaffold(
      appBar: AppBar(title: const Text('Checklist Record')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Asset ${s.assetId} • ${s.location}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text('Maintenance date: ${_fmtDate(s.maintenanceDate)}'),
                  if (s.engineer.isNotEmpty) Text('Engineer: ${s.engineer}'),
                  Text('Submitted by: ${s.submittedByName} (${s.submittedByClockingCardId})'),
                  Text('Submitted: ${_fmtDateTime(s.submittedAt)}'),
                  if (s.sparePartsUsed.isNotEmpty) Text('Spare parts used: ${s.sparePartsUsed}'),
                  if (s.remarks.isNotEmpty) Text('Remarks: ${s.remarks}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          for (final r in sortedResults) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          r.isDefective ? Icons.cancel : Icons.check_circle,
                          color: r.isDefective ? AppTheme.defectRed : AppTheme.goodGreen,
                        ),
                        const SizedBox(width: 8),
                        Expanded(child: Text(r.instruction, style: const TextStyle(fontWeight: FontWeight.w600))),
                      ],
                    ),
                    if (r.isDefective) ...[
                      const SizedBox(height: 8),
                      Text('Fault: ${r.faultDescription ?? ''}'),
                      if (r.photoUrls.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            for (final path in r.photoUrls)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: path.startsWith('http')
                                    ? Image.network(path, width: 80, height: 80, fit: BoxFit.cover)
                                    : Image.file(File(path), width: 80, height: 80, fit: BoxFit.cover),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
          Card(
            color: s.reviewed ? null : AppTheme.surface,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.reviewed ? 'Reviewed' : 'Awaiting review',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  if (s.reviewed) ...[
                    const SizedBox(height: 6),
                    Text('By ${s.reviewedByName} on ${_fmtDateTime(s.reviewedAt!)}'),
                    Text('Comment: ${s.reviewComment}'),
                    if (s.followUpActions != null) Text('Follow-up: ${s.followUpActions}'),
                  ],
                  if (isAdmin && !s.reviewed) ...[
                    const SizedBox(height: 10),
                    FilledButton(onPressed: _openReviewDialog, child: const Text('Review this checklist')),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _generatingPdf ? null : _downloadPdf,
            icon: const Icon(Icons.picture_as_pdf_outlined),
            label: Text(_generatingPdf ? 'Preparing PDF...' : 'Download PDF Report'),
          ),
        ],
      ),
    );
  }
}
