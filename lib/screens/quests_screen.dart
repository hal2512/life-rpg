import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../providers.dart';
import '../services/firestore_service.dart';
import '../theme.dart';
import '../widgets/stat_header.dart';

class QuestsScreen extends ConsumerWidget {
  const QuestsScreen({super.key});

  Future<void> _complete(
      BuildContext context, WidgetRef ref, Quest quest) async {
    final service = ref.read(firestoreServiceProvider);
    final profile = ref.read(profileProvider).valueOrNull;
    final messenger = ScaffoldMessenger.of(context);
    try {
      if (quest.type == QuestType.income) {
        final amount = await _askAmount(context);
        if (amount == null || amount <= 0) return;
        final res = await service.logIncome(amount);
        messenger.showSnackBar(SnackBar(
            content: Text(
                'Income logged: +${res.pointsAwarded} pts, +${res.xpAwarded} WEALTH XP')));
      } else {
        final res = await service.completeQuest(quest,
            selectedClass: profile?.selectedClass);
        final suffix = res.multiplier < 1
            ? ' (diminished)'
            : res.classBonusApplied
                ? ' ⚡ class bonus!'
                : '';
        messenger.showSnackBar(SnackBar(
            content: Text(
                'Quest complete! +${res.xpAwarded} ${quest.stat.label} XP, +${res.pointsAwarded} pts$suffix')));
      }
    } on QuestBlockedException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<double?> _askAmount(BuildContext context) {
    final controller = TextEditingController();
    return showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Log income'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
              labelText: 'Amount (EUR)', hintText: 'e.g. 1014.80'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(
                ctx, double.tryParse(controller.text.replaceAll(',', '.'))),
            child: const Text('Log'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quests = ref.watch(questsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('QUEST BOARD'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, size: 20),
            tooltip: 'Sign out',
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: Column(
        children: [
          const StatHeader(),
          Expanded(
            child: quests.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (list) {
                if (list.isEmpty) {
                  return const Center(
                      child: Text('No quests. Add some in the Forge.'));
                }
                final byType = <QuestType, List<Quest>>{};
                for (final q in list) {
                  byType.putIfAbsent(q.type, () => []).add(q);
                }
                return ListView(
                  padding: const EdgeInsets.only(top: 8, bottom: 24),
                  children: [
                    for (final type in QuestType.values)
                      if (byType.containsKey(type)) ...[
                        Padding(
                          padding:
                              const EdgeInsets.fromLTRB(16, 12, 16, 4),
                          child: Text(type.label.toUpperCase(),
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontSize: 13)),
                        ),
                        for (final q in byType[type]!)
                          _QuestTile(
                              quest: q,
                              onComplete: () => _complete(context, ref, q)),
                      ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestTile extends StatelessWidget {
  final Quest quest;
  final VoidCallback onComplete;
  const _QuestTile({required this.quest, required this.onComplete});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.statColors[quest.stat.label] ?? AppColors.gold;
    final isIncome = quest.type == QuestType.income;
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.2),
          child: Text(quest.stat.label.substring(0, 1),
              style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        ),
        title: Text(quest.title),
        subtitle: Text(
          isIncome
              ? '1 pt + 1 WEALTH XP per 10 EUR'
              : '+${quest.xp} ${quest.stat.label} XP   +${quest.points} pts',
          style: const TextStyle(color: AppColors.parchmentDim, fontSize: 12),
        ),
        trailing: IconButton(
          icon: Icon(isIncome ? Icons.add_card : Icons.check_circle_outline,
              color: AppColors.gold, size: 28),
          onPressed: onComplete,
        ),
      ),
    );
  }
}
