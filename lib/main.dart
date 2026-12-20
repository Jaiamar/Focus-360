import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:go_router/go_router.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'app/controller.dart';
import 'data/database.dart';
import 'domain/models.dart';
import 'services/reminders.dart';
import 'services/instagram_usage.dart';
import 'services/google_account.dart';
import 'ui/theme.dart';
import 'ui/onboarding.dart';
import 'ui/today.dart';
import 'ui/habits.dart';
import 'ui/focus.dart';
import 'ui/progress.dart';
import 'ui/more.dart';
import 'ui/app_tour.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tzdata.initializeTimeZones();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'Roboto',
    ], await rootBundle.loadString('assets/fonts/LICENSE.txt'));
  });
  runApp(const Bootstrap());
}

class Bootstrap extends StatefulWidget {
  const Bootstrap({super.key});
  @override
  State<Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<Bootstrap> {
  AppController? controller;
  String? error;
  AppDatabase? db;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() => error = null);
    try {
      await db?.close();
      db = AppDatabase();
      final c = AppController(db!);
      await c.load();
      if (!c.data.onboarded) {
        try {
          final local = await FlutterTimezone.getLocalTimezone();
          tz.getLocation(local.identifier);
          c.data.zone = local.identifier;
        } catch (_) {
          c.data.zone = 'Asia/Kolkata';
        }
      }
      if (mounted) setState(() => controller = c);
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        unawaited(
          googleAccount.initialize().catchError((_) {
            // Google services must never hold up the local routine.
          }),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => error =
              'Your local data could not be opened. Nothing has been deleted. Close other copies of the app and retry.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (controller != null) {
      return ProviderScope(
        overrides: [controllerProvider.overrideWithValue(controller!)],
        child: const Focus30App(),
      );
    }
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: appTheme(Brightness.dark),
      home: Scaffold(
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: error == null
                ? const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.track_changes_rounded, size: 56),
                      SizedBox(height: 16),
                      Text(
                        'FOCUS 360',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 3,
                        ),
                      ),
                    ],
                  )
                : Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.storage_outlined, size: 40),
                        const SizedBox(height: 20),
                        Text(error!, textAlign: TextAlign.center),
                        const SizedBox(height: 24),
                        FilledButton(
                          onPressed: load,
                          child: const Text('Retry'),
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

class Focus30App extends ConsumerStatefulWidget {
  const Focus30App({super.key});
  @override
  ConsumerState<Focus30App> createState() => _Focus30AppState();
}

class _Focus30AppState extends ConsumerState<Focus30App>
    with WidgetsBindingObserver {
  late final GoRouter router;
  Timer? midnightCheck;
  String? lastDay;
  String? reminderSignature;
  String? instagramSignature;
  late final AppController c;
  @override
  void initState() {
    super.initState();
    c = ref.read(controllerProvider);
    WidgetsBinding.instance.addObserver(this);
    router = GoRouter(
      initialLocation: '/today',
      routes: [
        GoRoute(path: '/', redirect: (_, _) => '/today'),
        GoRoute(
          path: '/:section',
          builder: (context, state) => ListenableBuilder(
            listenable: c,
            builder: (_, _) => AppShell(
              c: c,
              section: state.pathParameters['section'] ?? 'today',
            ),
          ),
        ),
      ],
    );
    c.addListener(scheduleReminders);
    c.addListener(scheduleInstagram);
    googleAccount.addListener(refreshGoogleUi);
    midnightCheck = Timer.periodic(
      const Duration(minutes: 1),
      (_) => refresh(),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => refresh());
  }

  void scheduleReminders() {
    if (c.busy) return;
    final signature =
        '${c.data.reminders}/${c.data.zone}/${c.data.habits.map((h) => '${h.id}:${h.name}:${h.minute}:${h.reminder}:${h.weekdays}:${h.from}:${h.until}').join(',')}/${c.data.occurrences.where((o) => o.day.compareTo(c.today) >= 0 && o.day.compareTo(shiftDay(c.today, 6)) <= 0).map((o) => '${o.id}:${c.data.complete(o)}:${o.result}:${o.habit.reminder}:${o.habit.minute}').join(',')}';
    if (reminderSignature == signature) return;
    reminderSignature = signature;
    reminders.reconcile(c.data, c.clock()).catchError((_) {
      reminderSignature = null;
    });
  }

  void refreshGoogleUi() {
    if (mounted) setState(() {});
  }

  void scheduleInstagram() {
    if (c.busy || !instagramUsage.supported) return;
    final signature =
        '${c.data.instagramAlerts}/${c.data.instagramLimitMinutes}/${c.data.distractionApps}';
    if (instagramSignature == signature) return;
    instagramSignature = signature;
    instagramUsage
        .configure(
          c.data.instagramAlerts,
          c.data.instagramLimitMinutes,
          apps: c.data.distractionApps,
        )
        .catchError((_) => instagramSignature = null);
  }

  Future<void> refresh() async {
    if (!c.data.onboarded || c.busy) return;
    final day = c.today;
    if (day != lastDay) {
      lastDay = day;
      try {
        await c.ensureDates();
        c.refreshDisplay();
      } catch (_) {
        lastDay = null;
      }
    }
    scheduleReminders();
    scheduleInstagram();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      reminderSignature = null;
      instagramSignature = null;
      refresh();
      if (c.data.instagramAlerts) instagramUsage.checkNow().catchError((_) {});
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    c.removeListener(scheduleReminders);
    c.removeListener(scheduleInstagram);
    googleAccount.removeListener(refreshGoogleUi);
    midnightCheck?.cancel();
    router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (_, _) => MaterialApp.router(
      title: 'FOCUS 360',
      debugShowCheckedModeBanner: false,
      theme: appTheme(Brightness.light),
      darkTheme: appTheme(Brightness.dark),
      themeMode: switch (c.data.theme) {
        'dark' => ThemeMode.dark,
        'light' => ThemeMode.light,
        _ => ThemeMode.system,
      },
      routerConfig: router,
    ),
  );
}

const destinations = [
  ('Today', Icons.grid_view_rounded, 'today'),
  ('Habits', Icons.check_circle_outline_rounded, 'habits'),
  ('Focus', Icons.timelapse_rounded, 'focus'),
  ('Progress', Icons.bar_chart_rounded, 'progress'),
  ('More', Icons.tune_rounded, 'more'),
];

class AppShell extends StatelessWidget {
  const AppShell({required this.c, required this.section, super.key});
  final AppController c;
  final String section;
  @override
  Widget build(BuildContext context) {
    if (!c.data.onboarded || c.data.userName.trim().isEmpty) {
      return Onboarding(c: c);
    }
    if (!c.data.tourSeen) return AppTour(c: c);
    final index = destinations.indexWhere((d) => d.$3 == section),
        selected = index < 0 ? 0 : index;
    final page = switch (selected) {
      0 => TodayPage(c: c),
      1 => HabitsPage(c: c),
      2 => FocusPage(c: c),
      3 => ProgressPage(c: c),
      _ => MorePage(c: c),
    };
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    return UsagePermissionGate(
      c: c,
      child: NotificationPermissionGate(
        c: c,
        child: Scaffold(
          body: SafeArea(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (wide)
                  Container(
                    width: 230,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      border: Border(
                        right: BorderSide(
                          color: Theme.of(context).colorScheme.outlineVariant,
                        ),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 32,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          brand(context),
                          const SizedBox(height: 56),
                          const Padding(
                            padding: EdgeInsets.only(left: 16, bottom: 18),
                            child: Text(
                              'YOUR PRACTICE',
                              style: TextStyle(
                                fontSize: 10,
                                letterSpacing: 2,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          for (var i = 0; i < destinations.length; i++)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                selected: selected == i,
                                selectedTileColor: Theme.of(
                                  context,
                                ).colorScheme.primary.withValues(alpha: .1),
                                leading: Icon(destinations[i].$2, size: 21),
                                title: Text(
                                  destinations[i].$1,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                onTap: () =>
                                    context.go('/${destinations[i].$3}'),
                              ),
                            ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).colorScheme.primary.withValues(alpha: .06),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.eco_outlined,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'Grow at your pace.',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Small steps. A little more intention. Every day.',
                                  style: TextStyle(fontSize: 12, height: 1.7),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 22),
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.lock_outline, size: 12),
                              SizedBox(width: 6),
                              Text(
                                'LOCAL & PRIVATE',
                                style: TextStyle(
                                  fontSize: 9,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                Expanded(
                  child: Column(
                    children: [
                      if (!wide)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(22, 16, 14, 12),
                          child: Row(
                            children: [
                              brand(context),
                              const Spacer(),
                              IconButton(
                                tooltip: 'Settings',
                                onPressed: () => context.go('/more'),
                                icon: const Icon(Icons.settings_outlined),
                              ),
                            ],
                          ),
                        ),
                      if (c.busy) const LinearProgressIndicator(minHeight: 2),
                      if (c.data.timer != null && selected != 2)
                        Material(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          child: InkWell(
                            onTap: () => context.go('/focus'),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 12,
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.timelapse, size: 18),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      '${c.data.timer!.label} · ${c.data.timer!.review ? 'Ready to review' : 'Session in progress'}',
                                    ),
                                  ),
                                  const Text('Open →'),
                                ],
                              ),
                            ),
                          ),
                        ),
                      Expanded(
                        child: SingleChildScrollView(
                          key: PageStorageKey(section),
                          padding: EdgeInsets.fromLTRB(
                            wide ? 44 : 20,
                            wide ? 42 : 20,
                            wide ? 44 : 20,
                            40,
                          ),
                          child: Align(
                            alignment: Alignment.topCenter,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 1140),
                              child: page,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: wide
              ? null
              : NavigationBar(
                  selectedIndex: selected,
                  onDestinationSelected: (i) =>
                      context.go('/${destinations[i].$3}'),
                  destinations: destinations
                      .map(
                        (d) => NavigationDestination(
                          icon: Icon(d.$2),
                          label: d.$1,
                        ),
                      )
                      .toList(),
                ),
        ),
      ),
    );
  }

  Widget brand(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(
        Icons.track_changes_rounded,
        color: Theme.of(context).colorScheme.primary,
        size: 30,
      ),
      const SizedBox(width: 10),
      const Text(
        'FOCUS 360',
        style: TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 18,
          letterSpacing: 2,
        ),
      ),
    ],
  );
}

class UsagePermissionGate extends StatefulWidget {
  const UsagePermissionGate({required this.c, required this.child, super.key});
  final AppController c;
  final Widget child;
  @override
  State<UsagePermissionGate> createState() => _UsagePermissionGateState();
}

class _UsagePermissionGateState extends State<UsagePermissionGate> {
  bool asking = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => ask());
  }

  @override
  void didUpdateWidget(UsagePermissionGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) => ask());
  }

  Future<void> ask() async {
    if (!mounted ||
        asking ||
        !instagramUsage.supported ||
        !widget.c.data.notificationPrompted ||
        widget.c.data.usagePrompted ||
        !widget.c.data.onboarded) {
      return;
    }
    asking = true;
    final allow = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Track a distraction app?'),
        content: const Text(
          'FOCUS 360 can show how long you use an app you choose. Android Usage Access is needed. Your app usage stays on this phone, and this is optional.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Open Usage Access'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    try {
      await widget.c.change((d) => d.usagePrompted = true);
      if (allow == true) await instagramUsage.openUsageSettings();
    } finally {
      asking = false;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class NotificationPermissionGate extends StatefulWidget {
  const NotificationPermissionGate({
    required this.c,
    required this.child,
    super.key,
  });
  final AppController c;
  final Widget child;

  @override
  State<NotificationPermissionGate> createState() =>
      _NotificationPermissionGateState();
}

class _NotificationPermissionGateState
    extends State<NotificationPermissionGate> {
  bool asking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => ask());
  }

  @override
  void didUpdateWidget(NotificationPermissionGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) => ask());
  }

  Future<void> ask() async {
    if (!mounted ||
        asking ||
        !reminders.supported ||
        widget.c.data.notificationPrompted ||
        !widget.c.data.onboarded) {
      return;
    }
    asking = true;
    final allow = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Stay on time with your habits?'),
        content: const Text(
          'Allow notifications to get an alert when each habit is scheduled. Quiet hours will be off by default; you can set them or turn individual alerts off in Settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Allow notifications'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    try {
      await widget.c.change((d) => d.notificationPrompted = true);
      if (allow == true && await reminders.requestPermission()) {
        await widget.c.change((d) {
          d.reminders = true;
          d.quietStart = 0;
          d.quietEnd = 0;
          for (final habit in d.habits) {
            habit.reminder = true;
          }
          for (final occurrence in d.occurrences.where(
            (o) => o.day.compareTo(widget.c.today) >= 0,
          )) {
            occurrence.habit.reminder = true;
          }
        });
      }
    } finally {
      asking = false;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
