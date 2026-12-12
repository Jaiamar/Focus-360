import 'package:flutter/material.dart';
import '../app/controller.dart';
import '../domain/models.dart';
import '../domain/reports.dart';
import 'common.dart';
import 'habit_editor.dart';

class HabitsPage extends StatefulWidget {
  const HabitsPage({required this.c, super.key});
  final AppController c;
  @override
  State<HabitsPage> createState() => _HabitsPageState();
}

class _HabitsPageState extends State<HabitsPage> {
  String category = 'All';
  bool archived = false;
  AppController get c => widget.c;
  @override
  Widget build(BuildContext context) {
    final habits =
        c.data.habits
            .where(
              (h) =>
                  (archived || h.until == null) &&
                  (category == 'All' || h.category == category),
            )
            .toList()
          ..sort((a, b) => a.order.compareTo(b.order));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PageHeading(
          'Designed by you',
          'Small habits. Lasting change.',
          'Shape your goals, your schedule, and the way you check in.',
          action: FilledButton.icon(
            onPressed: () => editHabit(
              context,
              Habit(
                id: newId(),
                name: '',
                type: HabitType.checkbox,
                category: 'Custom',
                target: 1,
                minute: 540,
                from: c.today,
              ),
              today: c.today,
              onSave: c.saveHabit,
            ),
            icon: const Icon(Icons.add),
            label: const Text('New habit'),
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final cat in ['All', ...categories])
              ChoiceChip(
                label: Text(cat),
                selected: cat == category,
                onSelected: (_) => setState(() => category = cat),
              ),
          ],
        ),
        const SizedBox(height: 16),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Show archived habits'),
          value: archived,
          onChanged: (v) => setState(() => archived = v),
        ),
        const SizedBox(height: 12),
        if (habits.isEmpty)
          const Panel(
            child: EmptyState(
              Icons.spa_outlined,
              'Room for a new habit',
              'Add something small that you want to make time for.',
            ),
          ),
        for (final h in habits)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Panel(
              padding: 18,
              child: LayoutBuilder(
                builder: (ctx, b) {
                  final streak = habitStreak(c.data, h.id, c.today);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).colorScheme.primary.withValues(alpha: .09),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              habitIcon(h),
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  h.name,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                Text(
                                  '${h.goal} · ${clockText(h.minute)}',
                                  style: TextStyle(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          PopupMenuButton<String>(
                            tooltip: 'Habit actions',
                            onSelected: (value) async {
                              if (value == 'edit') {
                                editHabit(
                                  context,
                                  h,
                                  today: c.today,
                                  existing: true,
                                  onSave: c.saveHabit,
                                );
                              }
                              if (value == 'up') {
                                perform(context, () => c.reorder(h.id, -1));
                              }
                              if (value == 'down') {
                                perform(context, () => c.reorder(h.id, 1));
                              }
                              if (value == 'restore') {
                                perform(
                                  context,
                                  () => c.saveHabit(
                                    h.copy()..until = null,
                                    shiftDay(c.today, 1),
                                  ),
                                );
                              }
                              if (value == 'archive' &&
                                  await confirm(
                                    context,
                                    'Archive this habit?',
                                    'It will leave your routine from tomorrow. All past goals, check-ins and sessions stay available.',
                                    action: 'Archive',
                                  )) {
                                if (context.mounted) {
                                  perform(context, () => c.archiveHabit(h.id));
                                }
                              }
                              if (value == 'delete') {
                                if (!context.mounted) return;
                                final count = c.data.occurrences
                                    .where(
                                      (o) => o.habit.id == h.id && o.hasLog,
                                    )
                                    .length;
                                final sessions = c.data.sessions
                                    .where(
                                      (s) => c.data.occurrences.any(
                                        (o) =>
                                            o.habit.id == h.id &&
                                            o.id == s.occurrenceId,
                                      ),
                                    )
                                    .length;
                                final ok = await confirm(
                                  context,
                                  'Delete ${h.name}?',
                                  'This permanently removes the habit, $count recorded check-ins and $sessions linked sessions. Progress reports will be recalculated. This cannot be undone.',
                                  action: 'Delete habit',
                                );
                                if (ok && context.mounted) {
                                  perform(
                                    context,
                                    () => c.deleteHabit(h.id),
                                    success: 'Habit deleted',
                                  );
                                }
                              }
                            },
                            itemBuilder: (_) => [
                              const PopupMenuItem(
                                value: 'edit',
                                child: Text('Edit habit'),
                              ),
                              const PopupMenuItem(
                                value: 'up',
                                child: Text('Move up'),
                              ),
                              const PopupMenuItem(
                                value: 'down',
                                child: Text('Move down'),
                              ),
                              if (h.until == null)
                                const PopupMenuItem(
                                  value: 'archive',
                                  child: Text('Archive from tomorrow'),
                                ),
                              if (h.until != null)
                                const PopupMenuItem(
                                  value: 'restore',
                                  child: Text('Restore from tomorrow'),
                                ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Text('Delete habit and history'),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Tag(h.category),
                          Tag(
                            h.until != null
                                ? 'Archived from ${h.until}'
                                : h.weekdays.length == 7
                                ? 'Every day'
                                : h.weekdays
                                      .map(
                                        (d) => [
                                          'Mon',
                                          'Tue',
                                          'Wed',
                                          'Thu',
                                          'Fri',
                                          'Sat',
                                          'Sun',
                                        ][d - 1],
                                      )
                                      .join(' · '),
                          ),
                          Tag(
                            '${streak.current} current / ${streak.best} best streak',
                          ),
                        ],
                      ),
                      if (h.description.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(h.description),
                      ],
                      const SizedBox(height: 12),
                      TextButton.icon(
                        onPressed: () => editHabit(
                          context,
                          h,
                          today: c.today,
                          existing: true,
                          onSave: c.saveHabit,
                        ),
                        icon: const Icon(Icons.tune, size: 17),
                        label: const Text('Customize habit'),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}
