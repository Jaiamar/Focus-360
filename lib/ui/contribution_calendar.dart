import 'package:flutter/material.dart';
import '../app/controller.dart';
import '../domain/models.dart';
import '../domain/reports.dart';

/// Each additional completed habit makes the day's green visibly darker.
Color contributionGreen(int completed, int eligible) {
  if (completed == 0 || eligible == 0) return const Color(0xFFE8EFEB);
  return Color.lerp(
    const Color(0xFFB9E9C7),
    const Color(0xFF176C43),
    completed / eligible,
  )!;
}

class ContributionCalendar extends StatefulWidget {
  const ContributionCalendar({
    required this.c,
    required this.initialDay,
    this.habitId,
    super.key,
  });

  final AppController c;
  final String initialDay;
  final String? habitId;

  @override
  State<ContributionCalendar> createState() => _ContributionCalendarState();
}

class _ContributionCalendarState extends State<ContributionCalendar> {
  late DateTime month;

  @override
  void initState() {
    super.initState();
    final day = parseDay(widget.initialDay);
    month = DateTime.utc(day.year, day.month);
  }

  void changeMonth(int offset) =>
      setState(() => month = DateTime.utc(month.year, month.month + offset));

  @override
  Widget build(BuildContext context) {
    final first = dateKey(month);
    final last = dateKey(DateTime.utc(month.year, month.month + 1, 0));
    final report = widget.c.report(first, last);
    final byDay = <String, List<Occurrence>>{};
    for (final occurrence in report.items) {
      if (widget.habitId == null || occurrence.habit.id == widget.habitId) {
        byDay.putIfAbsent(occurrence.day, () => []).add(occurrence);
      }
    }
    final offset = month.weekday - 1;
    final count = DateTime.utc(month.year, month.month + 1, 0).day;
    final cells = ((offset + count + 6) ~/ 7) * 7;
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Previous calendar month',
              onPressed: () => changeMonth(-1),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                '${_months[month.month - 1]} ${month.year}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            IconButton(
              tooltip: 'Next calendar month',
              onPressed: () => changeMonth(1),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final label in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
              Expanded(
                child: Center(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        for (var row = 0; row < cells ~/ 7; row++)
          Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: Row(
              children: [
                for (var column = 0; column < 7; column++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: _cell(
                        context,
                        row * 7 + column - offset + 1,
                        count,
                        byDay,
                        report,
                        colors,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 8),
        Text(
          widget.habitId == null
              ? 'Darker green = more habits completed that day. Gray = none completed.'
              : 'Green completed · Red missed · Amber pending · Blue upcoming · Gray no task or excused',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _cell(
    BuildContext context,
    int number,
    int count,
    Map<String, List<Occurrence>> byDay,
    ProgressReport report,
    ColorScheme colors,
  ) {
    if (number < 1 || number > count) return const SizedBox(height: 42);
    final day = dateKey(DateTime.utc(month.year, month.month, number));
    final rows = byDay[day] ?? const <Occurrence>[];
    final completed = rows
        .where((o) => report.statusFor(o) == 'Completed')
        .length;
    final eligible = rows
        .where(
          (o) => o.day.compareTo(report.today) <= 0 && o.result != 'excused',
        )
        .length;
    final status = widget.habitId == null
        ? '$completed of $eligible habits completed'
        : rows.isEmpty
        ? 'No task scheduled'
        : report.statusFor(rows.last);
    final background = widget.habitId == null
        ? contributionGreen(completed, eligible)
        : switch (status) {
            'Completed' => const Color(0xFF2B8553),
            'Missed' => const Color(0xFFF8DAD8),
            'Pending' => const Color(0xFFFFE9B4),
            'Upcoming' => const Color(0xFFDDE9FC),
            _ => const Color(0xFFE8EFEB),
          };
    final dark = widget.habitId == null
        ? completed > 0 && eligible > 0 && completed / eligible >= .85
        : status == 'Completed';
    return Semantics(
      key: ValueKey('${widget.habitId ?? 'all'}-$day-$status'),
      label: '$day, $status',
      child: Container(
        height: 42,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(9),
          border: day == widget.c.today
              ? Border.all(color: colors.primary, width: 2)
              : null,
        ),
        child: Text(
          '$number',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: dark ? Colors.white : colors.onSurface,
          ),
        ),
      ),
    );
  }
}

const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];
