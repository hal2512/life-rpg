import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../providers.dart';
import '../services/firestore_service.dart';
import '../theme.dart';

class ShopScreen extends ConsumerWidget {
  const ShopScreen({super.key});

  Future<void> _buy(BuildContext context, WidgetRef ref, Reward r) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(r.title),
        content: Text('Spend ${r.cost} points?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Buy')),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(firestoreServiceProvider).spendReward(r);
      messenger.showSnackBar(
          SnackBar(content: Text('Enjoy: ${r.title} (-${r.cost} pts)')));
    } on NotEnoughPointsException catch (e) {
      messenger.showSnackBar(SnackBar(
          content: Text('Not enough points — ${e.missing} more needed.')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rewards = ref.watch(rewardsProvider);
    final points =
        ref.watch(profileProvider).valueOrNull?.points ?? 0;

    return Scaffold(
      appBar: AppBar(title: const Text('REWARD SHOP')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.toll, color: AppColors.gold),
                const SizedBox(width: 8),
                Text('$points points',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(color: AppColors.gold)),
              ],
            ),
          ),
          Expanded(
            child: rewards.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (list) => ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  for (final r in list)
                    Card(
                      child: ListTile(
                        title: Text(r.title),
                        trailing: Text(
                          '${r.cost} pts',
                          style: TextStyle(
                            color: points >= r.cost
                                ? AppColors.gold
                                : AppColors.parchmentDim,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        enabled: true,
                        onTap: () => _buy(context, ref, r),
                      ),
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
