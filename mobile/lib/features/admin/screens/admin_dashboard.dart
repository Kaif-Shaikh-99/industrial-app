import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'customer_directory_screen.dart';
import '../../../models/user_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/admin_provider.dart';
import 'staff_directory_screen.dart';

class AdminDashboard extends ConsumerWidget {
  final UserModel user;

  const AdminDashboard({super.key, required this.user});

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(authServiceProvider).logout();
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to log out. Please try again.')),
      );
    }
  }

  Widget _statCard({
    required String title,
    required IconData icon,
    required AsyncValue<int> value,
    required WidgetRef ref,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 30, color: const Color(0xFFFF9800)),
            const SizedBox(height: 12),
            Text(title),
            const SizedBox(height: 8),
            value.when(
              data: (count) => Text(
                count.toString(),
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              loading: () => const SizedBox(
                height: 28,
                width: 28,
                child: CircularProgressIndicator(),
              ),
              error: (error, stack) => Row(
                children: [
                  const Expanded(child: Text('Unable to load')),
                  IconButton(
                    onPressed: () {
                      if (title == 'Active Customers') {
                        ref.invalidate(activeCustomerCountProvider);
                      } else {
                        ref.invalidate(activeStaffCountProvider);
                      }
                    },
                    icon: const Icon(Icons.refresh),
                    tooltip: 'Retry',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customerCount = ref.watch(activeCustomerCountProvider);
    final staffCount = ref.watch(activeStaffCountProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            onPressed: () {
              ref.invalidate(activeCustomerCountProvider);
              ref.invalidate(activeStaffCountProvider);
              ref.invalidate(allUsersProvider);
            },
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh dashboard',
          ),
          IconButton(
            onPressed: () => _logout(context, ref),
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(activeCustomerCountProvider);
          ref.invalidate(activeStaffCountProvider);
          ref.invalidate(allUsersProvider);
        },
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Icon(
              Icons.admin_panel_settings,
              size: 70,
              color: Color(0xFFFF9800),
            ),
            const SizedBox(height: 16),
            Text(
              'Welcome, ${user.name}',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('Email: ${user.email}'),
            const SizedBox(height: 8),
            const Text('Role: Administrator'),
            const SizedBox(height: 28),
            const Text(
              'User Statistics',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _statCard(
              title: 'Active Customers',
              icon: Icons.people,
              value: customerCount,
              ref: ref,
            ),
            _statCard(
              title: 'Active Warehouse Staff',
              icon: Icons.badge,
              value: staffCount,
              ref: ref,
            ),
            const SizedBox(height: 20),
            Card(
              child: ListTile(
                leading: const Icon(Icons.people),
                title: const Text('Customer Directory'),
                subtitle: const Text(
                  'View, search and manage customer accounts.',
                ),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CustomerDirectoryScreen(),
                    ),
                  );
                },
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.groups),
                title: const Text('Staff Directory'),
                subtitle: const Text('View and manage warehouse staff'),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const StaffDirectoryScreen(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
