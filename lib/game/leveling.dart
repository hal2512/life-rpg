import 'dart:math' as math;

/// XP required to advance FROM [level] to the next one.
int xpToNext(int level) => (100 * math.pow(level, 1.5)).round();

class LevelProgress {
  final int level;
  final int currentXp; // xp accumulated within this level
  final int neededXp; // xp needed to reach next level
  const LevelProgress(this.level, this.currentXp, this.neededXp);

  double get fraction => neededXp == 0 ? 0 : currentXp / neededXp;
}

/// Converts a total XP amount into a level + progress within that level.
LevelProgress levelFromXp(int totalXp) {
  var level = 1;
  var remaining = totalXp;
  while (remaining >= xpToNext(level)) {
    remaining -= xpToNext(level);
    level++;
    if (level > 999) break; // safety
  }
  return LevelProgress(level, remaining, xpToNext(level));
}

/// Global level: 1 + one level per 500 total XP across all stats.
int globalLevel(int totalXp) => 1 + totalXp ~/ 500;

/// Diminishing returns: completions today -> multiplier.
/// <3 -> 1.0, 3-4 -> 0.5, >=5 -> 0 (blocked).
double diminishingMultiplier(int completionsToday) {
  if (completionsToday < 3) return 1.0;
  if (completionsToday < 5) return 0.5;
  return 0.0;
}
