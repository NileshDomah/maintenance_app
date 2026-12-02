import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/app_session.dart';
import '../../services/machine_service.dart';
import '../../widgets/app_shell.dart';
import '../admin/review_dashboard_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<void> _searchByAssetId(BuildContext context) async {
    final controller = TextEditingController();
    final assetId = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Search by asset ID'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(hintText: 'e.g. KNIT-014'),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, controller.text),
              child: const Text('Search')),
        ],
      ),
    );
    if (assetId == null || assetId.trim().isEmpty || !context.mounted) return;

    final machine = await MachineService().getByAssetId(assetId.trim());
    if (!context.mounted) return;
    if (machine == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No machine found with asset ID "$assetId".')),
      );
      return;
    }
    Navigator.pushNamed(context, '/machine', arguments: machine.id);
  }

  Future<void> _onDestinationSelected(int index) async {
    if (index == 0) return;
    // "Reviews" is a full-screen push, not a persistent tab body, so the
    // shell's selection always snaps back to Home once it returns.
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ReviewDashboardScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<AppSession>();
    final user = session.currentUser;

    return AppShell(
      titleWidget: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset('assets/branding/rtknits_logo.png', height: 28),
          const SizedBox(width: 10),
          const Text('MachineCare'),
        ],
      ),
      actions: [
        if (session.isAdmin)
          IconButton(
            icon: const Icon(Icons.admin_panel_settings_outlined),
            tooltip: 'Admin area',
            onPressed: () => Navigator.pushNamed(context, '/admin'),
          ),
        IconButton(
          icon: const Icon(Icons.logout),
          tooltip: 'Log out',
          onPressed: () => session.signOut(),
        ),
      ],
      destinations: [
        const AppShellDestination(icon: Icons.home_outlined, selectedIcon: Icons.home, label: 'Home'),
        if (session.isAdmin)
          const AppShellDestination(
              icon: Icons.fact_check_outlined, selectedIcon: Icons.fact_check, label: 'Reviews'),
      ],
      selectedIndex: 0,
      onDestinationSelected: _onDestinationSelected,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (user != null)
                Text('Hi, ${user.name}',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
              const SizedBox(height: 32),
              Expanded(
                child: Center(
                  child: FilledButton.icon(
                    onPressed: () => Navigator.pushNamed(context, '/scan'),
                    icon: const Icon(Icons.qr_code_scanner, size: 32),
                    label: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text('Scan Machine QR Code',
                          style: TextStyle(fontSize: 22)),
                    ),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(140),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => _searchByAssetId(context),
                icon: const Icon(Icons.search),
                label: const Text('Search by Asset ID'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
