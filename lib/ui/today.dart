import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;
import '../app/controller.dart';
import '../domain/models.dart';
import '../domain/reports.dart';
import 'common.dart';
import 'log_editor.dart';
import 'journal.dart';

class TodayPage extends StatefulWidget {
  const TodayPage({required this.c, super.key});
  final AppController c;
  @override
  State<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends State<TodayPage> {
  String? selected;
  String filter = 'All';
  double dateDrag = 0;
  AppController get c => widget.c;
  void selectDate(String date) {
    if (date == (selected ?? c.today)) return;
    HapticFeedback.selectionClick();
    setState(() => selected = date);
  }
  Future<void> toggle(Occurrence o) async {
    final markingComplete = !c.data.complete(o);
    final ok = await perform(
      context,
      () => c.log(
        o.id,
        result: c.data.complete(o) ? 'unmet' : 'met',
        manual: o.manual,
        value: o.value,
        note: o.note,
      ),
    );
    if (ok && mounted) {
      if (markingComplete) {
        await HapticFeedback.lightImpact();
        final remaining = c.data
            .onDay(c.today)
            .where(
              (item) => item.result != 'excused' && !c.data.complete(item),
            );
        if (o.day == c.today && remaining.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                '🎉 Every habit complete today! Your streak is growing.',
              ),
              duration: Duration(seconds: 3),
            ),
          );
          return;
        }
      }
      showBriefFeedback(context, '${o.habit.name} updated');
    }
  }

  @override
  Widget build(BuildContext context) {
    final day = selected ?? c.today,
        rows = c.data.onDay(day),
        future = day.compareTo(c.today) > 0;
    final eligible = rows.where((o) => o.result != 'excused').toList(),
        complete = eligible.where(c.data.complete).length;
    final visible =
        rows
            .where(
              (o) =>
                  filter == 'All' ||
                  (filter == 'Completed') == c.data.complete(o),
            )
            .toList()
          ..sort((a, b) {
            final completedOrder = (c.data.complete(a) ? 1 : 0).compareTo(
              c.data.complete(b) ? 1 : 0,
            );
            return completedOrder != 0
                ? completedOrder
                : a.habit.order.compareTo(b.habit.order);
          });
    final challenge = c.data.activeChallenge;
    final streak = fullDayStreak(c.data, c.today);
    final hour = tz.TZDateTime.from(
      c.clock(),
      tz.getLocation(c.data.zone),
    ).hour;
    final greeting = hour < 12
        ? 'Good morning.'
        : hour < 17
        ? 'Good afternoon.'
        : 'Good evening.';
    final currentMinute =
        tz.TZDateTime.from(c.clock(), tz.getLocation(c.data.zone)).hour * 60 +
        tz.TZDateTime.from(c.clock(), tz.getLocation(c.data.zone)).minute;
    final candidates =
        rows.where((o) => !c.data.complete(o) && o.result != 'excused').toList()
          ..sort((a, b) => a.habit.minute.compareTo(b.habit.minute));
    final next =
        candidates.where((o) => o.habit.minute >= currentMinute).firstOrNull ??
        candidates.firstOrNull;
    final routine = Panel(
      padding: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            day == c.today ? 'Today’s routine' : 'Your routine',
            trailing: TextButton(
              onPressed: () => context.go('/habits'),
              child: const Text('Customize'),
            ),
          ),
          Wrap(
            spacing: 8,
            children: [
              for (final f in ['All', 'To do', 'Completed'])
                ChoiceChip(
                  label: Text(f),
                  selected: filter == f,
                  onSelected: (_) => setState(() => filter = f),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (rows.isEmpty)
            const EmptyState(
              Icons.event_available_outlined,
              'A little breathing room',
              'No habits scheduled for this date.',
            ),
          if (rows.isNotEmpty && visible.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Text('No habits in this view.'),
            ),
          for (final o in visible) habitTile(o, future),
        ],
      ),
    );
    final side = Column(
      children: [
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle('One thing at a time'),
              if (next == null)
                const Text(
                  'Everything is checked in. Make a little space for yourself.',
                )
              else ...[
                Tag('NEXT UP · ${clockText(next.habit.minute)}'),
                const SizedBox(height: 20),
                Icon(
                  habitIcon(next.habit),
                  size: 36,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  next.habit.name,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(next.habit.goal),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: future
                        ? null
                        : () async {
                            if (next.habit.type == HabitType.duration) {
                              final ok = await perform(
                                context,
                                () => c.startTimer(
                                  mode: modeForHabit(next.habit.id),
                                  label: next.habit.name,
                                  minutes: next.habit.target.clamp(1, 180),
                                  occurrenceId: next.id,
                                ),
                              );
                              if (ok && context.mounted) context.go('/focus');
                            } else {
                              toggle(next);
                            }
                          },
                    icon: Icon(
                      next.habit.type == HabitType.duration
                          ? Icons.play_arrow_rounded
                          : Icons.check,
                    ),
                    label: Text(
                      next.habit.type == HabitType.duration
                          ? 'Start a session'
                          : 'Check in',
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.edit_note_rounded, size: 30),
              const SizedBox(height: 14),
              const SectionTitle('A moment to reflect'),
              const Text(
                'What went well? What would you like to carry into tomorrow?',
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: future ? null : () => openJournal(context, c, day),
                child: const Text('Daily reflection'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'CONSISTENCY, NOT PERFECTION\nA missed day is just a day. Your next small step still counts.',
            style: TextStyle(
              fontSize: 12,
              height: 1.8,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PageHeading(
          'Your daily space',
          day == c.today ? greeting : 'A day in your journey.',
          DateFormat('EEEE, d MMMM yyyy').format(parseDay(day)),
          action: OutlinedButton.icon(
            onPressed: () async {
              final d = await pickDate(context, day);
              if (d != null) selectDate(d);
            },
            icon: const Icon(Icons.calendar_month_outlined, size: 18),
            label: const Text('Choose date'),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Text(
            '$complete of ${eligible.length} complete${future ? ' · planned day' : ''}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        if (day != c.today)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              children: [
                Tag(
                  future
                      ? 'Schedule preview · read only'
                      : 'Reviewing ${prettyDate(day)}',
                ),
                TextButton(
                  onPressed: () => setState(() => selected = null),
                  child: const Text('Back to today'),
                ),
              ],
            ),
          ),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragStart: (_) => dateDrag = 0,
          onHorizontalDragUpdate: (details) => dateDrag += details.delta.dx,
          onHorizontalDragEnd: (_) {
            if (dateDrag.abs() >= 30) {
              selectDate(shiftDay(day, dateDrag < 0 ? 1 : -1));
            }
          },
          child: Row(
            children: [
              IconButton(
                tooltip: 'Previous week',
                onPressed: () => selectDate(shiftDay(day, -7)),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (ctx, constraints) => Row(
                    children: [
                      for (var i = -3; i <= 3; i++)
                        Expanded(child: dateCell(shiftDay(day, i), day)),
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Next week',
                onPressed: () => selectDate(shiftDay(day, 7)),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ),
        if (day == c.today) ...[
          const SizedBox(height: 12),
          Text(
            streak == 0
                ? 'Complete every habit today to begin your daily streak.'
                : streak == 1 &&
                      complete == eligible.length &&
                      eligible.isNotEmpty
                ? 'Day 1 complete! Come back tomorrow to start day 2 of your streak.'
                : complete == eligible.length && eligible.isNotEmpty
                ? '$streak-day streak! Come back tomorrow to keep it growing.'
                : 'Day ${streak + 1} of your streak is ready. Complete every habit today to keep it going.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
        const SizedBox(height: 26),
        Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Color.lerp(
              const Color(0xFF34594A),
              const Color(0xFF12462F),
              eligible.isEmpty ? 0 : complete / eligible.length,
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: LayoutBuilder(
            builder: (ctx, box) {
              final body = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    challenge == null
                        ? 'YOUR EVERYDAY PRACTICE'
                        : day.compareTo(challenge.start) < 0
                        ? 'STARTS ${prettyDate(challenge.start).toUpperCase()}'
                        : challenge.closedOn != null &&
                              day.compareTo(challenge.closedOn!) > 0
                        ? 'PAST CHALLENGE'
                        : 'DAY ${challenge.dayNumber(day)} · KEEP GOING',
                    style: const TextStyle(
                      color: Color(0xFFA4D5BD),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    challenge?.name ?? 'Keep showing up',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$complete of ${eligible.length} eligible habits complete${rows.length > eligible.length ? ' · ${rows.length - eligible.length} excused' : ''}',
                    style: const TextStyle(color: Color(0xFFBFCECA)),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => context.go('/progress'),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF9CEAC6),
                      padding: EdgeInsets.zero,
                    ),
                    child: const Text('See your progress  →'),
                  ),
                ],
              );
              final ring = Theme(
                data: Theme.of(context).copyWith(
                  colorScheme: Theme.of(
                    context,
                  ).colorScheme.copyWith(primary: const Color(0xFF8DE4BA)),
                ),
                child: DefaultTextStyle(
                  style: const TextStyle(color: Colors.white),
                  child: ProgressRing(
                    eligible.isEmpty || future
                        ? null
                        : complete / eligible.length,
                    size: 112,
                  ),
                ),
              );
              return box.maxWidth < 440
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [body, const SizedBox(height: 20), ring],
                    )
                  : Row(
                      children: [
                        Expanded(child: body),
                        const SizedBox(width: 24),
                        ring,
                      ],
                    );
            },
          ),
        ),
        const SizedBox(height: 28),
        LayoutBuilder(
          builder: (ctx, b) => b.maxWidth > 850
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 7, child: routine),
                    const SizedBox(width: 24),
                    Expanded(flex: 4, child: side),
                  ],
                )
              : Column(children: [routine, const SizedBox(height: 20), side]),
        ),
      ],
    );
  }

  Widget dateCell(String date, String selected) {
    final active = date == selected;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => selectDate(date),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: active
                ? Theme.of(context).colorScheme.primary
                : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Text(
                DateFormat('E').format(parseDay(date)).substring(0, 1),
                style: TextStyle(
                  fontSize: 11,
                  color: active
                      ? Theme.of(context).colorScheme.onPrimary
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${parseDay(date).day}',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: active
                      ? Theme.of(context).colorScheme.onPrimary
                      : null,
                ),
              ),
              const SizedBox(height: 5),
              Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: date == c.today
                      ? (active
                            ? Theme.of(context).colorScheme.onPrimary
                            : Theme.of(context).colorScheme.primary)
                      : Colors.transparent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget habitTile(Occurrence o, bool future) {
    final done = c.data.complete(o);
    final detail =
        o.result == 'met' &&
            (o.habit.type == HabitType.duration ||
                o.habit.type == HabitType.count)
        ? 'Marked complete'
        : o.habit.type == HabitType.duration
        ? '${c.data.secondsFor(o) ~/ 60} / ${o.habit.target} min'
        : o.habit.type == HabitType.count
        ? '${o.value ?? 0} / ${o.habit.target}'
        : o.habit.type == HabitType.time && o.value != null
        ? '${clockText(o.value!)} · ${o.habit.goal}'
        : o.habit.goal;
    return Column(
      key: ValueKey(o.id),
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          minVerticalPadding: 16,
          leading: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: .08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              habitIcon(o.habit),
              size: 21,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          title: Text(
            o.habit.name,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: done
                  ? Theme.of(context).colorScheme.onSurfaceVariant
                  : null,
            ),
          ),
          subtitle: Text(
            '${clockText(o.habit.minute)} · $detail\n${c.data.status(o, c.today)}',
            style: const TextStyle(fontSize: 12),
          ),
          trailing: IconButton(
            constraints: const BoxConstraints(minWidth: 56, minHeight: 56),
            tooltip: done
                ? 'Uncheck ${o.habit.name}'
                : 'Complete ${o.habit.name}',
            onPressed: future || c.busy ? null : () => toggle(o),
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              transitionBuilder: (child, animation) =>
                  ScaleTransition(scale: animation, child: child),
              child: Icon(
                done
                    ? Icons.check_circle_rounded
                    : o.result == 'excused'
                    ? Icons.remove_circle_outline
                    : Icons.radio_button_unchecked,
                key: ValueKey(done ? 'done' : o.result),
                color: done
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.onSurfaceVariant,
                size: 30,
              ),
            ),
          ),
          onTap: future ? null : () => editLog(context, c, o),
        ),
        const Divider(),
      ],
    );
  }
}
