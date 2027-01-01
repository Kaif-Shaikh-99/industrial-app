import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_functions/cloud_functions.dart';

import '../providers/admin_provider.dart';

class StaffOnboardingScreen extends ConsumerStatefulWidget {
  const StaffOnboardingScreen({super.key});

  @override
  ConsumerState<StaffOnboardingScreen> createState() =>
      _StaffOnboardingScreenState();
}

class _StaffOnboardingScreenState extends ConsumerState<StaffOnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _uidController = TextEditingController();
  final _nameController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _uidController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _onboardStaff() async {
    if (_isLoading || !_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await ref
          .read(profileServiceProvider)
          .onboardWarehouseStaff(
            uid: _uidController.text,
            name: _nameController.text,
          );

      if (!mounted) return;

      ref.invalidate(allUsersProvider);
      ref.invalidate(activeStaffCountProvider);
      ref.invalidate(activeCustomerCountProvider);

      Navigator.pop(context, true);
    } on FirebaseFunctionsException catch (e) {
      if (!mounted) return;

      String message;

      switch (e.code) {
        case 'unauthenticated':
          message = 'Please sign in again.';
          break;
        case 'permission-denied':
          message = 'You do not have permission to onboard staff.';
          break;
        case 'not-found':
          message = 'No Authentication account exists for this UID.';
          break;
        case 'already-exists':
          message = 'This user already has a profile.';
          break;
        case 'invalid-argument':
          message = 'Please enter a valid UID and name.';
          break;
        case 'failed-precondition':
          message = e.message ?? 'This account cannot be onboarded.';
          break;
        case 'unavailable':
          message = 'Unable to connect to the onboarding service.';
          break;
        default:
          message = 'Staff onboarding failed. Please try again.';
      }

      debugPrint('Onboarding error: ${e.code} - ${e.message}');

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } catch (e) {
      if (!mounted) return;

      debugPrint('Unexpected onboarding error: $e');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to onboard staff. Please try again.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Onboard Staff')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.person_add, size: 64, color: Color(0xFFFF9800)),
              const SizedBox(height: 24),
              const Text(
                'Onboard Warehouse Staff',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Text(
                'Enter the UID of an existing Firebase Authentication '
                'account to create its warehouse staff profile.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _uidController,
                enabled: !_isLoading,
                autocorrect: false,
                decoration: const InputDecoration(
                  labelText: 'Authentication UID',
                  prefixIcon: Icon(Icons.key),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Authentication UID is required.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                enabled: !_isLoading,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Staff Name',
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final name = value?.trim() ?? '';

                  if (name.length < 2 || name.length > 100) {
                    return 'Name must contain 2 to 100 characters.';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 24),
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Assigned Account Details',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 12),
                      Text('Role: Warehouse Staff'),
                      SizedBox(height: 8),
                      Text('Account Status: Active'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _onboardStaff,
                icon: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.person_add),
                label: Text(_isLoading ? 'Onboarding...' : 'Onboard Staff'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
