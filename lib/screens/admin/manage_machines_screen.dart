import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../models/machine.dart';
import '../../services/machine_service.dart';
import 'machine_qr_screen.dart';

class ManageMachinesScreen extends StatefulWidget {
  const ManageMachinesScreen({super.key});

  @override
  State<ManageMachinesScreen> createState() => _ManageMachinesScreenState();
}

class _ManageMachinesScreenState extends State<ManageMachinesScreen> {
  // In demo mode, MachineService.watchAll() returns a one-shot stream (no
  // real backend to push live updates from), so each mutation here forces
  // a rebuild to re-subscribe and pick up the change. A harmless no-op
  // extra rebuild when a real Firestore project is connected instead,
  // since its snapshots already update live on their own.
  Future<Map<String, String>?> _machineFormDialog(BuildContext context, {Machine? existing}) {
    final assetIdController = TextEditingController(text: existing?.assetId);
    final nameController = TextEditingController(text: existing?.name);
    final brandController = TextEditingController(text: existing?.brand);
    final modelController = TextEditingController(text: existing?.model);
    final serialController = TextEditingController(text: existing?.serialNumber);
    final departmentController = TextEditingController(text: existing?.department);
    final locationController = TextEditingController(text: existing?.location);
    final descriptionController = TextEditingController(text: existing?.description);

    return showDialog<Map<String, String>>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'New machine' : 'Edit machine'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Name')),
              TextField(controller: assetIdController, decoration: const InputDecoration(labelText: 'Asset ID')),
              TextField(controller: brandController, decoration: const InputDecoration(labelText: 'Brand')),
              TextField(controller: modelController, decoration: const InputDecoration(labelText: 'Model')),
              TextField(controller: serialController, decoration: const InputDecoration(labelText: 'Serial number')),
              TextField(controller: departmentController, decoration: const InputDecoration(labelText: 'Department')),
              TextField(controller: locationController, decoration: const InputDecoration(labelText: 'Location')),
              TextField(
                controller: descriptionController,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (assetIdController.text.trim().isEmpty || nameController.text.trim().isEmpty) return;
              Navigator.pop(ctx, {
                'assetId': assetIdController.text.trim(),
                'name': nameController.text.trim(),
                'brand': brandController.text.trim(),
                'model': modelController.text.trim(),
                'serialNumber': serialController.text.trim(),
                'department': departmentController.text.trim(),
                'location': locationController.text.trim(),
                'description': descriptionController.text.trim(),
              });
            },
            child: Text(existing == null ? 'Create' : 'Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _createMachine(BuildContext context) async {
    final values = await _machineFormDialog(context);
    if (values == null) return;
    await MachineService().create(
      assetId: values['assetId']!,
      name: values['name']!,
      brand: values['brand']!,
      model: values['model']!,
      serialNumber: values['serialNumber']!,
    );
    if (mounted) setState(() {});
  }

  Future<void> _editMachine(BuildContext context, Machine machine) async {
    final values = await _machineFormDialog(context, existing: machine);
    if (values == null) return;
    await MachineService().update(Machine(
      id: machine.id,
      assetId: values['assetId']!,
      name: values['name']!,
      brand: values['brand']!,
      model: values['model']!,
      serialNumber: values['serialNumber']!,
      department: values['department']!,
      location: values['location']!,
      description: values['description']!,
      photoUrl: machine.photoUrl,
      qrCodeData: machine.qrCodeData,
    ));
    if (mounted) setState(() {});
  }

  Future<void> _deleteMachine(BuildContext context, Machine machine) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete machine?'),
        content: Text(
          'This permanently deletes "${machine.name}" (${machine.assetId}) and its QR code link. '
          'This cannot be undone. Manuals, spare parts and maintenance records already linked to it are not deleted automatically.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await MachineService().delete(machine.id);
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Machines')),
      body: StreamBuilder<List<Machine>>(
        stream: MachineService().watchAll(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final machines = snapshot.data!;
          if (machines.isEmpty) {
            return const Center(child: Text('No machines yet. Add one to get started.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: machines.length,
            itemBuilder: (context, i) {
              final m = machines[i];
              return Card(
                child: ListTile(
                  leading: QrImageView(data: m.qrCodeData, size: 48),
                  title: Text(m.name),
                  subtitle: Text('Asset ID: ${m.assetId}'),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      switch (value) {
                        case 'qr':
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => MachineQrScreen(machine: m)),
                          );
                        case 'edit':
                          _editMachine(context, m);
                        case 'delete':
                          _deleteMachine(context, m);
                      }
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: 'qr', child: Text('View / download QR code')),
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(value: 'delete', child: Text('Delete')),
                    ],
                  ),
                  onTap: () => Navigator.pushNamed(context, '/machine', arguments: m.id),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createMachine(context),
        icon: const Icon(Icons.add),
        label: const Text('New machine'),
      ),
    );
  }
}
