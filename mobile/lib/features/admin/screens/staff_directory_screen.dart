import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'staff_onboarding_screen.dart';
import '../../../models/user_model.dart';
import '../providers/admin_provider.dart';
import '../../../core/config/app_config.dart';
import 'package:flutter/foundation.dart';

class StaffDirectoryScreen extends ConsumerStatefulWidget {
  const StaffDirectoryScreen({super.key});

  @override
  ConsumerState<StaffDirectoryScreen> createState() =>
      _StaffDirectoryScreenState();
}

class _StaffDirectoryScreenState extends ConsumerState<StaffDirectoryScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  String _statusFilter = 'all';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<UserModel> _filterStaff(List<UserModel> users) {
    return users.where((user) {
      if (user.role != UserRole.warehouse) return false;

      final matchesSearch =
          user.name.toLowerCase().contains(_searchQuery) ||
          user.email.toLowerCase().contains(_searchQuery);

      final matchesStatus =
          _statusFilter == 'all' || user.accountStatus.name == _statusFilter;

      return matchesSearch && matchesStatus;
    }).toList();
  }

  Future<void> _changeStatus(UserModel staff) async {
    final newStatus = staff.accountStatus == AccountStatus.active
        ? AccountStatus.suspended
        : AccountStatus.active;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          newStatus == AccountStatus.active
              ? 'Activate Staff Account'
              : 'Suspend Staff Account',
        ),
        content: Text(
          'Are you sure you want to ${newStatus.name} '
          '${staff.name}\'s account?',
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
          .updateUserManagement(uid: staff.uid, accountStatus: newStatus);

      ref.invalidate(allUsersProvider);
      ref.invalidate(activeStaffCountProvider);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Staff account ${newStatus.name}.')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Unable to update account: $e')));
    }
  }

  void _showStaffDetails(UserModel staff) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(staff.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Email: ${staff.email}'),
            const SizedBox(height: 8),
            Text('Phone: ${staff.phone ?? 'Not provided'}'),
            const SizedBox(height: 8),
            Text('Contact: ${staff.contactInformation ?? 'Not provided'}'),
            const SizedBox(height: 8),
            const Text('Role: Warehouse Staff'),
            const SizedBox(height: 8),
            Text('Status: ${staff.accountStatus.name}'),
            const SizedBox(height: 8),
            Text(
              'Registered: '
              '${staff.registrationDate.toLocal().toString().split(' ').first}',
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

  Future<void> _openStaffOnboarding() async {
if (!kDebugMode || !AppConfig.useFirebaseEmulators) {      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Staff onboarding is currently available in '
            'local development mode only.',
          ),
        ),
      );
      return;
    }

    final success = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const StaffOnboardingScreen()),
    );

    if (!mounted || success != true) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Warehouse staff onboarded successfully.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final usersAsync = ref.watch(allUsersProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openStaffOnboarding,
        icon: const Icon(Icons.person_add),
        label: const Text('Onboard Staff'),
      ),
      appBar: AppBar(
        title: const Text('Staff Directory'),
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
              const Text('Unable to load staff.'),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () => ref.invalidate(allUsersProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (users) {
          final staffMembers = _filterStaff(users);

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        labelText: 'Search staff',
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
                child: staffMembers.isEmpty
                    ? const Center(child: Text('No staff members found.'))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: staffMembers.length,
                        itemBuilder: (context, index) {
                          final staff = staffMembers[index];

                          return Card(
                            child: ListTile(
                              leading: const CircleAvatar(
                                child: Icon(Icons.badge),
                              ),
                              title: Text(staff.name),
                              subtitle: Text(
                                '${staff.email}\n'
                                'Status: ${staff.accountStatus.name}',
                              ),
                              isThreeLine: true,
                              onTap: () => _showStaffDetails(staff),
                              trailing: PopupMenuButton<String>(
                                tooltip: 'Manage staff',
                                onSelected: (value) {
                                  if (value == 'details') {
                                    _showStaffDetails(staff);
                                  } else if (value == 'status') {
                                    _changeStatus(staff);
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
                                      staff.accountStatus ==
                                              AccountStatus.active
                                          ? 'Suspend account'
                                          : 'Activate account',
                                    ),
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
