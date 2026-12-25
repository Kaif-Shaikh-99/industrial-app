
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/user_model.dart';
import '../../auth/providers/auth_provider.dart';

class CustomerDashboard extends ConsumerWidget {
  final UserModel user;

  const CustomerDashboard({
    super.key,
    required this.user,
  });

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(authServiceProvider).logout();
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to log out. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Customer Dashboard'),
        actions: [
          IconButton(
            onPressed: () => _logout(context, ref),
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.account_circle,
              size: 70,
              color: Color(0xFFFF9800),
            ),
            const SizedBox(height: 16),
            Text(
              'Welcome, ${user.name}',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text('Email: ${user.email}'),
            const SizedBox(height: 8),
            const Text('Role: Customer'),
            const SizedBox(height: 24),
            const Card(
              child: ListTile(
                leading: Icon(Icons.shopping_bag_outlined),
                title: Text('Customer Dashboard'),
                subtitle: Text('Your customer account is ready.'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
