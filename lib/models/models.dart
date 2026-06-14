import 'package:cloud_firestore/cloud_firestore.dart';

// ─────────────────────────────────────────────
// Stats
// ─────────────────────────────────────────────

enum Stat { intellect, career, wealth, body }

extension StatX on Stat {
  String get label => switch (this) {
        Stat.intellect => 'INT',
        Stat.career => 'CAREER',
        Stat.wealth => 'WEALTH',
        Stat.body => 'BODY',
      };

  /// CAREER and WEALTH are the main life pillars.
  /// INT and BODY are sub-stats that feed into overall growth.
  bool get isPrimary => this == Stat.career || this == Stat.wealth;
}

Stat statFromName(String? name) =>
    Stat.values.where((s) => s.name == name).firstOrNull ?? Stat.intellect;

// ─────────────────────────────────────────────
// Character Classes (stored in /classes/{id} in Firestore)
// ─────────────────────────────────────────────

enum CharacterType { hal, ykko }

class CharacterClassData {
  final String id;
  final String name;
  final String description;
  final CharacterType type;
  final Stat bonusStat;
  final double bonusMultiplier; // e.g. 1.1 = 10% bonus XP for bonusStat

  const CharacterClassData({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.bonusStat,
    required this.bonusMultiplier,
  });

  factory CharacterClassData.fromDoc(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return CharacterClassData(
      id: doc.id,
      name: (d['name'] as String?) ?? doc.id,
      description: (d['description'] as String?) ?? '',
      type: CharacterType.values
              .where((t) => t.name == (d['type'] as String?))
              .firstOrNull ??
          CharacterType.hal,
      bonusStat: statFromName(d['bonusStat'] as String?),
      bonusMultiplier: ((d['bonusMultiplier'] as num?) ?? 1.0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'description': description,
        'type': type.name,
        'bonusStat': bonusStat.name,
        'bonusMultiplier': bonusMultiplier,
      };
}

// ─────────────────────────────────────────────
// Quest
// ─────────────────────────────────────────────

enum QuestType { daily, weekly, oneoff, milestone, income }

extension QuestTypeX on QuestType {
  String get label => switch (this) {
        QuestType.daily => 'Daily',
        QuestType.weekly => 'Weekly',
        QuestType.oneoff => 'One-off',
        QuestType.milestone => 'Milestone',
        QuestType.income => 'Income',
      };
}

QuestType questTypeFromName(String? name) =>
    QuestType.values.where((t) => t.name == name).firstOrNull ??
    QuestType.oneoff;

class Quest {
  final String id;
  final String title;
  final Stat stat;
  final QuestType type;
  final int xp;
  final int points;
  final bool archived;

  const Quest({
    required this.id,
    required this.title,
    required this.stat,
    required this.type,
    required this.xp,
    required this.points,
    this.archived = false,
  });

  factory Quest.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Quest(
      id: doc.id,
      title: (d['title'] as String?) ?? '',
      stat: statFromName(d['stat'] as String?),
      type: questTypeFromName(d['type'] as String?),
      xp: (d['xp'] as num?)?.toInt() ?? 0,
      points: (d['points'] as num?)?.toInt() ?? 0,
      archived: (d['archived'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'stat': stat.name,
        'type': type.name,
        'xp': xp,
        'points': points,
        'archived': archived,
      };
}

// ─────────────────────────────────────────────
// Reward
// ─────────────────────────────────────────────

class Reward {
  final String id;
  final String title;
  final int cost;
  final bool archived;

  const Reward({
    required this.id,
    required this.title,
    required this.cost,
    this.archived = false,
  });

  factory Reward.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Reward(
      id: doc.id,
      title: (d['title'] as String?) ?? '',
      cost: (d['cost'] as num?)?.toInt() ?? 0,
      archived: (d['archived'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'cost': cost,
        'archived': archived,
      };
}

// ─────────────────────────────────────────────
// Profile
// ─────────────────────────────────────────────

class Profile {
  final int points;
  final Map<Stat, int> xp;
  final String? selectedClass; // matches CharacterClassData.id

  const Profile({
    required this.points,
    required this.xp,
    this.selectedClass,
  });

  factory Profile.empty() => Profile(
        points: 0,
        xp: {for (final s in Stat.values) s: 0},
        selectedClass: null,
      );

  factory Profile.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final xpMap = (d['xp'] as Map<String, dynamic>?) ?? {};
    return Profile(
      points: (d['points'] as num?)?.toInt() ?? 0,
      xp: {
        for (final s in Stat.values) s: (xpMap[s.name] as num?)?.toInt() ?? 0,
      },
      selectedClass: d['selectedClass'] as String?,
    );
  }

  int get totalXp => xp.values.fold(0, (a, b) => a + b);
  bool get hasClass => selectedClass != null && selectedClass!.isNotEmpty;
}

// ─────────────────────────────────────────────
// Log entry
// ─────────────────────────────────────────────

enum LogKind { earn, spend }

class LogEntry {
  final String id;
  final String title;
  final LogKind kind;
  final int points;
  final int xp;
  final Stat? stat;
  final String? refId;
  final DateTime ts;

  const LogEntry({
    required this.id,
    required this.title,
    required this.kind,
    required this.points,
    required this.xp,
    required this.ts,
    this.stat,
    this.refId,
  });

  factory LogEntry.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return LogEntry(
      id: doc.id,
      title: (d['title'] as String?) ?? '',
      kind: d['kind'] == 'spend' ? LogKind.spend : LogKind.earn,
      points: (d['points'] as num?)?.toInt() ?? 0,
      xp: (d['xp'] as num?)?.toInt() ?? 0,
      stat: d['stat'] == null ? null : statFromName(d['stat'] as String?),
      refId: d['refId'] as String?,
      ts: (d['ts'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
