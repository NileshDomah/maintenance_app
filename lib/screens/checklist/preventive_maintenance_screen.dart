import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/checklist_submission.dart';
import '../../models/checklist_template.dart';
import '../../models/maintenance_record.dart';
import '../../services/app_session.dart';
import '../../services/checklist_submission_service.dart';
import '../../services/checklist_template_service.dart';
import '../../services/machine_service.dart';
import '../../services/maintenance_record_service.dart';
import '../../theme/app_theme.dart';
import 'checklist_capture_screen.dart';
import 'checklist_fill_screen.dart';
import 'submission_detail_screen.dart';

class PreventiveMaintenanceScreen extends StatelessWidget {
  const PreventiveMaintenanceScreen({super.key, required this.machineId});

  final String machineId;

  Future<void> _fillChecklist(BuildContext context) async {
    final machine = await MachineService().getById(machineId);
    final templates = await ChecklistTemplateService().watchApprovedForMachine(machineId).first;
    if (!context.mounted) return;
    if (templates.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('No approved checklist template for this machine yet.'),
      ));
      return;
    }
    ChecklistTemplate? template = templates.first;
    if (templates.length > 1) {
      template = await showDialog<ChecklistTemplate>(
        context: context,
        builder: (ctx) => SimpleDialog(
          title: const Text('Choose a checklist'),
          children: templates
              .map((t) => SimpleDialogOption(
                    onPressed: () => Navigator.pop(ctx, t),
                    child: ListTile(
                      title: Text(t.title),
                      subtitle: Text('${t.docNumber} • ${t.version}'),
                    ),
                  ))
              .toList(),
        ),
      );
    }
    if (template == null || !context.mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ChecklistFillScreen(machine: machine, template: template!)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AppSession>().isAdmin;
    return Scaffold(
      appBar: AppBar(title: const Text('Preventive Maintenance')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _fillChecklist(context),
                  icon: const Icon(Icons.fact_check_outlined),
                  label: const Text('Fill PM Checklist'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ChecklistCaptureScreen(machineId: machineId)),
                  ),
                  icon: const Icon(Icons.document_scanner_outlined),
                  label: const Text('Upload Checklist'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text('Checklist submissions', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          StreamBuilder<List<ChecklistSubmission>>(
            stream: ChecklistSubmissionService().watchForMachine(machineId),
            builder: (context, snapshot) {
              final submissions = snapshot.data ?? [];
              if (!snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (submissions.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text('No digital checklists submitted yet.', style: TextStyle(color: Colors.grey)),
                );
              }
              return Column(
                children: submissions.map((s) {
                  return Card(
                    child: ListTile(
                      leading: Icon(
                        s.hasDefect ? Icons.warning_amber_rounded : Icons.check_circle_outline,
                        color: s.hasDefect ? AppTheme.defectRed : AppTheme.goodGreen,
                      ),
                      title: Text(
                          '${s.maintenanceDate.day}/${s.maintenanceDate.month}/${s.maintenanceDate.year} • by ${s.submittedByName}'),
                      subtitle: Text(s.reviewed ? 'Reviewed' : 'Awaiting review'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => SubmissionDetailScreen(submission: s)),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 24),
          const Text('Uploaded PDF records', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          StreamBuilder<List<MaintenanceRecord>>(
            stream: MaintenanceRecordService().watchForMachine(machineId),
            builder: (context, snapshot) {
              final records = snapshot.data ?? [];
              if (!snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (records.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text('No uploaded records yet.', style: TextStyle(color: Colors.grey)),
                );
              }
              return Column(
                children: records.map((r) {
                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.picture_as_pdf_outlined, color: Colors.redAccent),
                      title: Text(r.pdfName),
                      subtitle: Text(
                        '${r.maintenanceDate.day}/${r.maintenanceDate.month}/${r.maintenanceDate.year}'
                        '  •  by ${r.uploadedByName} (${r.uploadedByClockingCardId})'
                        '${r.remarks != null ? '\n${r.remarks}' : ''}',
                      ),
                      isThreeLine: r.remarks != null,
                      trailing: isAdmin
                          ? IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => MaintenanceRecordService().delete(r),
                            )
                          : const Icon(Icons.chevron_right),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
