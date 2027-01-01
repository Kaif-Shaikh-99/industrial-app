import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:mobile/core/routing/auth_gate.dart';
import 'package:mobile/features/auth/providers/auth_provider.dart';
import 'package:mobile/features/auth/screens/login_screen.dart';

void main() {
  group('Authentication widget tests', () {
    testWidgets('Unauthenticated user sees login screen', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authStateProvider.overrideWith((ref) => Stream<User?>.value(null)),
          ],
          child: const MaterialApp(home: AuthGate()),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Authentication error displays error screen', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authStateProvider.overrideWith(
              (ref) =>
                  Stream<User?>.error(Exception('Test authentication error')),
            ),
          ],
          child: const MaterialApp(home: AuthGate()),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Authentication Error'), findsOneWidget);

      expect(
        find.text('Unable to verify your login session. Please try again.'),
        findsOneWidget,
      );
    });
  });
}
