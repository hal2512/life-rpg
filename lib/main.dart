import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'firebase_options.dart';
import 'providers.dart';
import 'screens/class_selection_screen.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const ProviderScope(child: LifeRpgApp()));
}

class LifeRpgApp extends StatelessWidget {
  const LifeRpgApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Life RPG',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider);

    return auth.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) =>
          Scaffold(body: Center(child: Text('Auth error: $e'))),
      data: (user) {
        if (user == null) return const LoginScreen();

        // Signed in — ensure profile + seeded data exist
        final init = ref.watch(initProvider);
        return init.when(
          loading: () => const Scaffold(
              body: Center(child: CircularProgressIndicator())),
          error: (e, _) =>
              Scaffold(body: Center(child: Text('Setup error: $e'))),
          data: (_) {
            // Check if the user has chosen a class yet
            final profile = ref.watch(profileProvider).valueOrNull;

            if (profile == null) {
              // Profile doc not yet propagated from Firestore; wait
              return const Scaffold(
                  body: Center(child: CircularProgressIndicator()));
            }

            if (!profile.hasClass) {
              return const ClassSelectionScreen();
            }

            return const HomeShell();
          },
        );
      },
    );
  }
}
