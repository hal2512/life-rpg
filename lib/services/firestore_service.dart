import 'package:cloud_firestore/cloud_firestore.dart';

import '../game/leveling.dart';
import '../models/models.dart';

class CompletionResult {
  final int xpAwarded;
  final int pointsAwarded;
  final double multiplier;
  final bool classBonusApplied;
  const CompletionResult(this.xpAwarded, this.pointsAwarded, this.multiplier,
      {this.classBonusApplied = false});
}

class QuestBlockedException implements Exception {
  final String message;
  QuestBlockedException(this.message);
}

class NotEnoughPointsException implements Exception {
  final int missing;
  NotEnoughPointsException(this.missing);
}

class FirestoreService {
  final String uid;
  final FirebaseFirestore _db;

  FirestoreService(this.uid, [FirebaseFirestore? db])
      : _db = db ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> get _userRef =>
      _db.collection('users').doc(uid);
  CollectionReference<Map<String, dynamic>> get _quests =>
      _userRef.collection('quests');
  CollectionReference<Map<String, dynamic>> get _rewards =>
      _userRef.collection('rewards');
  CollectionReference<Map<String, dynamic>> get _log =>
      _userRef.collection('log');

  // /classes is a top-level collection shared across all users.
  // It holds the two class definitions (HAL, YKKO) that are seeded once.
  CollectionReference<Map<String, dynamic>> get _classes =>
      _db.collection('classes');

  // ─────────────── Streams ───────────────

  Stream<Profile> profileStream() => _userRef
      .snapshots()
      .map((doc) => doc.exists ? Profile.fromDoc(doc) : Profile.empty());

  Stream<List<Quest>> questsStream() => _quests
      .where('archived', isEqualTo: false)
      .snapshots()
      .map((s) => s.docs.map(Quest.fromDoc).toList()
        ..sort((a, b) => a.type.index.compareTo(b.type.index)));

  Stream<List<Reward>> rewardsStream() => _rewards
      .where('archived', isEqualTo: false)
      .snapshots()
      .map((s) => s.docs.map(Reward.fromDoc).toList()
        ..sort((a, b) => a.cost.compareTo(b.cost)));

  Stream<List<LogEntry>> logStream({int limit = 100}) => _log
      .orderBy('ts', descending: true)
      .limit(limit)
      .snapshots()
      .map((s) => s.docs.map(LogEntry.fromDoc).toList());

  Stream<List<CharacterClassData>> classesStream() => _classes
      .snapshots()
      .map((s) => s.docs.map(CharacterClassData.fromDoc).toList());

  // ─────────────── Class selection ───────────────

  Future<void> saveClass(String classId) async {
    await _userRef.set({'selectedClass': classId}, SetOptions(merge: true));
  }

  // ─────────────── Quest completion ───────────────

  Future<int> _completionsToday(String questId) async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    try {
      final agg = await _log
          .where('refId', isEqualTo: questId)
          .where('ts', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .count()
          .get();
      return agg.count ?? 0;
    } catch (_) {
      // Offline: skip diminishing-returns check rather than blocking
      return 0;
    }
  }

  Future<CharacterClassData?> _loadClass(String? classId) async {
    if (classId == null || classId.isEmpty) return null;
    final doc = await _classes.doc(classId).get();
    if (!doc.exists) return null;
    return CharacterClassData.fromDoc(doc);
  }

  Future<CompletionResult> completeQuest(Quest q,
      {String? selectedClass}) async {
    final n = await _completionsToday(q.id);
    final diminish = diminishingMultiplier(n);
    if (diminish == 0) {
      throw QuestBlockedException(
          'Completed ${n}x today — no more XP until tomorrow.');
    }

    // Class bonus: applies to XP only (not points), on the matching stat
    double classMult = 1.0;
    bool bonusApplied = false;
    if (selectedClass != null) {
      final classData = await _loadClass(selectedClass);
      if (classData != null && classData.bonusStat == q.stat) {
        classMult = classData.bonusMultiplier;
        bonusApplied = true;
      }
    }

    final xp = (q.xp * diminish * classMult).round();
    final pts = (q.points * diminish).round();

    final batch = _db.batch();
    batch.set(
      _userRef,
      {
        'points': FieldValue.increment(pts),
        'xp': {q.stat.name: FieldValue.increment(xp)},
      },
      SetOptions(merge: true),
    );
    batch.set(_log.doc(), {
      'title': q.title,
      'kind': 'earn',
      'points': pts,
      'xp': xp,
      'stat': q.stat.name,
      'refId': q.id,
      'ts': FieldValue.serverTimestamp(),
    });
    await batch.commit();
    return CompletionResult(xp, pts, diminish, classBonusApplied: bonusApplied);
  }

  Future<CompletionResult> logIncome(double amountEur) async {
    final units = (amountEur / 10).floor();
    final batch = _db.batch();
    batch.set(
      _userRef,
      {
        'points': FieldValue.increment(units),
        'xp': {Stat.wealth.name: FieldValue.increment(units)},
      },
      SetOptions(merge: true),
    );
    batch.set(_log.doc(), {
      'title': 'Income: ${amountEur.toStringAsFixed(2)} EUR',
      'kind': 'earn',
      'points': units,
      'xp': units,
      'stat': Stat.wealth.name,
      'refId': null,
      'ts': FieldValue.serverTimestamp(),
    });
    await batch.commit();
    return CompletionResult(units, units, 1.0);
  }

