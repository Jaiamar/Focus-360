import 'package:flutter/material.dart';
import '../app/controller.dart';
import '../domain/models.dart';
import '../domain/reports.dart';
import '../services/exports.dart';
import 'common.dart';
import 'contribution_calendar.dart';
import 'log_editor.dart';

class ProgressPage extends StatefulWidget {
  const ProgressPage({required this.c, super.key});
  final AppController c;
  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _LegendDot extends StatelessWidget {
  const _LegendDot(this.label, this.color);
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 14,
        height: 14,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
      const SizedBox(width: 6),
      Text(label, style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}

class _ProgressPageState extends State<ProgressPage> {
  late String start, end;
  String preset = '7 days';
  bool exporting = false;
  int daysShown = 7;
  final days = TextEditingController(text: '7');
  AppController get c => widget.c;
  @override
  void initState() {
    super.initState();
    end = c.today;
    start = shiftDay(end, -6);
    final challengeStart = c.data.activeChallenge?.start;
    if (challengeStart != null &&
        challengeStart.compareTo(start) > 0 &&
        challengeStart.compareTo(end) <= 0) {
      start = challengeStart;
    }
  }

  @override
  void dispose() {
    days.dispose();
    super.dispose();
  }

  void range(String value) {
    setState(() {
      preset = value;
      daysShown = 7;
      end = c.today;
      if (value == 'Challenge' && c.data.activeChallenge != null) {
        start = c.data.activeChallenge!.start;
        end = c.today;
        if (start.compareTo(end) > 0) {
          start = end;
        }
      } else {
        start = shiftDay(end, value == '30 days' ? -29 : -6);
        final challengeStart = c.data.activeChallenge?.start;
        if (challengeStart != null &&
            challengeStart.compareTo(start) > 0 &&
            challengeStart.compareTo(end) <= 0) {
          start = challengeStart;
        }
      }
      days.text = '${daysBetween(start, end) + 1}';
    });
  }

  Future<void> export(Future<void> Function() action) async {
    setState(() => exporting = true);
    await perform(context, action);
    if (mounted) setState(() => exporting = false);
  }

  @override
  Widget build(BuildContext context) {
    final report = c.report(start, end);
    final todayReport = c.report(c.today, c.today);
    final recordedDays =
        c.data.occurrences
            .where((o) => o.day.compareTo(c.today) <= 0)
            .map((o) => o.day)
            .toList()
          ..sort();
    final historyReport = c.report(
      recordedDays.isEmpty ? c.today : recordedDays.first,
      c.today,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PageHeading(
          'Progress',
          'Your progress',
          'See what you completed, missed, and still have time to do.',
          action: FilledButton.icon(
            onPressed: exporting ? null : () => share(report),
            icon: const Icon(Icons.ios_share_rounded, size: 18),
            label: const Text('Share progress'),
          ),
        ),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final p in ['7 days', '30 days', 'Challenge', 'Custom'])
                    ChoiceChip(
                      label: Text(p),
                      selected: preset == p,
                      onSelected: (_) =>
                          p == 'Custom' ? setState(() => preset = p) : range(p),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: () async {
                      final d = await pickDate(context, start, last: end);
                      if (d != null) {
                        setState(() {
                          start = d;
                          preset = 'Custom';
                          days.text = '${daysBetween(start, end) + 1}';
                        });
                      }
                    },
                    icon: const Icon(Icons.calendar_today_outlined, size: 17),
                    label: Text('From ${prettyDate(start, year: true)}'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final d = await pickDate(context, end, first: start);
                      if (d != null) {
                        setState(() {
                          end = d;
                          preset = 'Custom';
                          days.text = '${daysBetween(start, end) + 1}';
                        });
                      }
                    },
                    icon: const Icon(Icons.calendar_today_outlined, size: 17),
                    label: Text('To ${prettyDate(end, year: true)}'),
                  ),
                ],
              ),
              if (preset == 'Custom') ...[
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: 200,
                      child: TextField(
                        controller: days,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Duration from start (days)',
                        ),
                      ),
                    ),
                    OutlinedButton(
                      onPressed: () {
                        final n = int.tryParse(days.text);
                        if (n == null || n < 1 || n > 36500) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Choose a valid duration.'),
                            ),
                          );
                          return;
                        }
                        final last = shiftDay(start, n - 1);
                        setState(() => end = last);
                      },
                      child: const Text('Apply duration'),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              Text(
                '${report.duration} calendar days · ${c.data.zone}${end.compareTo(c.today) > 0
                    ? ' · Future days are planned, not scored'
                    : end == c.today
                    ? ' · Today is still in progress'
                    : ''}',
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        LayoutBuilder(
          builder: (ctx, b) {
            final count = b.maxWidth > 850
                ? 4
                : b.maxWidth > 350
                ? 2
                : 1;
            final cards = [
              metric(
                'Completion',
                report.percent,
                '${report.completed} / ${report.eligible.length} eligible habit-days',
                Icons.donut_large,
              ),
              metric(
                'Missed',
                '${historyReport.missed}',
                'Total missed through today',
                Icons.highlight_off_outlined,
                onTap: () =>
                    showStatusItems('Missed habits', historyReport, 'Missed'),
              ),
              metric(
                'Pending',
                '${todayReport.pending}',
                'Still open today',
                Icons.schedule_outlined,
                onTap: () =>
                    showStatusItems('Pending today', todayReport, 'Pending'),
              ),
              metric(
                'Excused',
                '${report.excused}',
                'Excluded from completion',
                Icons.remove_circle_outline,
              ),
              if (report.upcoming > 0)
                metric(
                  'Upcoming',
                  '${report.upcoming}',
                  'Scheduled after today',
                  Icons.event_outlined,
                ),
            ];
            return Wrap(
              spacing: 16,
              runSpacing: 16,
              children: cards
                  .map(
                    (card) => SizedBox(
                      width: (b.maxWidth - (count - 1) * 16) / count,
                      child: card,
                    ),
                  )
                  .toList(),
            );
          },
        ),
        const SizedBox(height: 28),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle('Daily momentum'),
              ContributionCalendar(c: c, initialDay: c.today),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: const [
                  _LegendDot('No completions', Color(0xFFE8EFEB)),
                  _LegendDot('Some completed', Color(0xFFB9E9C7)),
                  _LegendDot('All completed', Color(0xFF176C43)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle('Habits at a glance'),
              if (report.breakdown.isEmpty)
                const Text('No habits were scheduled in this range.'),
              for (final h in report.breakdown)
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (_) => EditorDialog(
                      title: h.name,
                      child: ContributionCalendar(
                        c: c,
                        initialDay: end,
                        habitId: h.id,
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(h.name)),
                            Text(
                              '${h.done} / ${h.total}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(Icons.calendar_month_outlined, size: 18),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '${h.missed} missed · ${h.pending} pending · ${h.upcoming} upcoming · ${h.excused} excused',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: h.total == 0 ? 0 : h.done / h.total,
                          minHeight: 6,
                          borderRadius: BorderRadius.circular(6),
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.primary.withValues(alpha: .08),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle('Day by day'),
              Text(
                '${prettyDate(start)} to ${prettyDate(end)} · tap a date to see every habit',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              if (report.items.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text('No activity in this date range.'),
                ),
              for (final day
                  in report.items
                      .map((o) => o.day)
                      .toSet()
                      .toList()
                      .reversed
                      .take(daysShown))
                dayDetails(report, day),
              if (report.items.map((o) => o.day).toSet().length > daysShown)
                TextButton.icon(
                  onPressed: () => setState(() => daysShown += 30),
                  icon: const Icon(Icons.expand_more),
                  label: const Text('Show more days'),
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle('Activity totals'),
              Text(
                '${report.focusMinutes} min focus · ${report.readingMinutes} min reading · ${report.meditationMinutes} min meditation',
              ),
              const SizedBox(height: 6),
              Text(
                '${report.pages} pages read · ${report.perfectDays} days with all goals met',
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle('Take your progress with you'),
              const Text(
                'PDF, CSV and shared reports include every scheduled habit and its status for this date range. Private notes, reflections and ratings stay private.',
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  OutlinedButton.icon(
                    onPressed: exporting
                        ? null
                        : () => export(() async {
                            final bytes = await Exports.pdf(report);
                            await Exports.save(
                              'focus360_${start}_$end.pdf',
                              'pdf',
                              bytes,
                            );
                          }),
                    icon: const Icon(Icons.picture_as_pdf_outlined),
                    label: const Text('Save PDF'),
                  ),
                  OutlinedButton.icon(
                    onPressed: exporting
                        ? null
                        : () => export(() async {
                            await Exports.csv(report);
                          }),
                    icon: const Icon(Icons.table_view_outlined),
                    label: const Text('Export CSV'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => perform(
                      context,
                      () => Exports.copy(report.text),
                      success: 'Progress report copied',
                    ),
                    icon: const Icon(Icons.copy_outlined),
                    label: const Text('Copy report'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> showStatusItems(
    String title,
    ProgressReport report,
    String status,
  ) => showDialog<void>(
    context: context,
    builder: (context) {
      final items = report.items
          .where((o) => report.statusFor(o) == status)
          .toList();
      return EditorDialog(
        title: title,
        child: items.isEmpty
            ? Text('No ${status.toLowerCase()} habits.')
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final o in items)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(o.habit.name),
                      subtitle: Text(prettyDate(o.day, year: true)),
                    ),
                ],
              ),
      );
    },
  );

  Widget metric(
    String title,
    String value,
    String caption,
    IconData icon, {
    VoidCallback? onTap,
  }) => InkWell(
    borderRadius: BorderRadius.circular(22),
    onTap: onTap,
    child: Panel(
      padding: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 18),
          Text(title, style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 6),
          Text(value, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(caption, style: const TextStyle(fontSize: 11)),
          if (onTap != null)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text('Tap to view habits', style: TextStyle(fontSize: 11)),
            ),
        ],
      ),
    ),
  );
  Widget dayDetails(ProgressReport report, String day) {
    final summary = report.dayProgress(day);
    final rows = report.items.where((o) => o.day == day);
    return ExpansionTile(
      key: PageStorageKey<String>('progress-day-$day'),
      tilePadding: EdgeInsets.zero,
      childrenPadding: EdgeInsets.zero,
      initiallyExpanded: day == end,
      title: Text(prettyDate(day, year: true)),
      subtitle: Text(
        '${summary.completed}/${summary.eligible} complete · ${summary.missed} missed · ${summary.pending} pending · ${summary.upcoming} upcoming · ${summary.excused} excused',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      children: [
        if (rows.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text('No habits were scheduled.'),
          ),
        for (final o in rows)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              switch (report.statusFor(o)) {
                'Completed' => Icons.check_circle_rounded,
                'Missed' => Icons.cancel_outlined,
                'Excused' => Icons.remove_circle_outline,
                'Upcoming' => Icons.event_outlined,
                _ => Icons.schedule_outlined,
              },
              color: switch (report.statusFor(o)) {
                'Completed' => Theme.of(context).colorScheme.primary,
                'Missed' => Theme.of(context).colorScheme.error,
                _ => Theme.of(context).colorScheme.onSurfaceVariant,
              },
            ),
            title: Text(o.habit.name),
            subtitle: Text(
              'Goal: ${o.habit.goal} · Recorded: ${report.recordedFor(o)}',
            ),
            trailing: Text(
              report.statusFor(o),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: report.statusFor(o) == 'Missed'
                    ? Theme.of(context).colorScheme.error
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            onTap: o.day.compareTo(c.today) > 0
                ? null
                : () => editLog(context, c, o),
          ),
      ],
    );
  }

  Future<void> share(ProgressReport r) => showDialog(
    context: context,
    builder: (ctx) => EditorDialog(
      title: 'Share your progress',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Tag('PRIVATE NOTES EXCLUDED'),
          const SizedBox(height: 20),
          SelectableText(r.text),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => perform(ctx, () => Exports.shareText(ctx, r.text)),
            icon: const Icon(Icons.ios_share),
            label: const Text('Choose where to share'),
          ),
          TextButton(
            onPressed: () => perform(
              ctx,
              () => Exports.copy(r.text),
              success: 'Copied to clipboard',
            ),
            child: const Text('Copy report instead'),
          ),
        ],
      ),
    ),
  );
}
