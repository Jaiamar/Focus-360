import 'package:flutter/material.dart';
import '../domain/models.dart';
import 'common.dart';

Future<void> editHabit(
  BuildContext context,
  Habit habit, {
  required Future<void> Function(Habit, String) onSave,
  required String today,
  bool existing = false,
  bool setup = false,
}) => showDialog(
  context: context,
  builder: (_) => HabitEditor(
    habit: habit,
    onSave: onSave,
    today: today,
    existing: existing,
    setup: setup,
  ),
);

class HabitEditor extends StatefulWidget {
  const HabitEditor({
    required this.habit,
    required this.onSave,
    required this.today,
    required this.existing,
    required this.setup,
    super.key,
  });
  final Habit habit;
  final Future<void> Function(Habit, String) onSave;
  final String today;
  final bool existing, setup;
  @override
  State<HabitEditor> createState() => _HabitEditorState();
}

class _HabitEditorState extends State<HabitEditor> {
  final form = GlobalKey<FormState>();
  late Habit h;
  late TextEditingController name, goal, schedule, description;
  late String effective;
  String? error;
  bool saving = false;
  @override
  void initState() {
    super.initState();
    h = widget.habit.copy();
    name = TextEditingController(text: h.name);
    goal = TextEditingController(
      text: h.type == HabitType.time ? clockText(h.target) : '${h.target}',
    );
    schedule = TextEditingController(text: clockText(h.minute));
    description = TextEditingController(text: h.description);
    effective = widget.setup
        ? h.from
        : widget.existing
        ? shiftDay(widget.today, 1)
        : widget.today;
  }

  @override
  void dispose() {
    name.dispose();
    goal.dispose();
    schedule.dispose();
    description.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (!form.currentState!.validate()) return;
    if (h.weekdays.isEmpty) {
      setState(() => error = 'Select at least one weekday.');
      return;
    }
    setState(() => saving = true);
    h.name = name.text.trim();
    h.description = description.text.trim();
    h.minute = parseClock(schedule.text)!;
    h.target = h.type == HabitType.time
        ? parseClock(goal.text)!
        : int.parse(goal.text);
    try {
      await widget.onSave(h, effective);
      if (mounted) Navigator.pop(context);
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
  Widget build(BuildContext context) => EditorDialog(
    title: widget.existing ? 'Make it your own' : 'A new small step',
    child: Form(
      key: form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: name,
            maxLength: 80,
            decoration: const InputDecoration(labelText: 'Habit name'),
            validator: (s) =>
                s == null || s.trim().isEmpty ? 'Enter a name' : null,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<HabitType>(
            isExpanded: true,
            itemHeight: null,
            initialValue: h.type,
            decoration: const InputDecoration(labelText: 'Track with'),
            items: HabitType.values
                .map(
                  (t) => DropdownMenuItem(
                    value: t,
                    child: Text(switch (t) {
                      HabitType.checkbox => 'Simple check-in',
                      HabitType.avoidance => 'Avoidance',
                      HabitType.duration => 'Duration',
                      HabitType.count => 'Count',
                      HabitType.time => 'Time of day',
                    }),
                  ),
                )
                .toList(),
            onChanged: (t) => setState(() {
              h.type = t!;
              goal.text = t == HabitType.time
                  ? '05:30'
                  : t == HabitType.duration
                  ? '30'
                  : '1';
            }),
          ),
          const SizedBox(height: 16),
          if (h.type != HabitType.checkbox &&
              h.type != HabitType.avoidance) ...[
            TextFormField(
              controller: goal,
              keyboardType: h.type == HabitType.time
                  ? TextInputType.datetime
                  : TextInputType.number,
              decoration: InputDecoration(
                labelText: h.type == HabitType.time
                    ? 'Goal time (HH:mm)'
                    : h.type == HabitType.duration
                    ? 'Goal (minutes)'
                    : 'Goal (count)',
              ),
              validator: (s) => h.type == HabitType.time
                  ? (parseClock(s ?? '') == null
                        ? 'Use HH:mm, for example 05:30'
                        : null)
                  : (int.tryParse(s ?? '') == null ||
                            int.parse(s!) <= 0 ||
                            int.parse(s) > 1000000
                        ? 'Enter a positive whole number'
                        : null),
            ),
            const SizedBox(height: 16),
          ],
          DropdownButtonFormField<String>(
            isExpanded: true,
            itemHeight: null,
            initialValue: h.category,
            decoration: const InputDecoration(labelText: 'Category'),
            items: categories
                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                .toList(),
            onChanged: (v) => h.category = v!,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: schedule,
            decoration: const InputDecoration(
              labelText: 'Scheduled time (HH:mm)',
            ),
            validator: (s) =>
                parseClock(s ?? '') == null ? 'Use a valid 24-hour time' : null,
          ),
          const SizedBox(height: 20),
          const Text(
            'Repeat on',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (var i = 1; i <= 7; i++)
                FilterChip(
                  label: Text(
                    ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][i - 1],
                  ),
                  selected: h.weekdays.contains(i),
                  onSelected: (v) => setState(
                    () => h.weekdays = v
                        ? [...h.weekdays, i]
                        : h.weekdays.where((d) => d != i).toList(),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: description,
            maxLength: 500,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'A note for yourself (optional)',
            ),
          ),
          const SizedBox(height: 8),
          if (!widget.setup) ...[
            DropdownButtonFormField<String>(
              isExpanded: true,
              itemHeight: null,
              initialValue: effective,
              decoration: const InputDecoration(
                labelText: 'Changes apply from',
              ),
              items: [
                DropdownMenuItem(
                  value: widget.today,
                  child: const Text('Today'),
                ),
                DropdownMenuItem(
                  value: shiftDay(widget.today, 1),
                  child: const Text('Tomorrow'),
                ),
              ],
              onChanged: (v) => effective = v!,
            ),
            const SizedBox(height: 10),
            const Text(
              'Only unlogged items change. Past goals and recorded check-ins stay intact.',
              style: TextStyle(fontSize: 12),
            ),
          ],
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: saving ? null : save,
            child: Text(saving ? 'Saving…' : 'Save habit'),
          ),
        ],
      ),
    ),
  );
}
