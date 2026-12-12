import 'dart:async';
import 'package:flutter/material.dart';
import '../app/controller.dart';
import '../domain/models.dart';
import 'common.dart';
import 'reading.dart';

const focusModes = {
  'deep_work': 'Deep work',
  'skill': 'Skill learning',
  'meditate': 'Meditation',
  'read': 'Reading',
  'custom': 'Custom focus',
};

class FocusPage extends StatefulWidget {
  const FocusPage({required this.c, super.key});
  final AppController c;
  @override
  State<FocusPage> createState() => _FocusPageState();
}

class _FocusPageState extends State<FocusPage> {
  String mode = 'deep_work';
  String? bookId;
  final minutes = TextEditingController(text: '25'),
      actual = TextEditingController(),
      pages = TextEditingController(text: '0'),
      label = TextEditingController();
  Timer? ticker;
  String? reviewId;
  AppController get c => widget.c;
  @override
  void initState() {
    super.initState();
    ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final t = c.data.timer;
      if (t != null &&
          !t.review &&
          (t.elapsedAt(c.clock()) >= t.target || t.uncertain(c.clock())) &&
          !c.busy) {
        perform(context, c.finishTimer);
      }
      setState(() {});
    });
  }

  @override
  void dispose() {
    ticker?.cancel();
    minutes.dispose();
    actual.dispose();
    pages.dispose();
    label.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = c.data.timer;
    final history = c.data.sessions.reversed.toList();
    if (t?.review == true && reviewId != t!.id) {
      reviewId = t.id;
      actual.text = (t.elapsed / 60).toStringAsFixed(2);
      pages.text = '0';
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PageHeading(
          'Protect your attention',
          'One task. A little space.',
          'Choose an intention and give it your attention.',
          action: OutlinedButton.icon(
            onPressed: () => openReading(context, c),
            icon: const Icon(Icons.menu_book_outlined),
            label: const Text('Reading library'),
          ),
        ),
        Panel(
          padding: 32,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (t == null) ...[
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final m in focusModes.entries)
                      ChoiceChip(
                        label: Text(m.value),
                        selected: mode == m.key,
                        onSelected: (_) => setState(() {
                          mode = m.key;
                          minutes.text = mode == 'meditate'
                              ? '20'
                              : mode == 'read'
                              ? '30'
                              : mode == 'skill'
                              ? '60'
                              : '25';
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: 32),
                Center(
                  child: timerFace(
                    (int.tryParse(minutes.text) ?? 25) * 60,
                    0,
                    'Make time for one thing',
                  ),
                ),
                const SizedBox(height: 32),
                Center(
                  child: Wrap(
                    spacing: 8,
                    children: [
                      for (final n in [25, 40, 60, 90])
                        ChoiceChip(
                          label: Text('$n min'),
                          selected: minutes.text == '$n',
                          onSelected: (_) =>
                              setState(() => minutes.text = '$n'),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: minutes,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Session duration (1–180 minutes)',
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: label,
                  maxLength: 80,
                  decoration: const InputDecoration(
                    labelText: 'What are you working on? (optional)',
                  ),
                ),
                if (mode == 'read') ...[
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: bookId,
                    decoration: const InputDecoration(
                      labelText: 'Book (optional)',
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('No book selected'),
                      ),
                      ...c.data.books
                          .where((b) => !b.archived)
                          .map(
                            (b) => DropdownMenuItem(
                              value: b.id,
                              child: Text(b.title),
                            ),
                          ),
                    ],
                    onChanged: (v) => setState(() => bookId = v),
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () async {
                    final n = int.tryParse(minutes.text);
                    if (n == null || n < 1 || n > 180) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Choose 1–180 whole minutes.'),
                        ),
                      );
                      return;
                    }
                    final o = c.data
                        .onDay(c.today)
                        .where(
                          (o) =>
                              o.habit.id == mode &&
                              o.habit.type == HabitType.duration &&
                              o.result != 'excused',
                        )
                        .firstOrNull;
                    await perform(
                      context,
                      () => c.startTimer(
                        mode: mode,
                        label: label.text.trim().isEmpty
                            ? focusModes[mode]!
                            : label.text.trim(),
                        minutes: n,
                        occurrenceId: o?.id,
                        bookId: mode == 'read' ? bookId : null,
                      ),
                    );
                  },
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Begin focus'),
                ),
              ] else if (!t.review) ...[
                Center(child: Tag(focusModes[t.mode] ?? t.label)),
                const SizedBox(height: 24),
                Text(
                  t.label,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 32),
                Center(
                  child: timerFace(
                    t.target - t.elapsedAt(c.clock()),
                    t.elapsedAt(c.clock()) / t.target,
                    t.anchor == null
                        ? 'Paused · take your time'
                        : 'One thing at a time',
                  ),
                ),
                const SizedBox(height: 32),
                Text(
                  'Recorded against ${prettyDate(t.day, year: true)}',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    FilledButton.icon(
                      onPressed: () => perform(
                        context,
                        t.anchor == null ? c.resumeTimer : c.pauseTimer,
                      ),
                      icon: Icon(
                        t.anchor == null ? Icons.play_arrow : Icons.pause,
                      ),
                      label: Text(t.anchor == null ? 'Resume' : 'Pause'),
                    ),
                    OutlinedButton(
                      onPressed: () => perform(context, c.finishTimer),
                      child: const Text('Finish & review'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: discard,
                  child: const Text('Discard session'),
                ),
              ] else ...[
                const Center(child: Icon(Icons.check_circle_outline, size: 42)),
                const SizedBox(height: 16),
                Text(
                  'A little time, well spent.',
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'Review your actual active time for ${prettyDate(t.day, year: true)}. Time away from the app may be included; adjust it before saving.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: actual,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Actual minutes (up to ${t.target ~/ 60})',
                  ),
                ),
                if (t.bookId != null) ...[
                  const SizedBox(height: 16),
                  TextField(
                    controller: pages,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Pages read'),
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () async {
                    final n = double.tryParse(actual.text),
                        p = int.tryParse(pages.text);
                    if (n == null || !n.isFinite || p == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Enter valid minutes and pages.'),
                        ),
                      );
                      return;
                    }
                    await perform(
                      context,
                      () => c.acceptTimer(
                        (n * 60).round(),
                        pages: t.bookId == null ? 0 : p,
                      ),
                      success: 'Session saved. Your progress is updated.',
                    );
                  },
                  child: const Text('Save session'),
                ),
                TextButton(
                  onPressed: discard,
                  child: const Text('Discard session'),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 28),
        const SectionTitle('Time you made for yourself'),
        Panel(
          padding: 8,
          child: history.isEmpty
              ? const EmptyState(
                  Icons.hourglass_empty_rounded,
                  'Your first session starts here',
                  'Saved sessions will appear here, with real minutes and dates.',
                )
              : Column(
                  children: [
                    for (final s in history.take(50))
                      ListTile(
                        leading: const Icon(Icons.timelapse_rounded),
                        title: Text(s.label),
                        subtitle: Text(
                          '${prettyDate(s.day, year: true)} · ${s.seconds ~/ 60} min ${s.seconds % 60} sec${s.pages > 0 ? ' · ${s.pages} pages' : ''}',
                        ),
                        trailing: IconButton(
                          tooltip: 'Delete session',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () async {
                            if (await confirm(
                                  context,
                                  'Delete this session?',
                                  'This also removes its minutes from the linked habit and its pages from the book.',
                                  action: 'Delete',
                                ) &&
                                context.mounted) {
                              perform(context, () => c.deleteSession(s.id));
                            }
                          },
                        ),
                      ),
                  ],
                ),
        ),
        if (history.length > 50)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              'Showing the latest 50 of ${history.length} sessions. All sessions are included in reports.',
            ),
          ),
      ],
    );
  }

  Future<void> discard() async {
    if (await confirm(
          context,
          'Discard this session?',
          'No minutes will be added to your progress.',
          action: 'Discard',
        ) &&
        mounted) {
      await perform(context, c.discardTimer);
    }
  }

  Widget timerFace(
    int seconds,
    double progress,
    String caption,
  ) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 310),
    child: AspectRatio(
      aspectRatio: 1,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 5,
              strokeCap: StrokeCap.round,
              backgroundColor: Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: .1),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  child: Text(
                    '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}',
                    style: const TextStyle(
                      fontSize: 62,
                      fontWeight: FontWeight.w300,
                      letterSpacing: -2,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  caption,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
