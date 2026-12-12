import 'dart:async';
import 'package:flutter/material.dart';
import '../app/controller.dart';
import '../domain/models.dart';
import 'common.dart';

Future<void> openJournal(BuildContext context, AppController c, String day) =>
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => JournalEditor(c: c, day: day),
    );

class JournalEditor extends StatefulWidget {
  const JournalEditor({required this.c, required this.day, super.key});
  final AppController c;
  final String day;
  @override
  State<JournalEditor> createState() => _JournalEditorState();
}

class _JournalEditorState extends State<JournalEditor> {
  late TextEditingController text, priority;
  late Reflection reflection;
  Timer? debounce;
  String status = 'Only on this device';
  bool saving = false;
  bool dirty = false;
  @override
  void initState() {
    super.initState();
    reflection = Reflection.fromJson(
      (widget.c.data.reflections
                  .where((r) => r.day == widget.day)
                  .firstOrNull ??
              Reflection(day: widget.day))
          .toJson(),
    );
    text = TextEditingController(text: reflection.text);
    priority = TextEditingController(text: reflection.priority);
  }

  void changed() {
    dirty = true;
    debounce?.cancel();
    debounce = Timer(const Duration(milliseconds: 650), () => save(false));
  }

  Future<void> save(bool finish) async {
    debounce?.cancel();
    if (saving) {
      if (finish) {
        setState(() => status = 'Draft is saving. Tap Save reflection again.');
      }
      return;
    }
    if (finish && text.text.trim().isEmpty) {
      setState(() => status = 'Write a reflection before saving.');
      return;
    }
    final snapshot = Reflection.fromJson(reflection.toJson())
      ..text = text.text
      ..priority = priority.text
      ..saved = finish || reflection.saved;
    final draftText = text.text, draftPriority = priority.text;
    setState(() => saving = true);
    try {
      await widget.c.saveReflection(snapshot);
      reflection.saved = snapshot.saved;
      dirty = text.text != draftText || priority.text != draftPriority;
      if (mounted) {
        setState(() => status = finish ? 'Reflection saved' : 'Draft saved');
        if (finish) Navigator.pop(context);
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => status = 'Could not save. Your draft is still here. Try again.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => saving = false);
        if (dirty) changed();
      }
    }
  }

  @override
  void dispose() {
    debounce?.cancel();
    text.dispose();
    priority.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !dirty && !saving,
    onPopInvokedWithResult: (didPop, result) {
      if (!didPop) save(false);
    },
    child: EditorDialog(
      title: 'A moment for you',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(prettyDate(widget.day, year: true)),
          const SizedBox(height: 20),
          TextField(
            controller: text,
            onChanged: (_) => changed(),
            maxLines: 8,
            maxLength: 100000,
            decoration: const InputDecoration(
              labelText: 'What is on your mind?',
              hintText:
                  'The small wins. The difficult bits. Anything you want to remember.',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: priority,
            onChanged: (_) => changed(),
            maxLength: 5000,
            decoration: const InputDecoration(
              labelText: 'One intention for tomorrow',
            ),
          ),
          const SizedBox(height: 16),
          const Text('How did today feel? (optional)'),
          const SizedBox(height: 8),
          rating('Focus', reflection.focus, (v) => reflection.focus = v),
          rating('Energy', reflection.energy, (v) => reflection.energy = v),
          rating(
            'Sleep quality',
            reflection.sleep,
            (v) => reflection.sleep = v,
          ),
          const SizedBox(height: 16),
          Text(status, style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: saving ? null : () => save(true),
            child: const Text('Save reflection'),
          ),
          if (widget.c.data.reflections.any((r) => r.day == widget.day))
            TextButton(
              onPressed: () async {
                if (await confirm(
                  context,
                  'Delete this reflection?',
                  'This removes the private entry and any check-in created by this reflection.',
                  action: 'Delete',
                )) {
                  debounce?.cancel();
                  if (context.mounted &&
                      await perform(
                        context,
                        () => widget.c.deleteReflection(widget.day),
                      )) {
                    dirty = false;
                    if (context.mounted) Navigator.pop(context);
                  }
                }
              },
              child: const Text('Delete entry'),
            ),
        ],
      ),
    ),
  );
  Widget rating(String label, int? value, void Function(int?) set) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Wrap(
      spacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(width: 95, child: Text(label)),
        for (var i = 1; i <= 5; i++)
          ChoiceChip(
            label: Text('$i'),
            selected: value == i,
            onSelected: (v) {
              setState(() => set(v ? i : null));
              changed();
            },
          ),
      ],
    ),
  );
}
