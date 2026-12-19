import 'package:flutter/material.dart';
import 'package:timezone/timezone.dart' as tz;
import '../app/controller.dart';
import '../domain/models.dart';
import 'common.dart';
import 'habit_editor.dart';
import 'more.dart';
import '../services/google_account.dart';

class Onboarding extends StatefulWidget {
  const Onboarding({required this.c, super.key});
  final AppController c;
  @override
  State<Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends State<Onboarding> {
  late String start, zone;
  late List<Habit> habits;
  final selected = <String>{};
  final name = TextEditingController(text: 'My focus challenge');
  final userName = TextEditingController();
  int step = 0;
  String? error;
  bool saving = false;
  @override
  void initState() {
    super.initState();
    zone = widget.c.data.zone;
    userName.text = widget.c.data.userName;
    step = userName.text.trim().isEmpty ? -2 : 0;
    start = widget.c.today;
    habits = defaultHabits(start);
    selected.addAll(habits.map((h) => h.id));
  }

  @override
  void dispose() {
    name.dispose();
    userName.dispose();
    super.dispose();
  }

  Future<void> startChallenge() async {
    if (name.text.trim().isEmpty || selected.isEmpty) {
      setState(
        () =>
            error = 'Give your challenge a name and choose at least one habit.',
      );
      return;
    }
    setState(() => saving = true);
    for (final h in habits) {
      h.from = start;
    }
    final ok = await perform(
      context,
      () => widget.c.startChallenge(
        name.text,
        start,
        zone,
        habits.where((h) => selected.contains(h.id)).toList(),
      ),
    );
    if (mounted && !ok) setState(() => saving = false);
  }

  void nextFromName() {
    if (userName.text.trim().isEmpty) {
      setState(() => error = 'Please enter your name.');
      return;
    }
    setState(() {
      error = null;
      step = -1;
    });
  }

  Future<void> continueFromGreeting() async {
    final ok = await perform(
      context,
      () => widget.c.saveUserName(userName.text),
    );
    if (ok && mounted) setState(() => step = 0);
  }

  @override
  Widget build(BuildContext context) {
    if (step < 0) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(
                      Icons.track_changes_rounded,
                      size: 56,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 32),
                    if (step == -2) ...[
                      Text(
                        'Welcome to FOCUS 360',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'What should we call you?',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),
                      TextField(
                        controller: userName,
                        autofocus: true,
                        textCapitalization: TextCapitalization.words,
                        maxLength: 80,
                        textInputAction: TextInputAction.done,
                        decoration: const InputDecoration(
                          labelText: 'Your name',
                        ),
                        onSubmitted: (_) => nextFromName(),
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: nextFromName,
                        child: const Text('Next'),
                      ),
                      if (googleAccount.available) ...[
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: saving
                              ? null
                              : () async {
                                  setState(() => saving = true);
                                  try {
                                    final account = await googleAccount
                                        .signIn();
                                    if (mounted) {
                                      setState(() {
                                        userName.text =
                                            account.displayName ??
                                            userName.text;
                                        error = null;
                                      });
                                    }
                                  } catch (_) {
                                    if (mounted) {
                                      setState(
                                        () => error =
                                            'Google sign-in did not finish. Check your Firebase setup or try again.',
                                      );
                                    }
                                  } finally {
                                    if (mounted) setState(() => saving = false);
                                  }
                                },
                          icon: const Icon(Icons.account_circle_outlined),
                          label: const Text('Sign in with Google'),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Google sign-in is optional. Your routine stays on this device until cloud sync is added.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12),
                        ),
                      ],
                    ] else ...[
                      Text(
                        'Hai ${userName.text.trim()},\nlet’s grow together.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        '— Amar',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 48),
                      FilledButton(
                        onPressed: continueFromGreeting,
                        child: Text(
                          widget.c.data.onboarded
                              ? 'Continue to my routine'
                              : 'Create my routine',
                        ),
                      ),
                    ],
                    if (error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Text(
                          error!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 840),
            child: ListView(
              padding: const EdgeInsets.all(28),
              children: [
                const SizedBox(height: 24),
                Row(
                  children: [
                    Icon(
                      Icons.track_changes_rounded,
                      size: 32,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'FOCUS 360',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2,
                      ),
                    ),
                    const Spacer(),
                    Tag('STEP ${step + 1} OF 2'),
                  ],
                ),
                const SizedBox(height: 52),
                PageHeading(
                  'A little better, every day',
                  step == 0
                      ? 'Make room for what matters.'
                      : 'Your routine. Your rhythm.',
                  step == 0
                      ? 'Build a routine that fits your life. Start small, stay curious, and show up.'
                      : 'Keep what works for you. Edit any goal or schedule before you begin.',
                ),
                if (step == 0)
                  Panel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          controller: name,
                          maxLength: 80,
                          decoration: const InputDecoration(
                            labelText: 'Challenge name',
                          ),
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed: () async {
                            final d = await pickDate(
                              context,
                              start,
                              first: widget.c.today,
                            );
                            if (d != null) setState(() => start = d);
                          },
                          icon: const Icon(Icons.calendar_today_outlined),
                          label: Text(
                            'Starts ${prettyDate(start, year: true)}',
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No end date. Keep going for as long as you like.',
                        ),
                        const SizedBox(height: 20),
                        DropdownButtonFormField<String>(
                          initialValue: zone,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Challenge timezone',
                          ),
                          items: tz.timeZoneDatabase.locations.keys
                              .where((z) => z.contains('/') || z == 'UTC')
                              .map(
                                (z) => DropdownMenuItem(
                                  value: z,
                                  child: Text(
                                    z,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) => setState(() => zone = v!),
                        ),
                        const SizedBox(height: 24),
                        FilledButton.icon(
                          onPressed: () {
                            if (name.text.trim().isEmpty) {
                              setState(() => error = 'Enter a challenge name.');
                              return;
                            }
                            setState(() {
                              step = 1;
                              error = null;
                            });
                          },
                          icon: const Icon(Icons.arrow_forward),
                          label: const Text('Make it mine'),
                        ),
                      ],
                    ),
                  )
                else ...[
                  Panel(
                    padding: 8,
                    child: Column(
                      children: [
                        for (final h in habits)
                          ListTile(
                            leading: Checkbox(
                              value: selected.contains(h.id),
                              onChanged: (v) => setState(
                                () => v!
                                    ? selected.add(h.id)
                                    : selected.remove(h.id),
                              ),
                            ),
                            title: Text(h.name),
                            subtitle: Text(
                              '${clockText(h.minute)} · ${h.goal}',
                            ),
                            trailing: IconButton(
                              tooltip: 'Edit ${h.name}',
                              icon: const Icon(Icons.tune_rounded),
                              onPressed: () => editHabit(
                                context,
                                h,
                                today: start,
                                existing: true,
                                setup: true,
                                onSave: (updated, _) async {
                                  setState(
                                    () => habits[habits.indexOf(h)] = updated,
                                  );
                                },
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    '${selected.length} habits selected · You can change these anytime.',
                  ),
                  TextButton.icon(
                    onPressed: () => editHabit(
                      context,
                      Habit(
                        id: newId(),
                        name: '',
                        type: HabitType.checkbox,
                        category: 'Custom',
                        target: 1,
                        minute: 540,
                        from: start,
                      ),
                      today: start,
                      setup: true,
                      onSave: (h, _) async {
                        setState(() {
                          habits.add(h);
                          selected.add(h.id);
                        });
                      },
                    ),
                    icon: const Icon(Icons.add),
                    label: const Text('Add your own habit'),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: saving ? null : startChallenge,
                    icon: const Icon(Icons.arrow_forward),
                    label: Text(
                      saving
                          ? 'Creating your challenge…'
                          : 'Start my challenge',
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() => step = 0),
                    child: const Text('Back to challenge settings'),
                  ),
                ],
                if (error != null)
                  Text(
                    error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                const SizedBox(height: 28),
                TextButton(
                  onPressed: () => MorePage(c: widget.c).restore(context),
                  child: const Text('Already have a backup? Restore it'),
                ),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.lock_outline, size: 15),
                    SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'No account. No ads. Your progress stays on this device.',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
