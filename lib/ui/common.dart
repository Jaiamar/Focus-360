import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../domain/models.dart';

String prettyDate(String date, {bool year = false}) =>
    DateFormat(year ? 'd MMM yyyy' : 'EEE, d MMM').format(parseDay(date));
final _feedbackGeneration = Expando<int>();
void showBriefFeedback(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.of(context);
  final generation = (_feedbackGeneration[messenger] ?? 0) + 1;
  _feedbackGeneration[messenger] = generation;
  messenger.removeCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
  );
  Future.delayed(const Duration(seconds: 2), () {
    if (messenger.mounted && _feedbackGeneration[messenger] == generation) {
      messenger.removeCurrentSnackBar();
    }
  });
}

Future<bool> perform(
  BuildContext context,
  Future<void> Function() action, {
  String? success,
}) async {
  try {
    await action();
    if (context.mounted && success != null) {
      showBriefFeedback(context, success);
    }
    return true;
  } catch (e) {
    if (context.mounted) {
      showBriefFeedback(
        context,
        e is FormatException
            ? e.message
            : e is StateError
            ? e.message
            : 'Could not save. Your existing data is safe. Please try again.',
      );
    }
    return false;
  }
}

Future<bool> confirm(
  BuildContext context,
  String title,
  String detail, {
  String action = 'Continue',
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(detail),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;
Future<String?> pickDate(
  BuildContext context,
  String current, {
  String? first,
  String? last,
}) async {
  final min = parseDay(first ?? '2020-01-01'),
      max = parseDay(last ?? '2040-12-31');
  var initial = parseDay(current);
  if (initial.isBefore(min)) initial = min;
  if (initial.isAfter(max)) initial = max;
  final d = await showDatePicker(
    context: context,
    initialDate: initial,
    firstDate: min,
    lastDate: max,
  );
  return d == null ? null : dateKey(d);
}

IconData habitIcon(Habit h) => switch (h.id) {
  'wake' => Icons.wb_sunny_outlined,
  'sleep' => Icons.bedtime_outlined,
  'meditate' => Icons.self_improvement,
  'exercise' => Icons.fitness_center,
  'shower' => Icons.water_drop_outlined,
  'skill' => Icons.school_outlined,
  'sunlight' => Icons.wb_twilight,
  'deep_work' => Icons.center_focus_strong,
  'read' => Icons.menu_book_rounded,
  'quiet' => Icons.spa_outlined,
  'journal' => Icons.edit_note_rounded,
  _ => switch (h.category) {
    'Digital' => Icons.phonelink_off_rounded,
    'Nutrition' => Icons.eco_outlined,
    'Mind' => Icons.spa_outlined,
    'Body' => Icons.favorite_outline,
    'Learning' => Icons.school_outlined,
    _ => Icons.auto_awesome_outlined,
  },
};

class PageHeading extends StatelessWidget {
  const PageHeading(
    this.eyebrow,
    this.title,
    this.subtitle, {
    this.action,
    super.key,
  });
  final String eyebrow, title, subtitle;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 28),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow.toUpperCase(),
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 24,
          runSpacing: 12,
          children: [
            Text(title, style: Theme.of(context).textTheme.headlineLarge),
            ?action,
          ],
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 15,
          ),
        ),
      ],
    ),
  );
}

class Panel extends StatelessWidget {
  const Panel({required this.child, this.padding = 24, super.key});
  final Widget child;
  final double padding;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(padding: EdgeInsets.all(padding), child: child),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {this.trailing, super.key});
  final String title;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        ?trailing,
      ],
    ),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState(this.icon, this.title, this.body, {this.action, super.key});
  final IconData icon;
  final String title, body;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(32),
    child: Column(
      children: [
        Icon(icon, size: 36, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 16),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(body, textAlign: TextAlign.center),
        if (action != null) ...[const SizedBox(height: 16), action!],
      ],
    ),
  );
}

class Tag extends StatelessWidget {
  const Tag(this.label, {super.key});
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.primary.withValues(alpha: .09),
      borderRadius: BorderRadius.circular(30),
    ),
    child: Text(
      label,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: Theme.of(context).colorScheme.primary,
      ),
    ),
  );
}

class ProgressRing extends StatelessWidget {
  const ProgressRing(this.value, {this.size = 104, this.label, super.key});
  final double? value;
  final double size;
  final String? label;
  @override
  Widget build(BuildContext context) => Semantics(
    label: value == null
        ? 'No eligible habits'
        : '${(value! * 100).round()} percent complete',
    child: SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: value ?? 0,
              strokeWidth: 7,
              strokeCap: StrokeCap.round,
              backgroundColor: Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: .13),
            ),
          ),
          Text(
            label ?? (value == null ? '—' : '${(value! * 100).round()}%'),
            style: TextStyle(
              fontSize: size * .24,
              fontWeight: FontWeight.w700,
              letterSpacing: -1,
            ),
          ),
        ],
      ),
    ),
  );
}

class EditorDialog extends StatelessWidget {
  const EditorDialog({required this.title, required this.child, super.key});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Dialog(
    insetPadding: const EdgeInsets.all(20),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 24),
            child,
          ],
        ),
      ),
    ),
  );
}