  Future<void> spendReward(Reward r) async {
    await _db.runTransaction((tx) async {
      final snap = await tx.get(_userRef);
      final points = ((snap.data()?['points']) as num?)?.toInt() ?? 0;
      if (points < r.cost) {
        throw NotEnoughPointsException(r.cost - points);
      }
      tx.set(_userRef, {'points': FieldValue.increment(-r.cost)},
          SetOptions(merge: true));
      tx.set(_log.doc(), {
        'title': r.title,
        'kind': 'spend',
        'points': -r.cost,
        'xp': 0,
        'stat': null,
        'refId': r.id,
        'ts': FieldValue.serverTimestamp(),
      });
    });
  }

  // ─────────────── CRUD ───────────────

  Future<void> addQuest(Quest q) => _quests.add(q.toMap());
  Future<void> updateQuest(Quest q) => _quests.doc(q.id).set(q.toMap());
  Future<void> archiveQuest(String id) =>
      _quests.doc(id).update({'archived': true});

  Future<void> addReward(Reward r) => _rewards.add(r.toMap());
  Future<void> updateReward(Reward r) => _rewards.doc(r.id).set(r.toMap());
  Future<void> archiveReward(String id) =>
      _rewards.doc(id).update({'archived': true});

  // ─────────────── First-run setup ───────────────

  Future<void> ensureInitialized() async {
    // Seed global classes collection once (checked by doc existence)
    await _seedClassesIfNeeded();

    // Create user profile doc if missing
    final profile = await _userRef.get();
    if (!profile.exists) {
      await _userRef.set({
        'points': 0,
        'xp': {for (final s in Stat.values) s.name: 0},
        'selectedClass': null,
      });
    }

    // Seed default quests/rewards if this user has none yet
    final existing = await _quests.limit(1).get();
    if (existing.docs.isEmpty) {
      await _seedUserData();
    }
  }

  Future<void> _seedClassesIfNeeded() async {
    final halDoc = await _classes.doc('hal').get();
    if (!halDoc.exists) {
      final batch = _db.batch();
      batch.set(_classes.doc('hal'), {
        'name': 'HAL',
        'description':
            'A brilliant AI scientist driven by intellect and ambition. '
                'HAL earns bonus XP on all Career quests — because for him, '
                'knowledge and opportunity are one and the same.',
        'type': CharacterType.hal.name,
        'bonusStat': Stat.career.name,
        'bonusMultiplier': 1.1,
      });
      batch.set(_classes.doc('ykko'), {
        'name': 'YKKO',
        'description':
            'A dedicated doctor who believes a sharp mind lives in a healthy body. '
                'YKKO earns bonus XP on all Body quests — because discipline '
                'and recovery are the foundation of everything else.',
        'type': CharacterType.ykko.name,
        'bonusStat': Stat.body.name,
        'bonusMultiplier': 1.1,
      });
      await batch.commit();
    }
  }

  Future<void> _seedUserData() async {
    final batch = _db.batch();

    void quest(String title, Stat stat, QuestType type, int xp, int pts) {
      batch.set(_quests.doc(), {
        'title': title,
        'stat': stat.name,
        'type': type.name,
        'xp': xp,
        'points': pts,
        'archived': false,
      });
    }

    void reward(String title, int cost) {
      batch.set(_rewards.doc(), {
        'title': title,
        'cost': cost,
        'archived': false,
      });
    }

    // Dailies
    quest('30 min study (any field)', Stat.intellect, QuestType.daily, 10, 10);
    quest('30 min German practice', Stat.intellect, QuestType.daily, 10, 10);
    quest('Read 25 pages', Stat.intellect, QuestType.daily, 10, 10);
    quest('Meditate', Stat.body, QuestType.daily, 5, 5);
    quest('Workout', Stat.body, QuestType.daily, 10, 10);
    quest('Sleep before 24:00', Stat.body, QuestType.daily, 5, 5);

    // Weeklies
    quest('Send 1 application', Stat.career, QuestType.weekly, 30, 30);
    quest('Finish uni assignment', Stat.intellect, QuestType.weekly, 20, 20);
    quest('Business study session', Stat.wealth, QuestType.weekly, 15, 15);

    // One-offs / milestones
    quest('Finish a book', Stat.intellect, QuestType.oneoff, 100, 30);
    quest('Get internship', Stat.career, QuestType.milestone, 500, 200);
    quest('Get working student position', Stat.career, QuestType.milestone, 400, 150);
    quest('Reach 15.000 EUR earned', Stat.wealth, QuestType.milestone, 500, 200);
    quest('Meet my family', Stat.body, QuestType.milestone, 100, 100);

    // Income
    quest('Log income (EUR)', Stat.wealth, QuestType.income, 0, 0);

    // Rewards
    reward('Webtoon episode', 5);
    reward('Coffee / tea', 5);
    reward('Anime episode (~25 min)', 10);
    reward('30 min social media / YouTube', 10);
    reward('Spend 10 EUR on wants', 10);
    reward('Series episode (~1 hr)', 15);
    reward('1 hr gaming', 20);
    reward('Treat meal / eating out', 25);
    reward('Movie', 30);
    reward('Lazy day pass (streak protected)', 100);

    await batch.commit();
  }
}
