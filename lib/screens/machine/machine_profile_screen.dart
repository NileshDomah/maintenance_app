import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../models/machine.dart';
import '../../services/machine_service.dart';
import '../../theme/app_theme.dart';

class MachineProfileScreen extends StatelessWidget {
  const MachineProfileScreen({super.key, required this.machineId});

  final String machineId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<Machine>(
        future: MachineService().getById(machineId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final machine = snapshot.data!;
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (machine.photoUrl != null)
                        machine.photoUrl!.startsWith('http')
                            ? CachedNetworkImage(
                                imageUrl: machine.photoUrl!,
                                fit: BoxFit.cover,
                                errorWidget: (_, __, ___) =>
                                    Container(color: Colors.grey.shade800),
                              )
                            : Image.asset(
                                machine.photoUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    Container(color: Colors.grey.shade800),
                              )
                      else
                        Container(color: Colors.grey.shade800),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.1),
                              Colors.black.withValues(alpha: 0.75),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 20,
                        right: 20,
                        bottom: 20,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(machine.name,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 26,
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            _InfoRow(label: 'Asset ID', value: machine.assetId),
                            _InfoRow(label: 'Brand', value: machine.brand),
                            _InfoRow(label: 'Model', value: machine.model),
                            _InfoRow(
                                label: 'Serial No.', value: machine.serialNumber),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _SectionTile(
                      icon: Icons.menu_book_outlined,
                      title: 'Manuals',
                      subtitle: 'Mechanical & electrical manuals',
                      onTap: () => Navigator.pushNamed(context, '/machine/manuals',
                          arguments: machine.id),
                    ),
                    _SectionTile(
                      icon: Icons.settings_suggest_outlined,
                      title: 'Spare Parts',
                      subtitle: 'Parts associated with this machine',
                      onTap: () => Navigator.pushNamed(
                          context, '/machine/spare-parts',
                          arguments: machine.id),
                    ),
                    _SectionTile(
                      icon: Icons.fact_check_outlined,
                      title: 'Preventive Maintenance',
                      subtitle: 'Scan checklist & view history',
                      onTap: () => Navigator.pushNamed(
                          context, '/machine/maintenance',
                          arguments: machine.id),
                    ),
                  ]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Text(
        '$label: $value',
        style: const TextStyle(color: Colors.white70, fontSize: 15),
      ),
    );
  }
}

class _SectionTile extends StatelessWidget {
  const _SectionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          radius: 26,
          backgroundColor: AppTheme.softBlue,
          child: Icon(icon, color: AppTheme.primaryBlue, size: 28),
        ),
        title: Text(title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
