import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app/app.dart';
import 'core/offline/account_data_reset.dart';
import 'core/providers/core_providers.dart';
import 'features/auth/presentation/providers/auth_providers.dart';
import 'features/home/presentation/screens/today_dashboard_screen.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const _BootstrapSyncWrapper(
        child: TopperHubApp(),
      ),
    ),
  );
}

class _BootstrapSyncWrapper extends ConsumerStatefulWidget {
  const _BootstrapSyncWrapper({required this.child});

  final Widget child;

  @override
  ConsumerState<_BootstrapSyncWrapper> createState() =>
      _BootstrapSyncWrapperState();
}

class _BootstrapSyncWrapperState extends ConsumerState<_BootstrapSyncWrapper> {
  String? _lastHandledUid;

  @override
  Widget build(BuildContext context) {
    ref.listen(authStateChangesProvider, (_, next) {
      final user = next.valueOrNull;
      final uid = user?.uid;

      if (_lastHandledUid == uid && uid != null) return;
      _lastHandledUid = uid;

      Future.microtask(() async {
        final database = ref.read(appDatabaseProvider);
        final prefs = ref.read(sharedPreferencesProvider);
        final resetService = AccountDataResetService(
          database: database,
          prefs: prefs,
        );

        await resetService.handleAuthUserChanged(uid);
        ref.invalidate(todayDashboardProvider);

        if (uid != null) {
          try {
            await ref.read(syncEngineProvider).syncNow();
            ref.invalidate(todayDashboardProvider);
          } catch (e, st) {
            debugPrint('Initial Firestore sync failed: $e\n$st');
          }
        }
      });
    });

    return widget.child;
  }
}