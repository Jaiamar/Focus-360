import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../app/controller.dart';
import '../data/backup.dart';
import '../domain/models.dart';
import '../services/exports.dart';
import '../services/reminders.dart';
import '../services/instagram_usage.dart';
import '../services/google_account.dart';
import '../services/drive_sync.dart';
import 'common.dart';
import 'journal.dart';
import 'reading.dart';

class MorePage extends StatelessWidget {
  const MorePage({required this.c, super.key});
  final AppController c;
  Future<void> backup(BuildContext context) async {
    if (!await confirm(
      context,
      'Create a full backup?',
      'This readable JSON file includes your private journal, notes, habits and history. Store it somewhere you trust.',
      action: 'Export backup',
    )) {
      return;
    }
    if (context.mounted) {
      await perform(context, () async {
        await Exports.save(
          'focus360_backup_${c.today}.json',
          'json',
          Uint8List.fromList(utf8.encode(exportBackup(c.data))),
        );
      });
    }
  }

  Future<void> restore(BuildContext context) async {
    if (c.data.timer != null) {
      await perform(
        context,
        () async => throw StateError(
          'Save or discard the active timer before restoring.',
        ),
      );
      return;
    }
    await perform(context, () async {
      final picked = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      if (picked == null) return;
      if (await picked.xFile.length() > 20 * 1024 * 1024) {
        throw const FormatException('Backup exceeds the 20 MB limit.');
      }
      final bytes = await picked.readAsBytes();
      final candidate = importBackup(utf8.decode(bytes));
      if (!context.mounted) return;
      final ok = await confirm(
        context,
        'Replace local data?',
        'Validated backup: ${candidate.habits.length} habits, ${candidate.sessions.length} sessions, ${candidate.reflections.length} reflections. This replaces all current local data. Export your current data first if you need to keep it.',
        action: 'Replace & restore',
      );
      if (ok) {
        await c.replace(candidate);
        await c.ensureDates();
        await reminders.reconcile(c.data, c.clock());
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Backup restored.')));
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const PageHeading(
        'Make yourself at home',
        'A space that is yours.',
        'Your preferences, private reflections, and data.',
      ),
      Panel(
        padding: 8,
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.edit_note),
              title: const Text('Daily reflection'),
              subtitle: const Text('A quiet space to check in with yourself'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => openJournal(context, c, c.today),
            ),
            ListTile(
              leading: const Icon(Icons.menu_book_outlined),
              title: const Text('Reading library'),
              subtitle: Text(
                '${c.data.books.where((b) => !b.archived).length} books on your shelf',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => openReading(context, c),
            ),
            if (c.data.reflections.isNotEmpty)
              ExpansionTile(
                key: const PageStorageKey('reflection-history'),
                leading: const Icon(Icons.history),
                title: const Text('Reflection history'),
                children: [
                  for (final r
                      in (c.data.reflections.toList()
                        ..sort((a, b) => b.day.compareTo(a.day))))
                    ListTile(
                      title: Text(prettyDate(r.day, year: true)),
                      subtitle: Text(r.saved ? 'Saved reflection' : 'Draft'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => openJournal(context, c, r.day),
                    ),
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
            const SectionTitle('Your preferences'),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.privacy_tip_outlined),
              title: const Text('Privacy policy'),
              subtitle: const Text('How FOCUS 360 handles your data'),
              trailing: const Icon(Icons.open_in_new),
              onTap: () => showDialog<void>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Privacy policy'),
                  content: const SingleChildScrollView(
                    child: Text(
                      'Your habits, progress, focus sessions, reading records and reflections are stored on this device. Google sign-in is optional and is used to authorize Google Drive sync. Sync is manual and stores a copy, including private journal text, in your Google Drive app data folder. FOCUS 360 does not separately encrypt that copy.\n\n'
                      'If you enable distraction tracking, Android Usage Access lets FOCUS 360 read usage duration for apps you select. It is processed on this device and is not uploaded. Habit and usage alerts are local notifications.\n\n'
                      'Reset removes local records but does not remove Drive copies or exported backups. You can revoke Usage Access in Android settings and remove Drive data in your Google Account. Google processes sign-in and Drive requests under its own privacy terms.\n\n'
                      'The complete policy is available at the link below.',
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () async {
                        final opened = await launchUrl(
                          Uri.parse(
                            'https://github.com/Jaiamar/Focus-360/blob/main/PRIVACY_POLICY.md',
                          ),
                          mode: LaunchMode.externalApplication,
                        );
                        if (!opened && context.mounted) {
                          showBriefFeedback(
                            context,
                            'Could not open the policy. Please try again.',
                          );
                        }
                      },
                      child: const Text('Read full policy'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Close'),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.help_outline),
              title: const Text('App tour'),
              subtitle: const Text('See how FOCUS 360 works'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => c.change((d) => d.tourSeen = false),
            ),
            const Divider(),
            if (googleAccount.available) ...[
              ListenableBuilder(
                listenable: googleAccount,
                builder: (context, _) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.account_circle_outlined),
                  title: Text(
                    googleAccount.user == null
                        ? 'Sign in with Google'
                        : googleAccount.user?.displayName ?? 'Google account',
                  ),
                  subtitle: Text(
                    googleAccount.user == null
                        ? 'Optional account for Google Drive sync'
                        : googleAccount.user?.email ?? '',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: Text(
                        googleAccount.user == null
                            ? 'Google sign-in'
                            : 'Google account',
                      ),
                      content: Text(
                        googleAccount.user == null
                            ? 'Sign in with Google to use Drive sync. Your app name stays as you entered it.'
                            : 'Signing out keeps your local habits and progress on this phone.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                        FilledButton(
                          onPressed: () async {
                            final ok = await perform(
                              context,
                              googleAccount.user == null
                                  ? () async {
                                      await googleAccount.signIn();
                                    }
                                  : googleAccount.signOut,
                            );
                            if (ok && context.mounted) Navigator.pop(context);
                          },
                          child: Text(
                            googleAccount.user == null ? 'Sign in' : 'Sign out',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.cloud_sync_outlined),
                title: const Text('Google Drive sync'),
                subtitle: const Text(
                  'Sync this phone with your private Drive copy',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showDialog<void>(
                  context: context,
                  builder: (_) => DriveSyncEditor(c: c),
                ),
              ),
              const Divider(),
            ],
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.person_outline),
              title: const Text('Your name'),
              subtitle: Text(c.data.userName),
              trailing: const Icon(Icons.edit_outlined),
              onTap: () => showDialog(
                context: context,
                builder: (_) => NameEditor(c: c),
              ),
            ),
            const Divider(),
            DropdownButtonFormField<String>(
              initialValue: c.data.theme,
              decoration: const InputDecoration(labelText: 'Appearance'),
              items: const [
                DropdownMenuItem(value: 'system', child: Text('Follow device')),
                DropdownMenuItem(value: 'light', child: Text('Light')),
                DropdownMenuItem(value: 'dark', child: Text('Dark')),
              ],
              onChanged: (v) =>
                  perform(context, () => c.change((d) => d.theme = v!)),
            ),
            const SizedBox(height: 20),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.public),
              title: const Text('Challenge timezone'),
              subtitle: Text(
                '${c.data.zone}\nDate attribution stays fixed when you travel.',
              ),
            ),
            const Divider(),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.notifications_none),
              title: const Text('Habit notifications'),
              subtitle: Text(
                c.data.reminders
                    ? 'At scheduled times · quiet hours respected'
                    : 'Off · always optional',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showDialog(
                context: context,
                builder: (_) => ReminderEditor(c: c),
              ),
            ),
            const Divider(),
            if (instagramUsage.supported) ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.hourglass_bottom_outlined),
                title: const Text('Distraction app time'),
                subtitle: Text(
                  '${c.data.distractionApps.length} apps · ${c.data.instagramAlerts ? '${c.data.instagramLimitMinutes} minute alerts' : 'alerts off'}',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showDialog(
                  context: context,
                  builder: (_) => InstagramAlertEditor(c: c),
                ),
              ),
              const Divider(),
            ],
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.flag_outlined),
              title: Text(c.data.activeChallenge?.name ?? 'Your next chapter'),
              subtitle: Text(
                c.data.activeChallenge == null
                    ? 'Start a challenge'
                    : 'Started ${prettyDate(c.data.activeChallenge!.start, year: true)} · ongoing',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showDialog(
                context: context,
                builder: (_) => ChallengeEditor(c: c),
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
            const SectionTitle('Your data belongs to you'),
            const Text(
              'Your routine and reflections are stored locally. No account, analytics or cloud sync. Uninstalling the app or clearing browser storage can erase your data. Export a backup to keep a copy.',
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                OutlinedButton.icon(
                  onPressed: () => backup(context),
                  icon: const Icon(Icons.file_download_outlined),
                  label: const Text('Full backup'),
                ),
                OutlinedButton.icon(
                  onPressed: () => restore(context),
                  icon: const Icon(Icons.settings_backup_restore),
                  label: const Text('Restore backup'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: () async {
                if (!await confirm(
                  context,
                  'Reset FOCUS 360?',
                  'This deletes your name, challenges, habits, progress, sessions, books, reflections and settings, then returns to setup. Reminders will be canceled. Exported copies remain wherever you saved them. This cannot be undone.',
                  action: 'Reset app',
                )) {
                  return;
                }
                if (context.mounted) {
                  await perform(context, () async {
                    await reminders.cancel();
                    await instagramUsage.configure(false, 60);
                    await c.resetApp();
                  });
                }
              },
              icon: Icon(
                Icons.delete_outline,
                color: Theme.of(context).colorScheme.error,
              ),
              label: Text(
                'Reset app',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      Center(
        child: Column(
          children: [
            const Text(
              'FOCUS 360',
              style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 2),
            ),
            const SizedBox(height: 8),
            const Text(
              'Build better habits. Make room for life.',
              style: TextStyle(fontSize: 12),
            ),
            TextButton(
              onPressed: () => showLicensePage(
                context: context,
                applicationName: 'FOCUS 360',
                applicationVersion: '1.6.2',
              ),
              child: const Text('Open-source licenses'),
            ),
          ],
        ),
      ),
    ],
  );
}

class ReminderEditor extends StatefulWidget {
  const ReminderEditor({required this.c, super.key});
  final AppController c;
  @override
  State<ReminderEditor> createState() => _ReminderEditorState();
}

class _ReminderEditorState extends State<ReminderEditor> {
  late TextEditingController start, end;
  late bool enabled;
  late Set<String> selected;
  bool saving = false;
  @override
  void initState() {
    super.initState();
    start = TextEditingController(text: clockText(widget.c.data.quietStart));
    end = TextEditingController(text: clockText(widget.c.data.quietEnd));
    enabled = widget.c.data.reminders;
    selected = widget.c.data.habits
        .where((h) => h.reminder)
        .map((h) => h.id)
        .toSet();
  }

  @override
  void dispose() {
    start.dispose();
    end.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => EditorDialog(
    title: 'Gentle reminders',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          reminders.supported
              ? 'Each selected habit can alert you at its scheduled time. Alerts may arrive a little late on some devices.'
              : 'Reminders are available in the Android and iOS app. Tracking works here without them.',
        ),
        const SizedBox(height: 12),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Enable reminders'),
          value: enabled,
          onChanged: reminders.supported
              ? (v) => setState(() => enabled = v)
              : null,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: start,
          decoration: const InputDecoration(
            labelText: 'Quiet hours begin (HH:mm)',
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: end,
          decoration: const InputDecoration(
            labelText: 'Quiet hours end (HH:mm)',
          ),
        ),
        const SizedBox(height: 16),
        const Text('Habits that can notify you'),
        for (final h in widget.c.data.habits.where((h) => h.until == null))
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(h.name),
            subtitle: Text(clockText(h.minute)),
            value: selected.contains(h.id),
            onChanged: (v) =>
                setState(() => v! ? selected.add(h.id) : selected.remove(h.id)),
          ),
        const SizedBox(height: 16),
        const Text(
          'Set the same start and end time to turn quiet hours off. Habit alerts are scheduled 7 days ahead and refreshed when you open the app. They are not alarm-clock alerts.',
          style: TextStyle(fontSize: 12),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: reminders.supported
              ? () => perform(context, () async {
                  if (!await reminders.requestPermission()) {
                    throw StateError(
                      'Allow notifications in Android settings first.',
                    );
                  }
                  await reminders.showTest();
                })
              : null,
          icon: const Icon(Icons.notifications_active_outlined),
          label: const Text('Send test notification'),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: saving
              ? null
              : () async {
                  final s = parseClock(start.text), e = parseClock(end.text);
                  if (s == null || e == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Enter valid quiet hours.')),
                    );
                    return;
                  }
                  setState(() => saving = true);
                  if (enabled && selected.isEmpty) {
                    selected.addAll(
                      widget.c.data.habits
                          .where((h) => h.until == null)
                          .map((h) => h.id),
                    );
                  }
                  final ok = await perform(context, () async {
                    if (enabled && !await reminders.requestPermission()) {
                      throw StateError(
                        'Notifications were not allowed. Tracking still works; you can enable permission in device settings.',
                      );
                    }
                    await widget.c.change((d) {
                      d.reminders = enabled;
                      d.quietStart = s;
                      d.quietEnd = e;
                      for (final h in d.habits) {
                        h.reminder = selected.contains(h.id);
                        for (final o in d.occurrences.where(
                          (o) =>
                              o.habit.id == h.id &&
                              o.day.compareTo(widget.c.today) >= 0,
                        )) {
                          o.habit.reminder = h.reminder;
                        }
                      }
                    });
                    await reminders.reconcile(widget.c.data, widget.c.clock());
                  });
                  if (mounted) {
                    setState(() => saving = false);
                    if (ok && context.mounted) Navigator.pop(context);
                  }
                },
          child: const Text('Save reminders'),
        ),
      ],
    ),
  );
}

class InstagramAlertEditor extends StatefulWidget {
  const InstagramAlertEditor({required this.c, super.key});
  final AppController c;

  @override
  State<InstagramAlertEditor> createState() => _InstagramAlertEditorState();
}

class _InstagramAlertEditorState extends State<InstagramAlertEditor>
    with WidgetsBindingObserver {
  late bool enabled;
  late int limitMinutes;
  late List<Map<String, String>> selected;
  List<Map<String, String>> apps = [];
  bool access = false;
  Map<String, int> usedToday = {};
  bool saving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    enabled = widget.c.data.instagramAlerts;
    limitMinutes = widget.c.data.instagramLimitMinutes;
    selected = widget.c.data.distractionApps
        .map((a) => Map<String, String>.from(a))
        .toList();
    loadApps();
    refreshAccess();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) refreshAccess();
  }

  Future<void> refreshAccess() async {
    final granted = await instagramUsage.hasAccess();
    final minutes = <String, int>{};
    if (granted) {
      for (final app in selected) {
        final packageName = app['package']!;
        minutes[packageName] = await instagramUsage.minutesToday(packageName);
      }
    }
    if (mounted) {
      setState(() {
        access = granted;
        usedToday = minutes;
      });
    }
  }

  Future<void> loadApps() async {
    final installed = await instagramUsage.installedApps();
    if (mounted) setState(() => apps = installed);
  }

  @override
  Widget build(BuildContext context) => EditorDialog(
    title: 'Distraction app time',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Add apps to see their screen time today. You can also get a separate alert when each app reaches your daily limit.',
        ),
        const SizedBox(height: 12),
        if (apps.isEmpty)
          const Text('Loading installed apps…')
        else if (apps.any(
          (a) => !selected.any((s) => s['package'] == a['package']),
        ))
          DropdownButtonFormField<String>(
            key: ValueKey(selected.length),
            initialValue: null,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Add a distraction app',
            ),
            items: [
              for (final app in apps.where(
                (a) => !selected.any((s) => s['package'] == a['package']),
              ))
                DropdownMenuItem(
                  value: app['package'],
                  child: Text(
                    app['name'] ?? 'App',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (value) {
              final selected = apps.firstWhere((a) => a['package'] == value);
              setState(() {
                this.selected.add(selected);
              });
              refreshAccess();
            },
          ),
        for (final app in selected)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(app['name'] ?? 'App'),
            subtitle: Text(
              access
                  ? '${usedToday[app['package']] ?? 0} minutes today'
                  : 'Usage Access needed',
            ),
            trailing: IconButton(
              tooltip: 'Remove ${app['name'] ?? 'app'}',
              icon: const Icon(Icons.close),
              onPressed: () => setState(
                () =>
                    selected.removeWhere((a) => a['package'] == app['package']),
              ),
            ),
          ),
        const SizedBox(height: 12),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Alert me at the daily limit'),
          value: enabled,
          onChanged: (value) => setState(() => enabled = value),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<int>(
          initialValue: limitMinutes,
          decoration: const InputDecoration(labelText: 'Daily alert after'),
          items: const [
            DropdownMenuItem(value: 30, child: Text('30 minutes')),
            DropdownMenuItem(value: 60, child: Text('1 hour (default)')),
          ],
          onChanged: (value) => setState(() => limitMinutes = value!),
        ),
        const SizedBox(height: 16),
        if (!access) ...[
          const Text(
            'To see app screen time, allow FOCUS 360 in Android Usage Access settings. This is separate from notification permission.',
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => perform(context, instagramUsage.openUsageSettings),
            icon: const Icon(Icons.settings_outlined),
            label: const Text('Open Usage Access settings'),
          ),
        ],
        const SizedBox(height: 16),
        const Text(
          'The total resets at midnight. Alerts are checked about every 15 minutes and may arrive later. Usage stays on this device.',
          style: TextStyle(fontSize: 12),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: saving
              ? null
              : () async {
                  setState(() => saving = true);
                  final ok = await perform(context, () async {
                    if (enabled && selected.isEmpty) {
                      throw StateError('Add at least one app first.');
                    }
                    if (enabled && !await instagramUsage.hasAccess()) {
                      throw StateError(
                        'Allow Usage Access for FOCUS 360 first.',
                      );
                    }
                    if (enabled && !await reminders.requestPermission()) {
                      throw StateError(
                        'Allow notifications for FOCUS 360 first.',
                      );
                    }
                    await widget.c.change((d) {
                      d.instagramAlerts = enabled;
                      d.instagramLimitMinutes = limitMinutes;
                      d.distractionApps = selected
                          .map((a) => Map<String, String>.from(a))
                          .toList();
                    });
                    await instagramUsage.configure(
                      enabled,
                      limitMinutes,
                      apps: selected,
                    );
                    if (enabled) await instagramUsage.checkNow();
                  });
                  if (mounted) {
                    setState(() => saving = false);
                  }
                  if (ok && context.mounted) Navigator.pop(context);
                },
          child: Text(saving ? 'Saving…' : 'Save distraction app'),
        ),
      ],
    ),
  );
}

