import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/spare_part.dart';
import '../../services/app_session.dart';
import '../../services/spare_part_service.dart';

class SparePartsScreen extends StatelessWidget {
  const SparePartsScreen({super.key, required this.machineId});

  final String machineId;

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AppSession>().isAdmin;
    return Scaffold(
      appBar: AppBar(title: const Text('Spare Parts')),
      body: StreamBuilder<List<SparePart>>(
        stream: SparePartService().watchForMachine(machineId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final parts = snapshot.data!;
          if (parts.isEmpty) {
            return const Center(child: Text('No spare parts listed for this machine.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: parts.length,
            itemBuilder: (context, i) {
              final part = parts[i];
              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: SizedBox(
                    width: 56,
                    height: 56,
                    child: part.photoUrl != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: CachedNetworkImage(
                              imageUrl: part.photoUrl!,
                              fit: BoxFit.cover,
                              errorWidget: (_, __, ___) => const Icon(Icons.image_not_supported),
                            ),
                          )
                        : const Icon(Icons.settings_outlined, size: 40),
                  ),
                  title: Text(part.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    'Item ID: ${part.itemId}'
                    '${part.manufacturerRef != null ? '\nMfr ref: ${part.manufacturerRef}' : ''}',
                  ),
                  isThreeLine: part.manufacturerRef != null,
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              onPressed: () {
                // TODO: wire to admin spare-part add/edit flow.
              },
              icon: const Icon(Icons.add),
              label: const Text('Add part'),
            )
          : null,
    );
  }
}
