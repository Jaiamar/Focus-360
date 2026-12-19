import 'package:flutter/material.dart';
import '../app/controller.dart';

class AppTour extends StatefulWidget {
  const AppTour({required this.c, super.key});
  final AppController c;

  @override
  State<AppTour> createState() => _AppTourState();
}

class _AppTourState extends State<AppTour> {
  int step = 0;
  bool closing = false;

  static const pages = [
    (
      Icons.waving_hand_outlined,
      'Welcome to FOCUS 360',
      'Your routine is yours to shape. Here is a quick look at the main parts of the app.',
    ),
    (
      Icons.grid_view_rounded,
      'Today',
      'See what is planned today. Tap the circle to finish a habit, or open it to record more detail.',
    ),
    (
      Icons.check_circle_outline_rounded,
      'Habits',
      'Add, edit, schedule, and remove habits. Set reminders at the times that work for you.',
    ),
    (
      Icons.timelapse_rounded,
      'Focus',
      'Start a focus session and keep track of the time you spend on a task.',
    ),
    (
      Icons.bar_chart_rounded,
      'Progress',
      'See completed and missed habits by day. Tap a habit for its calendar, or export a date range.',
    ),
    (
      Icons.tune_rounded,
      'More and Settings',
      'Find your journal, backups, notifications, and distraction app screen time. You can reopen this tour here.',
    ),
  ];

  Future<void> finish() async {
    if (closing) return;
    setState(() => closing = true);
    try {
      await widget.c.change((d) => d.tourSeen = true);
    } catch (_) {
      if (mounted) setState(() => closing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final page = pages[step];
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'APP TOUR  ${step + 1} / ${pages.length}',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 28),
                  Icon(
                    page.$1,
                    size: 72,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 32),
                  Text(
                    page.$2,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    page.$3,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 48),
                  FilledButton(
                    onPressed: closing
                        ? null
                        : step == pages.length - 1
                        ? finish
                        : () => setState(() => step++),
                    child: Text(
                      step == pages.length - 1
                          ? 'Start using FOCUS 360'
                          : 'Next',
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (step > 0)
                    TextButton(
                      onPressed: closing ? null : () => setState(() => step--),
                      child: const Text('Back'),
                    ),
                  TextButton(
                    onPressed: closing ? null : finish,
                    child: const Text('Skip tour'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