class DriveSyncEditor extends StatefulWidget {
  const DriveSyncEditor({required this.c, super.key});
  final AppController c;
  @override
  State<DriveSyncEditor> createState() => _DriveSyncEditorState();
}

class _DriveSyncEditorState extends State<DriveSyncEditor> {
  bool working = false;
  String? result;

  Future<void> sync() async {
    setState(() {
      working = true;
      result = null;
    });
    final ok = await perform(context, () async {
      if (widget.c.data.timer != null) {
        throw StateError(
          'Save or discard the active focus timer before syncing.',
        );
      }
      if (googleAccount.user == null) {
        throw StateError('Sign in with Google first.');
      }
      final remote = await driveSync.read();
      if (!mounted) return;
      if (remote == null) {
        await driveSync.write(widget.c.data);
        if (mounted) {
          setState(() => result = 'Your routine is now saved in Google Drive.');
        }
        return;
      }
      final localData = jsonEncode(widget.c.data.toJson(transient: false));
      final driveData = jsonEncode(remote.data.toJson(transient: false));
      if (localData == driveData) {
        setState(() => result = 'This phone and Google Drive are up to date.');
        return;
      }
      final choice = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Choose which copy to keep'),
          content: Text(
            'This phone and Google Drive have different routines. The Drive copy was saved ${remote.modified?.toLocal().toString().split('.').first ?? 'earlier'}. Choosing a copy replaces the other one, including private journal entries.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'drive'),
              child: const Text('Use Drive copy'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, 'phone'),
              child: const Text('Use this phone'),
            ),
          ],
        ),
      );
      if (choice == 'phone') {
        await driveSync.write(widget.c.data, fileId: remote.id);
        if (mounted) {
          setState(() => result = 'Google Drive now has this phone’s routine.');
        }
      } else if (choice == 'drive') {
        remote.data.notificationPrompted = widget.c.data.notificationPrompted;
        remote.data.usagePrompted = widget.c.data.usagePrompted;
        remote.data.tourSeen = widget.c.data.tourSeen;
        await widget.c.replace(remote.data);
        await widget.c.ensureDates();
        await reminders.reconcile(widget.c.data, widget.c.clock());
        if (mounted) {
          setState(() => result = 'This phone now has the Drive routine.');
        }
      }
    });
    if (mounted) setState(() => working = false);
    if (!ok && mounted) setState(() => result = null);
  }

  @override
  Widget build(BuildContext context) => EditorDialog(
    title: 'Google Drive sync',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Sync your habits, progress, and journal with a private copy in your Google Drive. Tap Sync now on each device after making changes. If the copies differ, you choose which one to keep.',
        ),
        const SizedBox(height: 16),
        Text(
          googleAccount.user?.email ?? 'Sign in with Google in Settings first.',
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: working ? null : sync,
          icon: const Icon(Icons.sync),
          label: Text(working ? 'Syncing…' : 'Sync now'),
        ),
        if (result != null)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(result!),
          ),
      ],
    ),
  );
}

