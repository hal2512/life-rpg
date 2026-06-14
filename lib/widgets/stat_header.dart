import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../game/leveling.dart';
import '../models/models.dart';
import '../providers.dart';
import '../theme.dart';
import 'pixel_character.dart';

class StatHeader extends ConsumerWidget {
  const StatHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).valueOrNull ?? Profile.empty();
    final classData = ref.watch(selectedClassDataProvider).valueOrNull;
    final gLevel = globalLevel(profile.totalXp);

    // Split stats into primary (CAREER, WEALTH) and sub (INT, BODY)
    final primary = Stat.values.where((s) => s.isPrimary).toList();
    final sub = Stat.values.where((s) => !s.isPrimary).toList();

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.goldDim)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Top row: character portrait + level + points ──
          Row(
            children: [
              // Mini pixel portrait
              if (classData != null)
                Container(
                  width: 40,
                  height: 52,
                  margin: const EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.goldDim, width: 0.5),
                  ),
                  child: Center(
                    child: PixelCharacter(type: classData.type, size: 28),
                  ),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Overall level
                        Row(children: [
                          const Icon(Icons.shield_outlined,
                              color: AppColors.gold, size: 16),
                          const SizedBox(width: 4),
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: 'Lv.$gLevel ',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontSize: 15),
                                ),
                                if (classData != null)
                                  TextSpan(
                                    text: classData.name,
                                    style: const TextStyle(
                                        color: AppColors.parchmentDim,
                                        fontSize: 12),
                                  ),
                              ],
                            ),
                          ),
                        ]),
                        // Points
                        Row(children: [
                          const Icon(Icons.toll,
                              color: AppColors.gold, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            '${profile.points} pts',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                    color: AppColors.gold, fontSize: 14),
                          ),
                        ]),
                      ],
                    ),
                    // Overall XP progress bar
                    const SizedBox(height: 6),
                    _OverallBar(totalXp: profile.totalXp, level: gLevel),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // ── Primary stats ──
          Row(
            children: primary
                .map((s) => Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                            right: s == primary.last ? 0 : 6),
                        child: _StatBar(s, profile.xp[s] ?? 0,
                            isBonus: classData?.bonusStat == s),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 8),
          // ── Sub-stats label + bars ──
          const Text('SUB-STATS',
              style: TextStyle(
                  color: AppColors.goldDim,
                  fontSize: 9,
                  letterSpacing: 1.2)),
          const SizedBox(height: 4),
          Row(
            children: sub
                .map((s) => Expanded(
                      child: Padding(
                        padding:
                            EdgeInsets.only(right: s == sub.last ? 0 : 6),
                        child: _StatBar(s, profile.xp[s] ?? 0,
                            isSub: true,
                            isBonus: classData?.bonusStat == s),
                      ),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }
}

// ─── Overall XP bar ───────────────────────────────────────────────────────────

class _OverallBar extends StatelessWidget {
  final int totalXp;
  final int level;
  const _OverallBar({required this.totalXp, required this.level});

  @override
  Widget build(BuildContext context) {
    // Overall bar: progress to next 500-XP milestone
    final xpIntoLevel = totalXp % 500;
    final fraction = xpIntoLevel / 500;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: fraction.clamp(0.0, 1.0),
            minHeight: 5,
            backgroundColor: AppColors.background,
            valueColor:
                const AlwaysStoppedAnimation(AppColors.gold),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '$xpIntoLevel / 500 XP to Lv.${level + 1}',
          style: const TextStyle(
              color: AppColors.parchmentDim, fontSize: 9),
        ),
      ],
    );
  }
}

// ─── Individual stat bar ──────────────────────────────────────────────────────

class _StatBar extends StatelessWidget {
  final Stat stat;
  final int xp;
  final bool isSub;
  final bool isBonus;

  const _StatBar(this.stat, this.xp,
      {this.isSub = false, this.isBonus = false});

  @override
  Widget build(BuildContext context) {
    final progress = levelFromXp(xp);
    final color = AppColors.statColors[stat.label] ?? AppColors.gold;
    final barHeight = isSub ? 4.0 : 7.0;
    final labelSize = isSub ? 10.0 : 11.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Text(
            '${stat.label} ${progress.level}',
            style: TextStyle(
                color: isSub
                    ? color.withValues(alpha: 0.7)
                    : color,
                fontSize: labelSize,
                fontWeight: FontWeight.bold),
          ),
          if (isBonus) ...[
            const SizedBox(width: 3),
            const Icon(Icons.bolt, color: AppColors.gold, size: 11),
          ],
        ]),
        const SizedBox(height: 3),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: progress.fraction.clamp(0.0, 1.0),
            minHeight: barHeight,
            backgroundColor: AppColors.background,
            valueColor: AlwaysStoppedAnimation(
                isSub ? color.withValues(alpha: 0.6) : color),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '${progress.currentXp}/${progress.neededXp}',
          style: TextStyle(
              color: AppColors.parchmentDim,
              fontSize: isSub ? 8.0 : 9.0),
        ),
      ],
    );
  }
}
