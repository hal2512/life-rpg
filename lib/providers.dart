import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models/models.dart';
import 'services/firestore_service.dart';

final authStateProvider = StreamProvider<User?>(
    (ref) => FirebaseAuth.instance.authStateChanges());

final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) throw StateError('Not signed in');
  return FirestoreService(user.uid);
});

final initProvider = FutureProvider<void>((ref) async {
  await ref.watch(firestoreServiceProvider).ensureInitialized();
});

final profileProvider = StreamProvider<Profile>(
    (ref) => ref.watch(firestoreServiceProvider).profileStream());

final questsProvider = StreamProvider<List<Quest>>(
    (ref) => ref.watch(firestoreServiceProvider).questsStream());

final rewardsProvider = StreamProvider<List<Reward>>(
    (ref) => ref.watch(firestoreServiceProvider).rewardsStream());

final logProvider = StreamProvider<List<LogEntry>>(
    (ref) => ref.watch(firestoreServiceProvider).logStream());

final classesProvider = StreamProvider<List<CharacterClassData>>(
    (ref) => ref.watch(firestoreServiceProvider).classesStream());

/// Resolves the full class data for the currently selected class.
final selectedClassDataProvider =
    StreamProvider<CharacterClassData?>((ref) async* {
  final classesAsync = ref.watch(classesProvider);
  final profileAsync = ref.watch(profileProvider);

  final classes = classesAsync.valueOrNull ?? [];
  final profile = profileAsync.valueOrNull;

  if (profile == null || !profile.hasClass) {
    yield null;
    return;
  }
  yield classes.where((c) => c.id == profile.selectedClass).firstOrNull;
});
