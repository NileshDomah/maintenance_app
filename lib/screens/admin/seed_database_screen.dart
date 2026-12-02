import 'package:flutter/material.dart';

import '../../demo/demo_data.dart';
import '../../models/checklist_template.dart';
import '../../models/manual_doc.dart';
import '../../models/spare_part.dart';
import '../../services/checklist_template_service.dart';
import '../../services/machine_service.dart';
import '../../services/manual_service.dart';
import '../../services/spare_part_service.dart';

/// One-time admin action: copies the sample machines/spare parts/manuals/
/// checklist templates (built from the real PM checklist PDFs provided)
/// into the shared Firestore/Storage project, so every signed-in user —
/// not just this device — sees the same data. Running it again creates
/// a second copy of everything, so it's meant to be run once.
class SeedDatabaseScreen extends StatefulWidget {
  const SeedDatabaseScreen({super.key});

  @override
  State<SeedDatabaseScreen> createState() => _SeedDatabaseScreenState();
}

class _SeedDatabaseScreenState extends State<SeedDatabaseScreen> {
  final List<String> _log = [];
  bool _running = false;
  bool _done = false;

  void _addLog(String line) {
    setState(() => _log.add(line));
  }

  Future<void> _seed() async {
    setState(() {
      _running = true;
      _done = false;
      _log.clear();
    });

    try {
      final machineService = MachineService();
      final sparePartService = SparePartService();
      final manualService = ManualService();
      final templateService = ChecklistTemplateService();

      // Old demo id ('m1'..'m7') -> real Firestore machine id.
      final idMap = <String, String>{};

      for (final m in demoMachines) {
        final created = await machineService.create(
          assetId: m.assetId,
          name: m.name,
          brand: m.brand,
          model: m.model,
          serialNumber: m.serialNumber,
          department: m.department,
          location: m.location,
          description: m.description,
        );
        idMap[m.id] = created.id;
        _addLog('Machine created: ${m.name} (${m.assetId})');
      }

      for (final p in demoSpareParts) {
        final realMachineId = idMap[p.machineId];
        if (realMachineId == null) continue;
        await sparePartService.create(SparePart(
          id: '',
          machineId: realMachineId,
          name: p.name,
          itemId: p.itemId,
          manufacturerRef: p.manufacturerRef,
          photoUrl: p.photoUrl,
        ));
        _addLog('Spare part created: ${p.name}');
      }

      for (final m in demoManuals) {
        final realMachineId = idMap[m.machineId];
        if (realMachineId == null) continue;
        await manualService.createPlaceholder(
          machineId: realMachineId,
          title: m.title,
          category: m.category,
        );
        _addLog('Manual entry created: ${m.title}');
      }

      for (final t in demoChecklistTemplates) {
        final realMachineId = idMap[t.machineId];
        if (realMachineId == null) continue;
        _addLog('Uploading checklist template: ${t.title} (${t.items.length} photos)...');
        await templateService.create(ChecklistTemplate(
          id: '',
          machineId: realMachineId,
          docNumber: t.docNumber,
          version: t.version,
          title: t.title,
          items: t.items,
          approved: t.approved,
          sourcePdfUrl: t.sourcePdfUrl,
        ));
        _addLog('Checklist template saved: ${t.title}');
      }

      _addLog('Done. ${demoMachines.length} machines, ${demoSpareParts.length} spare parts, '
          '${demoManuals.length} manuals, ${demoChecklistTemplates.length} checklist templates.');
      setState(() => _done = true);
    } catch (e) {
      _addLog('FAILED: $e');
    } finally {
      setState(() => _running = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Seed Database')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Copies the sample machines, spare parts, manuals and checklist '
              'templates (built from the PM checklist PDFs) into the shared '
              'database, so every signed-in user sees the same data. '
              'Run this once — running it again duplicates everything.',
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _running ? null : _seed,
              child: _running
                  ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                  : const Text('Seed Database'),
            ),
            if (_done)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text('Done — reopen Manage Machines to see it.',
                    style: TextStyle(color: Colors.green)),
              ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: _log.length,
                itemBuilder: (context, i) => Text(_log[i], style: const TextStyle(fontSize: 13)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
