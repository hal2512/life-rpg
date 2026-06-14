import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../models/models.dart';
import '../providers.dart';
import '../theme.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final log = ref.watch(logProvider);
    final fmt = DateFormat('EEE d MMM, HH:mm');

    return Scaffold(
      appBar: AppBar(title: const Text('CHRONICLE')),
      body: log.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (entries) {
          if (entries.isEmpty) {
            return const Center(child: Text('No deeds recorded yet.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 24),
            itemCount: entries.length,
            itemBuilder: (context, i) {
              final e = entries[i];
              final isEarn = e.kind == LogKind.earn;
              return ListTile(
                dense: true,
                leading: Icon(
                  isEarn ? Icons.arrow_upward : Icons.arrow_downward,
                  color: isEarn ? AppColors.gold : AppColors.crimson,
                  size: 18,
                ),
                title: Text(e.title),
                subtitle: Text(fmt.format(e.ts),
                    style: const TextStyle(
                        color: AppColors.parchmentDim, fontSize: 11)),
                trailing: Text(
                  isEarn
                      ? '+${e.points} pts${e.xp > 0 && e.stat != null ? '  +${e.xp} ${e.stat!.label}' : ''}'
                      : '${e.points} pts',
                  style: TextStyle(
                      color: isEarn ? AppColors.gold : AppColors.crimson,
                      fontSize: 12),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
