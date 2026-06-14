import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../providers.dart';
import '../theme.dart';
import '../widgets/pixel_character.dart';

class ClassSelectionScreen extends ConsumerStatefulWidget {
  const ClassSelectionScreen({super.key});

  @override
  ConsumerState<ClassSelectionScreen> createState() =>
      _ClassSelectionScreenState();
}

class _ClassSelectionScreenState extends ConsumerState<ClassSelectionScreen> {
  String? _selected;
  bool _saving = false;

  Future<void> _confirm() async {
    if (_selected == null) return;
    setState(() => _saving = true);
    try {
      await ref.read(firestoreServiceProvider).saveClass(_selected!);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final classes = ref.watch(classesProvider);

    return Scaffold(
      body: SafeArea(
        child: classes.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (classList) => Column(
            children: [
              const SizedBox(height: 32),
              Text(
                'CHOOSE YOUR CLASS',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'Your class grants a 10% XP bonus on its matching stat.',
                style: TextStyle(color: AppColors.parchmentDim, fontSize: 13),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    // Sort to always show hal, then ykko
                    for (final cls in [...classList]
                      ..sort((a, b) => a.id.compareTo(b.id)))
                      _ClassCard(
                        classData: cls,
                        selected: _selected == cls.id,
                        onTap: () => setState(() => _selected = cls.id),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed:
                        _selected == null || _saving ? null : _confirm,
                    child: _saving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Begin your journey'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClassCard extends StatelessWidget {
  final CharacterClassData classData;
  final bool selected;
  final VoidCallback onTap;

  const _ClassCard({
    required this.classData,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.gold.withValues(alpha: 0.12)
              : AppColors.surface,
          border: Border.all(
            color: selected ? AppColors.gold : AppColors.goldDim,
            width: selected ? 2 : 0.5,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Pixel character portrait
              Container(
                width: 100,
                height: 140,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.goldDim, width: 0.5),
                ),
                child: Center(
                  child: PixelCharacter(
                    type: classData.type,
                    size: 80,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      classData.name,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      classData.description,
                      style: const TextStyle(
                          color: AppColors.parchmentDim, height: 1.5),
                    ),
                    const SizedBox(height: 12),
                    _BonusBadge(classData.bonusStat),
                  ],
                ),
              ),
              if (selected)
                const Padding(
                  padding: EdgeInsets.only(left: 8),
                  child: Icon(Icons.check_circle, color: AppColors.gold),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BonusBadge extends StatelessWidget {
  final Stat stat;
  const _BonusBadge(this.stat);

  @override
  Widget build(BuildContext context) {
    final color = AppColors.statColors[stat.label] ?? AppColors.gold;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        border: Border.all(color: color.withValues(alpha: 0.6)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '+10% ${stat.label} XP',
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }
}