class NameEditor extends StatefulWidget {
  const NameEditor({required this.c, super.key});
  final AppController c;
  @override
  State<NameEditor> createState() => _NameEditorState();
}

class _NameEditorState extends State<NameEditor> {
  late final TextEditingController name;
  @override
  void initState() {
    super.initState();
    name = TextEditingController(text: widget.c.data.userName);
  }

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => EditorDialog(
    title: 'Your name',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: name,
          autofocus: true,
          maxLength: 80,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: () async {
            final ok = await perform(
              context,
              () => widget.c.saveUserName(name.text),
            );
            if (ok && context.mounted) Navigator.pop(context);
          },
          child: const Text('Save name'),
        ),
      ],
    ),
  );
}

class ChallengeEditor extends StatefulWidget {
  const ChallengeEditor({required this.c, super.key});
  final AppController c;
  @override
  State<ChallengeEditor> createState() => _ChallengeEditorState();
}

class _ChallengeEditorState extends State<ChallengeEditor> {
  final name = TextEditingController(text: 'My next focus challenge');
  late String start;
  @override
  void initState() {
    super.initState();
    final starts = widget.c.data.challenges.map((c) => c.start).toList()
      ..sort();
    start = starts.isEmpty ? widget.c.today : shiftDay(starts.last, 1);
    if (start.compareTo(widget.c.today) < 0) start = widget.c.today;
  }

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => EditorDialog(
    title: 'Your next chapter',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Choose a start date. There is no end date: continue for as long as you like. Starting a new challenge closes the current one and keeps its history.',
        ),
        const SizedBox(height: 20),
        TextField(
          controller: name,
          maxLength: 80,
          decoration: const InputDecoration(labelText: 'Challenge name'),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () async {
            final d = await pickDate(context, start, first: widget.c.today);
            if (d != null) setState(() => start = d);
          },
          icon: const Icon(Icons.calendar_today),
          label: Text(prettyDate(start, year: true)),
        ),
        const SizedBox(height: 16),
        const Text(
          'Your challenge will keep going until you choose to start another.',
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () async {
            final ok = await perform(
              context,
              () => widget.c.startChallenge(
                name.text,
                start,
                widget.c.data.zone,
                widget.c.data.habits,
              ),
            );
            if (ok && context.mounted) Navigator.pop(context);
          },
          child: const Text('Start new challenge'),
        ),
      ],
    ),
  );
}
