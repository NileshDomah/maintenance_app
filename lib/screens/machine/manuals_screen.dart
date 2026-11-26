import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/manual_doc.dart';
import '../../services/manual_service.dart';
import '../../services/app_session.dart';

class ManualsScreen extends StatelessWidget {
  const ManualsScreen({super.key, required this.machineId});

  final String machineId;

  Future<void> _open(BuildContext context, ManualDoc manual) async {
    final uri = Uri.parse(manual.fileUrl);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open this manual.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AppSession>().isAdmin;
    return Scaffold(
      appBar: AppBar(title: const Text('Manuals')),
      body: StreamBuilder<List<ManualDoc>>(
        stream: ManualService().watchForMachine(machineId),
        builder: (context, snapshot) {
          final manuals = snapshot.data ?? [];
          final mechanical =
              manuals.where((m) => m.category == ManualCategory.mechanical).toList();
          final electrical =
              manuals.where((m) => m.category == ManualCategory.electrical).toList();

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (manuals.isEmpty) {
            return const Center(child: Text('No manuals uploaded yet.'));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _CategorySection(
                  title: 'Mechanical', manuals: mechanical, onOpen: (m) => _open(context, m)),
              const SizedBox(height: 16),
              _CategorySection(
                  title: 'Electrical', manuals: electrical, onOpen: (m) => _open(context, m)),
            ],
          );
        },
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              onPressed: () {
                // TODO: wire to admin manual upload flow.
              },
              icon: const Icon(Icons.upload_file),
              label: const Text('Add manual'),
            )
          : null,
    );
  }
}

class _CategorySection extends StatelessWidget {
  const _CategorySection({
    required this.title,
    required this.manuals,
    required this.onOpen,
  });

  final String title;
  final List<ManualDoc> manuals;
  final void Function(ManualDoc) onOpen;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        if (manuals.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('None uploaded.', style: TextStyle(color: Colors.grey)),
          )
        else
          ...manuals.map((m) => Card(
                child: ListTile(
                  leading: const Icon(Icons.picture_as_pdf_outlined, color: Colors.redAccent),
                  title: Text(m.title),
                  trailing: const Icon(Icons.open_in_new),
                  onTap: () => onOpen(m),
                ),
              )),
      ],
    );
  }
}
