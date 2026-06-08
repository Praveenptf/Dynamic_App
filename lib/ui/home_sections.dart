import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/todo_controller.dart';
import '../data/todo_entry.dart';
import '../theme/theme_controller.dart';

class HeroBanner extends StatelessWidget {
  const HeroBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = context.select<ThemeController, bool>((value) => value.mode == ThemeMode.dark);
    final pending = context.select<TodoController, int>((value) => value.pendingCount);
    final count = context.select<TodoController, int>((value) => value.items.length);

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [scheme.primary, scheme.tertiary],
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withValues(alpha: 0.18),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome, color: Colors.white),
              const SizedBox(width: 8),
              Text(
                dark ? 'Dark mode active' : 'Light mode active',
                style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'Dynamic theming, offline storage, and sync in one small app.',
            style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800, color: Colors.white, height: 1.1),
          ),
          const SizedBox(height: 10),
          const Text(
            'Only the widgets that care about theme changes rebuild. Todos stay available locally and sync when the network is ready.',
            style: TextStyle(color: Colors.white70, height: 1.45),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _HeroChip(icon: Icons.bolt, label: '$pending pending'),
              _HeroChip(icon: Icons.storage, label: '$count cached'),
              _HeroChip(icon: Icons.sync, label: 'Auto sync'),
            ],
          ),
        ],
      ),
    );
  }
}

class ThemeControlsCard extends StatelessWidget {
  const ThemeControlsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<ThemeController, ({bool dark, Color seed, String font})>(
      selector: (_, controller) => (
        dark: controller.mode == ThemeMode.dark,
        seed: controller.seed,
        font: controller.font,
      ),
      builder: (context, data, _) {
        final controller = context.read<ThemeController>();
        final scheme = Theme.of(context).colorScheme;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionHeader(
                  icon: Icons.palette_outlined,
                  title: 'Theme controls',
                  subtitle: 'Switch mode, accent, and font without rebuilding the whole app.',
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    value: data.dark,
                    title: const Text('Dark mode'),
                    subtitle: const Text('Uses the same theme state across the app'),
                    onChanged: controller.toggleMode,
                  ),
                ),
                const SizedBox(height: 14),
                const Text('Accent', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _AccentChip(
                      color: Colors.teal,
                      label: 'Teal',
                      selected: data.seed == Colors.teal,
                      onTap: () => controller.setSeed(Colors.teal),
                    ),
                    _AccentChip(
                      color: Colors.deepOrange,
                      label: 'Orange',
                      selected: data.seed == Colors.deepOrange,
                      onTap: () => controller.setSeed(Colors.deepOrange),
                    ),
                    _AccentChip(
                      color: Colors.indigo,
                      label: 'Indigo',
                      selected: data.seed == Colors.indigo,
                      onTap: () => controller.setSeed(Colors.indigo),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Text('Font style', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _FontChip(label: 'Roboto', selected: data.font == 'Roboto', onTap: () => controller.setFont('Roboto')),
                    _FontChip(label: 'Georgia', selected: data.font == 'Georgia', onTap: () => controller.setFont('Georgia')),
                    _FontChip(label: 'Courier New', selected: data.font == 'Courier New', onTap: () => controller.setFont('Courier New')),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class PerformanceLabCard extends StatelessWidget {
  const PerformanceLabCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            _SectionHeader(
              icon: Icons.speed_outlined,
              title: 'Performance test',
              subtitle: 'One tile listens to theme state. The other stays independent.',
            ),
            SizedBox(height: 14),
            _BuildMeterCard(
              label: 'Theme-aware tile',
              body: 'This tile rebuilds when the theme changes.',
              watchTheme: true,
            ),
            SizedBox(height: 10),
            _BuildMeterCard(
              label: 'Static tile',
              body: 'This tile does not read theme state.',
              watchTheme: false,
            ),
          ],
        ),
      ),
    );
  }
}

class TodoCard extends StatelessWidget {
  const TodoCard({super.key, required this.input});

