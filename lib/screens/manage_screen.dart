import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../providers.dart';
import '../theme.dart';

/// "The Forge" — edit quests, rewards and their point values.
class ManageScreen extends ConsumerStatefulWidget {
  const ManageScreen({super.key});

  @override
  ConsumerState<ManageScreen> createState() => _ManageScreenState();
}

class _ManageScreenState extends ConsumerState<ManageScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab = TabController(length: 2, vsync: this);

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('THE FORGE'),
        bottom: TabBar(
          controller: _tab,
          labelColor: AppColors.gold,
          indicatorColor: AppColors.gold,
          tabs: const [Tab(text: 'Quests'), Tab(text: 'Rewards')],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: const [_QuestList(), _RewardList()],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _tab.index == 0
            ? showQuestEditor(context, ref)
            : showRewardEditor(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }
}

// ---------- Quests ----------

class _QuestList extends ConsumerWidget {
  const _QuestList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quests = ref.watch(questsProvider);
    return quests.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (list) => ListView(
        padding: const EdgeInsets.only(top: 8, bottom: 88),
        children: [
          for (final q in list)
            Card(
              child: ListTile(
                title: Text(q.title),
                subtitle: Text(
                  '${q.type.label} · ${q.stat.label} · ${q.xp} XP · ${q.points} pts',
                  style: const TextStyle(
                      color: AppColors.parchmentDim, fontSize: 12),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 20),
                      onPressed: () => showQuestEditor(context, ref, quest: q),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline,
                          size: 20, color: AppColors.crimson),
                      onPressed: () => ref
                          .read(firestoreServiceProvider)
                          .archiveQuest(q.id),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

Future<void> showQuestEditor(BuildContext context, WidgetRef ref,
    {Quest? quest}) async {
  final title = TextEditingController(text: quest?.title ?? '');
  final xp = TextEditingController(text: '${quest?.xp ?? 10}');
  final points = TextEditingController(text: '${quest?.points ?? 10}');
  var stat = quest?.stat ?? Stat.intellect;
  var type = quest?.type ?? QuestType.daily;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(quest == null ? 'New quest' : 'Edit quest',
                style: Theme.of(ctx).textTheme.titleMedium),
            const SizedBox(height: 16),
            TextField(
                controller: title,
                decoration: const InputDecoration(labelText: 'Title')),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<Stat>(
                    initialValue: stat,
                    decoration: const InputDecoration(labelText: 'Stat'),
                    dropdownColor: AppColors.surfaceHigh,
                    items: [
                      for (final s in Stat.values)
                        DropdownMenuItem(value: s, child: Text(s.label)),
                    ],
                    onChanged: (v) => setState(() => stat = v ?? stat),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<QuestType>(
                    initialValue: type,
                    decoration: const InputDecoration(labelText: 'Type'),
                    dropdownColor: AppColors.surfaceHigh,
                    items: [
                      for (final t in QuestType.values)
                        DropdownMenuItem(value: t, child: Text(t.label)),
                    ],
                    onChanged: (v) => setState(() => type = v ?? type),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: xp,
                    decoration: const InputDecoration(labelText: 'XP'),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: points,
                    decoration: const InputDecoration(labelText: 'Points'),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                final t = title.text.trim();
                if (t.isEmpty) return;
                final service = ref.read(firestoreServiceProvider);
                final updated = Quest(
                  id: quest?.id ?? '',
                  title: t,
                  stat: stat,
                  type: type,
                  xp: int.tryParse(xp.text) ?? 0,
                  points: int.tryParse(points.text) ?? 0,
                );
                if (quest == null) {
                  await service.addQuest(updated);
                } else {
                  await service.updateQuest(updated);
                }
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: Text(quest == null ? 'Forge quest' : 'Save'),
            ),
          ],
        ),
      ),
    ),
  );
}

// ---------- Rewards ----------

class _RewardList extends ConsumerWidget {
  const _RewardList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rewards = ref.watch(rewardsProvider);
    return rewards.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (list) => ListView(
        padding: const EdgeInsets.only(top: 8, bottom: 88),
        children: [
          for (final r in list)
            Card(
              child: ListTile(
                title: Text(r.title),
                subtitle: Text('${r.cost} pts',
                    style: const TextStyle(
                        color: AppColors.parchmentDim, fontSize: 12)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 20),
                      onPressed: () =>
                          showRewardEditor(context, ref, reward: r),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline,
                          size: 20, color: AppColors.crimson),
                      onPressed: () => ref
                          .read(firestoreServiceProvider)
                          .archiveReward(r.id),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

Future<void> showRewardEditor(BuildContext context, WidgetRef ref,
    {Reward? reward}) async {
  final title = TextEditingController(text: reward?.title ?? '');
  final cost = TextEditingController(text: '${reward?.cost ?? 10}');

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(reward == null ? 'New reward' : 'Edit reward',
              style: Theme.of(ctx).textTheme.titleMedium),
          const SizedBox(height: 16),
          TextField(
              controller: title,
              decoration: const InputDecoration(labelText: 'Title')),
          const SizedBox(height: 12),
          TextField(
            controller: cost,
            decoration: const InputDecoration(labelText: 'Cost (points)'),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () async {
              final t = title.text.trim();
              if (t.isEmpty) return;
              final service = ref.read(firestoreServiceProvider);
              final updated = Reward(
                id: reward?.id ?? '',
                title: t,
                cost: int.tryParse(cost.text) ?? 0,
              );
              if (reward == null) {
                await service.addReward(updated);
              } else {
                await service.updateReward(updated);
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(reward == null ? 'Add reward' : 'Save'),
          ),
        ],
      ),
    ),
  );
}
