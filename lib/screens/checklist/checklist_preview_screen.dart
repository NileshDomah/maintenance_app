import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';

import '../../services/maintenance_record_service.dart';
import '../../services/app_session.dart';

/// Builds the final PDF from either a set of captured/cropped page images
/// or a directly-uploaded PDF, lets the technician preview it, then
/// collects the name/date/remarks required before saving under the
/// machine's preventive-maintenance records.
class ChecklistPreviewScreen extends StatefulWidget {
  const ChecklistPreviewScreen({
    super.key,
    required this.machineId,
    this.sourcePages,
    this.sourcePdf,
  }) : assert(sourcePages != null || sourcePdf != null);

  final String machineId;
  final List<File>? sourcePages;
  final File? sourcePdf;

  @override
  State<ChecklistPreviewScreen> createState() => _ChecklistPreviewScreenState();
}

class _ChecklistPreviewScreenState extends State<ChecklistPreviewScreen> {
  final _nameController = TextEditingController();
  final _remarksController = TextEditingController();
  DateTime _maintenanceDate = DateTime.now();
  File? _mergedPdf;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameController.text = 'Checklist ${_formatDate(DateTime.now())}';
    _buildPdf();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _buildPdf() async {
    if (widget.sourcePdf != null) {
      setState(() => _mergedPdf = widget.sourcePdf);
      return;
    }
    final doc = pw.Document();
    for (final page in widget.sourcePages!) {
      final bytes = await page.readAsBytes();
      final image = pw.MemoryImage(bytes);
      doc.addPage(
        pw.Page(
          build: (context) => pw.Center(child: pw.Image(image, fit: pw.BoxFit.contain)),
        ),
      );
    }
    final bytes = await doc.save();
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/checklist_${DateTime.now().millisecondsSinceEpoch}.pdf');
    await file.writeAsBytes(bytes);
    if (mounted) setState(() => _mergedPdf = file);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _maintenanceDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _maintenanceDate = picked);
  }

  Future<void> _save() async {
    if (_mergedPdf == null || _nameController.text.trim().isEmpty) return;
    final session = context.read<AppSession>();
    final user = session.currentUser;
    if (user == null) return;

    setState(() => _saving = true);
    try {
      await MaintenanceRecordService().submit(
        machineId: widget.machineId,
        pdfFile: _mergedPdf!,
        pdfName: _nameController.text.trim(),
        maintenanceDate: _maintenanceDate,
        uploadedBy: user,
        remarks: _remarksController.text,
      );
      if (mounted) {
        // Pop this preview screen and the capture screen beneath it,
        // returning to the Preventive Maintenance screen where the new
        // record now appears in the list.
        Navigator.pop(context);
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Could not save checklist: $e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Preview & Save Checklist')),
      body: _mergedPdf == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: PdfPreview(
                    build: (format) => _mergedPdf!.readAsBytes(),
                    canChangePageFormat: false,
                    canChangeOrientation: false,
                    allowPrinting: false,
                    allowSharing: false,
                    useActions: false,
                    loadingWidget: const Center(child: CircularProgressIndicator()),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _nameController,
                        decoration: const InputDecoration(labelText: 'PDF name'),
                      ),
                      const SizedBox(height: 12),
                      InkWell(
                        onTap: _pickDate,
                        child: InputDecorator(
                          decoration: const InputDecoration(labelText: 'Maintenance date'),
                          child: Text(_formatDate(_maintenanceDate)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _remarksController,
                        decoration: const InputDecoration(labelText: 'Remarks (optional)'),
                        maxLines: 2,
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: _saving ? null : _save,
                        child: _saving
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(strokeWidth: 2.5),
                              )
                            : const Text('Save Checklist'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