  final TextEditingController input;

  @override
  Widget build(BuildContext context) {
    return Selector<TodoController, ({bool loading, int pending, String status, String lastSync, int count})>(
      selector: (_, controller) => (
        loading: controller.loading,
        pending: controller.pendingCount,
        status: controller.status,
        lastSync: controller.lastSync == null ? 'Not synced yet' : _format(controller.lastSync!),
        count: controller.items.length,
      ),
      builder: (context, summary, _) {
        final controller = context.read<TodoController>();

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionHeader(
                  icon: Icons.cloud_sync_outlined,
                  title: 'Offline data',
                  subtitle: 'Stored locally first, then synced when the request succeeds.',
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _StatusChip(icon: Icons.info_outline, label: summary.status),
                    _StatusChip(icon: Icons.sync_problem_outlined, label: '${summary.pending} pending'),
                    _StatusChip(icon: Icons.schedule_outlined, label: summary.lastSync),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: input,
                        textInputAction: TextInputAction.done,
                        decoration: const InputDecoration(
                          hintText: 'Add a todo',
                        ),
                        onSubmitted: (value) => _add(controller, input, value),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton(
                      onPressed: () => _add(controller, input, input.text),
                      child: const Text('Add'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text('${summary.count} item(s) cached', style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 10),
                Selector<TodoController, List<TodoEntry>>(
                  selector: (_, controller) => controller.items,
                  builder: (_, items, __) {
                    if (items.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        child: Text(
                          'No local data yet. Add an item to test offline storage.',
                          style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                        ),
                      );
                    }

                    return Column(
                      children: [
                        for (final item in items.take(6))
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
                              ),
                              child: CheckboxListTile(
                                value: item.done,
                                onChanged: (value) => controller.toggleDone(item, value ?? false),
                                title: Text(item.title),
                                subtitle: Text(item.synced ? 'Synced' : 'Stored locally'),
                                controlAffinity: ListTileControlAffinity.leading,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: controller.syncPending,
                    icon: const Icon(Icons.sync),
                    label: const Text('Sync now'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _add(TodoController controller, TextEditingController input, String value) async {
    final text = value.trim();
    if (text.isEmpty) return;
    input.clear();
    await controller.addTodo(text);
  }

  static String _format(DateTime value) {
    final local = value.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')} $hour:$minute';
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: scheme.onPrimaryContainer),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(subtitle, style: TextStyle(color: scheme.onSurfaceVariant, height: 1.35)),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeroChip extends StatelessWidget {
  const _HeroChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 16),
      label: Text(label),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 16),
      label: Text(label),
    );
  }
}

class _AccentChip extends StatelessWidget {
  const _AccentChip({
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      avatar: CircleAvatar(backgroundColor: color, radius: 6),
      onSelected: (_) => onTap(),
    );
  }
}

class _FontChip extends StatelessWidget {
  const _FontChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}

class _BuildMeterCard extends StatefulWidget {
  const _BuildMeterCard({
    required this.label,
    required this.body,
    required this.watchTheme,
  });

  final String label;
  final String body;
  final bool watchTheme;

  @override
  State<_BuildMeterCard> createState() => _BuildMeterCardState();
}

class _BuildMeterCardState extends State<_BuildMeterCard> {
  int _builds = 0;

  @override
  Widget build(BuildContext context) {
    _builds += 1;
    final background = widget.watchTheme
        ? Theme.of(context).colorScheme.surfaceContainerHighest
        : const Color(0xFFEFEFEF);
    final tile = Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(widget.label, style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
              Text('Builds: $_builds'),
            ],
          ),
          const SizedBox(height: 6),
          Text(widget.body),
        ],
      ),
    );

    if (!widget.watchTheme) {
      return tile;
    }

    return Selector<ThemeController, int>(
      selector: (_, controller) => controller.signature,
      builder: (_, __, ___) => tile,
    );
  }
}
