import 'package:flutter/material.dart';
import '../app/controller.dart';
import '../domain/models.dart';
import 'common.dart';

Future<void> editLog(BuildContext context, AppController c, Occurrence o) =>
    showDialog(
      context: context,
      builder: (_) => LogEditor(c: c, o: o),
    );

class LogEditor extends StatefulWidget {
  const LogEditor({required this.c, required this.o, super.key});
  final AppController c;
  final Occurrence o;
  @override
  State<LogEditor> createState() => _LogEditorState();
}

class _LogEditorState extends State<LogEditor> {
  late TextEditingController value, note;
  String? result, error;
  bool saving = false;
  @override
  void initState() {
    super.initState();
    final o = widget.o;
    result = o.result;
    value = TextEditingController(
      text: o.habit.type == HabitType.duration
          ? '${o.manual / 60}'
          : o.habit.type == HabitType.time
          ? (o.value == null ? '' : clockText(o.value!))
          : o.value?.toString() ?? '',
    );
    note = TextEditingController(
      text: o.note == 'reflection-credit' ? '' : o.note,
    );
  }

  @override
  void dispose() {
    value.dispose();
    note.dispose();
    super.dispose();
  }

  Future<void> save({bool clear = false}) async {
    final h = widget.o.habit;
    int manual = 0;
    int? count;
    if (!clear && result != 'excused') {
      if (h.type == HabitType.duration) {
        final n =
            value.text.trim().isEmpty && (result == 'met' || result == 'unmet')
            ? 0.0
            : double.tryParse(value.text);
        if (n == null || !n.isFinite || n < 0 || n > 1440) {
          setState(() => error = 'Enter 0–1440 minutes.');
          return;
        }
        manual = (n * 60).round();
      }
      if (h.type == HabitType.count) {
        count =
            value.text.trim().isEmpty && (result == 'met' || result == 'unmet')
            ? null
            : int.tryParse(value.text);
        if ((count == null && result != 'met' && result != 'unmet') ||
            (count != null && count < 0)) {
          setState(() => error = 'Enter a nonnegative whole number.');
          return;
        }
      }
      if (h.type == HabitType.time) {
        count = value.text.trim().isEmpty ? null : parseClock(value.text);
        if (count == null && result != 'met' && result != 'unmet') {
          setState(() => error = 'Enter a valid time, such as 05:30.');
          return;
        }
        if (count != null) result = null;
      }
    }
    setState(() => saving = true);
    try {
      await widget.c.log(
        widget.o.id,
        result: clear ? null : result,
        manual: manual,
        value: count,
        note: clear ? '' : note.text,
      );
      if (mounted) {
        showBriefFeedback(
          context,
          clear ? 'Manual check-in cleared' : 'Check-in saved',
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        setState(
          () => error = e is FormatException
              ? e.message
              : 'Unable to save. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.o, h = o.habit;
    final binary =
        h.type == HabitType.checkbox || h.type == HabitType.avoidance;
    final linked = widget.c.data.secondsFor(o) - o.manual;
    return EditorDialog(
      title: h.name,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('${prettyDate(o.day, year: true)} · ${h.goal}'),
          const SizedBox(height: 20),
          if (h.id == 'night_phone')
            const Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: Text(
                'Confirm the phone-free hour before sleep on this date, even when checking in the next morning.',
              ),
            ),
          if (binary)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: Text(
                    h.type == HabitType.avoidance ? 'Met goal' : 'Done',
                  ),
                  selected: result == 'met',
                  onSelected: (_) => setState(() => result = 'met'),
                ),
                ChoiceChip(
                  label: const Text('Not met'),
                  selected: result == 'unmet',
                  onSelected: (_) => setState(() => result = 'unmet'),
                ),
              ],
            )
          else ...[
            if (h.type == HabitType.time ||
                h.type == HabitType.duration ||
                h.type == HabitType.count) ...[
              ChoiceChip(
                label: Text(
                  'Completed without entering ${h.type == HabitType.time
                      ? 'a time'
                      : h.type == HabitType.duration
                      ? 'a duration'
                      : 'a count'}',
                ),
                selected: result == 'met' && value.text.trim().isEmpty,
                onSelected: (_) => setState(() {
                  result = 'met';
                  value.clear();
                }),
              ),
              const SizedBox(height: 16),
            ],
            TextField(
              controller: value,
              keyboardType: h.type == HabitType.time
                  ? TextInputType.datetime
                  : const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: h.type == HabitType.duration
                    ? 'Manual minutes (separate from timer sessions)'
                    : h.type == HabitType.time
                    ? 'Actual time (HH:mm)'
                    : 'Recorded count',
              ),
            ),
            if (h.type == HabitType.duration)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  '${linked ~/ 60} minutes from saved sessions. This field edits only your manual contribution.',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
          ],
          const SizedBox(height: 16),
          FilterChip(
            label: const Text('Excused · rest or change of plans'),
            selected: result == 'excused',
            onSelected: (v) => setState(() => result = v ? 'excused' : null),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: note,
            maxLines: 2,
            maxLength: 500,
            decoration: const InputDecoration(
              labelText: 'Private note (optional)',
            ),
          ),
          if (error != null)
            Text(
              error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: saving ? null : () => save(),
            child: const Text('Save check-in'),
          ),
          TextButton(
            onPressed: saving ? null : () => save(clear: true),
            child: Text(
              linked > 0
                  ? 'Clear manual entry (keep sessions)'
                  : 'Clear check-in',
            ),
          ),
        ],
      ),
    );
  }
}
