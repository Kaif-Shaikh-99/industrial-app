import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/user_model.dart';
import '../providers/admin_provider.dart';

class CustomerDirectoryScreen extends ConsumerStatefulWidget {
  const CustomerDirectoryScreen({super.key});

  @override
  ConsumerState<CustomerDirectoryScreen> createState() =>
      _CustomerDirectoryScreenState();
}

class _CustomerDirectoryScreenState
    extends ConsumerState<CustomerDirectoryScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  String _statusFilter = 'all';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<UserModel> _filterCustomers(List<UserModel> users) {
    return users.where((user) {
      if (user.role != UserRole.customer) return false;

      final matchesSearch =
          user.name.toLowerCase().contains(_searchQuery) ||
          user.email.toLowerCase().contains(_searchQuery);

      final matchesStatus =
          _statusFilter == 'all' || user.accountStatus.name == _statusFilter;

      return matchesSearch && matchesStatus;
    }).toList();
  }

  Future<void> _changeStatus(UserModel user) async {
    final newStatus = user.accountStatus == AccountStatus.active
        ? AccountStatus.suspended
        : AccountStatus.active;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          newStatus == AccountStatus.active
              ? 'Activate Customer'
              : 'Suspend Customer',
        ),
        content: Text(
          'Are you sure you want to ${newStatus.name} ${user.name}\'s account?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await ref
          .read(profileServiceProvider)
          .updateUserManagement(uid: user.uid, accountStatus: newStatus);

      ref.invalidate(allUsersProvider);
      ref.invalidate(activeCustomerCountProvider);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Customer account ${newStatus.name}.')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Unable to update account: $e')));
    }
  }

  Future<void> _assignWarehouseRole(UserModel user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Assign Warehouse Staff Role'),
        content: Text(
          'Are you sure you want to assign ${user.name} the Warehouse Staff role?\n\n'
          'This account will be moved from the Customer Directory to the Staff Directory.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Assign Role'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await ref
          .read(profileServiceProvider)
          .updateUserManagement(uid: user.uid, role: UserRole.warehouse);

      ref.invalidate(allUsersProvider);
      ref.invalidate(activeCustomerCountProvider);
      ref.invalidate(activeStaffCountProvider);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${user.name} is now Warehouse Staff.')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to assign staff role: $e')),
      );
    }
  }

  void _showCustomerDetails(UserModel user) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(user.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Email: ${user.email}'),
            const SizedBox(height: 8),
            Text('Phone: ${user.phone ?? 'Not provided'}'),
            const SizedBox(height: 8),
            Text('Contact: ${user.contactInformation ?? 'Not provided'}'),
            const SizedBox(height: 8),
            Text('Status: ${user.accountStatus.name}'),
            const SizedBox(height: 8),
            Text(
              'Registered: ${user.registrationDate.toLocal().toString().split(' ').first}',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final usersAsync = ref.watch(allUsersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Customer Directory'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: () => ref.invalidate(allUsersProvider),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: usersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Unable to load customers.'),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () => ref.invalidate(allUsersProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (users) {
          final customers = _filterCustomers(users);

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        labelText: 'Search customers',
                        hintText: 'Name or email',
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value.trim().toLowerCase();
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _statusFilter,
                      decoration: const InputDecoration(
                        labelText: 'Filter by status',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'all',
                          child: Text('All statuses'),
                        ),
                        DropdownMenuItem(
                          value: 'active',
                          child: Text('Active'),
                        ),
                        DropdownMenuItem(
                          value: 'suspended',
                          child: Text('Suspended'),
                        ),
                        DropdownMenuItem(
                          value: 'disabled',
                          child: Text('Disabled'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _statusFilter = value);
                        }
                      },
                    ),
                  ],
                ),
              ),
              Expanded(
                child: customers.isEmpty
                    ? const Center(child: Text('No customers found.'))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: customers.length,
                        itemBuilder: (context, index) {
                          final customer = customers[index];

                          return Card(
                            child: ListTile(
                              leading: const CircleAvatar(
                                child: Icon(Icons.person),
                              ),
                              title: Text(customer.name),
                              subtitle: Text(
                                '${customer.email}\nStatus: ${customer.accountStatus.name}',
                              ),
                              isThreeLine: true,
                              onTap: () => _showCustomerDetails(customer),
                              trailing: PopupMenuButton<String>(
                                tooltip: 'Manage customer',
                                onSelected: (value) {
                                  if (value == 'status') {
                                    _changeStatus(customer);
                                  } else if (value == 'details') {
                                    _showCustomerDetails(customer);
                                  } else if (value == 'warehouse') {
                                    _assignWarehouseRole(customer);
                                  }
                                },
                                itemBuilder: (context) => [
                                  const PopupMenuItem(
                                    value: 'details',
                                    child: Text('View details'),
                                  ),
                                  PopupMenuItem(
                                    value: 'status',
                                    child: Text(
                                      customer.accountStatus ==
                                              AccountStatus.active
                                          ? 'Suspend account'
                                          : 'Activate account',
                                    ),
                                  ),
                                  const PopupMenuItem(
                                    value: 'warehouse',
                                    child: Text('Assign Warehouse Staff Role'),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
