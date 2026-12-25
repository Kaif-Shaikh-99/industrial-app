
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/providers/auth_provider.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/admin/screens/admin_dashboard.dart';
import '../../features/customer/screens/customer_dashboard.dart';
import '../../features/warehouse/screens/warehouse_dashboard.dart';
import '../../models/user_model.dart';

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return authState.when(
      loading: () => const _LoadingScreen(),
      error: (error, stackTrace) => const _MessageScreen(
        title: 'Authentication Error',
        message: 'Unable to verify your login session. Please try again.',
      ),
      data: (firebaseUser) {
        if (firebaseUser == null) {
          return const LoginScreen();
        }

        final profileState = ref.watch(
          userProfileProvider(firebaseUser.uid),
        );

        return profileState.when(
          loading: () => const _LoadingScreen(),
          error: (error, stackTrace) => _MessageScreen(
            title: 'Profile Error',
            message: 'Unable to load your account. Check your connection.',
            onRetry: () {
              ref.invalidate(userProfileProvider(firebaseUser.uid));
            },
          ),
          data: (user) {
            if (user == null) {
              return _MessageScreen(
                title: 'Profile Not Found',
                message:
                    'Your account profile could not be found. '
                    'Please contact the administrator.',
                onRetry: () {
                  ref.invalidate(userProfileProvider(firebaseUser.uid));
                },
              );
            }

            if (user.uid != firebaseUser.uid ||
                user.accountStatus != AccountStatus.active) {
              return _MessageScreen(
                title: 'Account Unavailable',
                message:
                    'Your account is disabled or could not be verified. '
                    'Please contact the administrator.',
                onLogout: () async {
                  await ref.read(authServiceProvider).logout();
                },
              );
            }

            switch (user.role) {
              case UserRole.admin:
                return AdminDashboard(user: user);

              case UserRole.customer:
                return CustomerDashboard(user: user);

              case UserRole.warehouse:
                return WarehouseDashboard(user: user);
            }
          },
        );
      },
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(
          color: Color(0xFFFF9800),
        ),
      ),
    );
  }
}

class _MessageScreen extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback? onRetry;
  final VoidCallback? onLogout;

  const _MessageScreen({
    required this.title,
    required this.message,
    this.onRetry,
    this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.info_outline,
                size: 60,
                color: Color(0xFFFF9800),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              if (onRetry != null)
                ElevatedButton(
                  onPressed: onRetry,
                  child: const Text('Retry'),
                ),
              if (onLogout != null)
                ElevatedButton(
                  onPressed: onLogout,
                  child: const Text('Logout'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
