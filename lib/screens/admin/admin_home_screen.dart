import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'manage_machines_screen.dart';
import 'manage_users_screen.dart';
import 'review_dashboard_screen.dart';
import 'seed_database_screen.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _AdminTile(
            icon: Icons.fact_check_outlined,
            title: 'Review Dashboard',
            subtitle: 'Inspections awaiting review, defects, reviewed history',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ReviewDashboardScreen()),
            ),
          ),
          _AdminTile(
            icon: Icons.precision_manufacturing_outlined,
            title: 'Manage Machines',
            subtitle: 'Machines, photos, manuals, spare parts, QR codes',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ManageMachinesScreen()),
            ),
          ),
          _AdminTile(
            icon: Icons.people_outline,
            title: 'Manage Users',
            subtitle: 'Create and manage Admin / Technician / Operator accounts',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ManageUsersScreen()),
            ),
          ),
          _AdminTile(
            icon: Icons.cloud_upload_outlined,
            title: 'Seed Database',
            subtitle: 'One-time: copy sample machines/checklists into the shared database',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SeedDatabaseScreen()),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminTile extends StatelessWidget {
  const _AdminTile({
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
        leading: Icon(icon, size: 32, color: AppTheme.primaryBlue),
        title: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
