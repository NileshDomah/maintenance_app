import 'package:flutter/material.dart';

import '../../demo/demo_data.dart';
import '../../services/auth_service.dart';

/// Admin-only screen. Firestore rules (see firestore.rules) re-check that
/// the caller is an admin, so this screen is a convenience UI, not the
/// actual enforcement boundary.
class ManageUsersScreen extends StatefulWidget {
  const ManageUsersScreen({super.key});

  @override
  State<ManageUsersScreen> createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends State<ManageUsersScreen> {
  Future<void> _createAccount() async {
    final cardIdController = TextEditingController();
    final nameController = TextEditingController();
    final passwordController = TextEditingController();
    final recoveryEmailController = TextEditingController();
    UserRoleInput role = UserRoleInput.technician;

    final created = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('New account'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Full name'),
              ),
              TextField(
                controller: cardIdController,
                decoration: const InputDecoration(labelText: 'Clocking card ID'),
              ),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Temporary password'),
              ),
              TextField(
                controller: recoveryEmailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Recovery email (optional)',
                  helperText: 'Needed for this person to use "Forgot password" themselves.',
                ),
              ),
              const SizedBox(height: 12),
              SegmentedButton<UserRoleInput>(
                segments: const [
                  ButtonSegment(value: UserRoleInput.operator, label: Text('Operator')),
                  ButtonSegment(value: UserRoleInput.technician, label: Text('Technician')),
                  ButtonSegment(value: UserRoleInput.admin, label: Text('Admin')),
                ],
                selected: {role},
                onSelectionChanged: (s) => setDialogState(() => role = s.first),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Create')),
          ],
        ),
      ),
    );

    if (created != true || !mounted) return;
    if (cardIdController.text.trim().isEmpty || passwordController.text.isEmpty) return;

    if (kDemoMode) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Account creation needs a connected Firebase project (demo mode).'),
      ));
      return;
    }

    try {
      await AuthService().createAccount(
        clockingCardId: cardIdController.text.trim(),
        password: passwordController.text,
        name: nameController.text.trim(),
        role: role,
        recoveryEmail: recoveryEmailController.text.trim().isEmpty
            ? null
            : recoveryEmailController.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Account created.')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Could not create account: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Users')),
      body: const _UsersList(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createAccount,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('New account'),
      ),
    );
  }
}

class _UsersList extends StatelessWidget {
  const _UsersList();

  @override
  Widget build(BuildContext context) {
    // Listing all users requires a Firestore query; wired up once the
    // project's Firestore instance is configured (see AuthService).
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'User list will appear here once connected to Firestore.\n'
          'Use "New account" to create Admin or Technician accounts.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
