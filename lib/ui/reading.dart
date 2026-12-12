import 'package:flutter/material.dart';
import '../app/controller.dart';
import '../domain/models.dart';
import 'common.dart';

Future<void> openReading(BuildContext context, AppController c) => showDialog(
  context: context,
  builder: (_) => ReadingLibrary(c: c),
);

class ReadingLibrary extends StatelessWidget {
  const ReadingLibrary({required this.c, super.key});
  final AppController c;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (ctx, _) => EditorDialog(
      title: 'Your reading corner',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('One page at a time. Keep the books that matter close.'),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () => editBook(context, c, Book(id: newId(), title: '')),
            icon: const Icon(Icons.add),
            label: const Text('Add a book'),
          ),
          const SizedBox(height: 20),
          if (c.data.books.where((b) => !b.archived).isEmpty)
            const EmptyState(
              Icons.menu_book_outlined,
              'An open page awaits',
              'Add your first book and track minutes and pages in Focus.',
            ),
          for (final b in c.data.books.where((b) => !b.archived))
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Panel(
                padding: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      b.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if (b.author.isNotEmpty) Text(b.author),
                    const SizedBox(height: 10),
                    Text(
                      '${b.page}${b.total == null ? '' : ' / ${b.total}'} pages · ${b.status}',
                    ),
                    if (b.total != null) ...[
                      const SizedBox(height: 10),
                      LinearProgressIndicator(
                        value: b.page / b.total!,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: [
                        TextButton(
                          onPressed: () => editBook(context, c, b),
                          child: const Text('Edit book'),
                        ),
                        TextButton(
                          onPressed: () async {
                            if (await confirm(
                                  context,
                                  'Archive this book?',
                                  'Your reading sessions and page history will be kept.',
                                  action: 'Archive',
                                ) &&
                                context.mounted) {
                              await perform(
                                context,
                                () => c.saveBook(
                                  Book.fromJson(b.toJson())..archived = true,
                                ),
                              );
                            }
                          },
                          child: const Text('Archive'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          if (c.data.books.any((b) => b.archived))
            ExpansionTile(
              title: const Text('Archived books'),
              children: [
                for (final b in c.data.books.where((b) => b.archived))
                  ListTile(
                    title: Text(b.title),
                    trailing: TextButton(
                      onPressed: () => perform(
                        context,
                        () => c.saveBook(
                          Book.fromJson(b.toJson())..archived = false,
                        ),
                      ),
                      child: const Text('Restore'),
                    ),
                  ),
              ],
            ),
        ],
      ),
    ),
  );
}

Future<void> editBook(BuildContext context, AppController c, Book book) =>
    showDialog(
      context: context,
      builder: (_) => BookEditor(c: c, book: book),
    );

class BookEditor extends StatefulWidget {
  const BookEditor({required this.c, required this.book, super.key});
  final AppController c;
  final Book book;
  @override
  State<BookEditor> createState() => _BookEditorState();
}

class _BookEditorState extends State<BookEditor> {
  late TextEditingController title, author, total, page;
  late String status;
  String? error;
  @override
  void initState() {
    super.initState();
    final b = widget.book;
    title = TextEditingController(text: b.title);
    author = TextEditingController(text: b.author);
    total = TextEditingController(text: b.total?.toString() ?? '');
    page = TextEditingController(text: '${b.page}');
    status = b.status;
  }

  @override
  void dispose() {
    title.dispose();
    author.dispose();
    total.dispose();
    page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => EditorDialog(
    title: widget.book.title.isEmpty ? 'A new book' : 'Edit book',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: title,
          maxLength: 80,
          decoration: const InputDecoration(labelText: 'Title'),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: author,
          maxLength: 200,
          decoration: const InputDecoration(labelText: 'Author (optional)'),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: total,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Total pages (optional)',
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: page,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Current page'),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          initialValue: status,
          decoration: const InputDecoration(labelText: 'Status'),
          items: [
            'Reading',
            'Finished',
            'Want to read',
          ].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
          onChanged: (v) => status = v!,
        ),
        if (error != null)
          Text(
            error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () async {
            final p = int.tryParse(page.text),
                t = total.text.isEmpty ? null : int.tryParse(total.text);
            if (title.text.trim().isEmpty ||
                p == null ||
                p < 0 ||
                total.text.isNotEmpty && (t == null || t <= 0) ||
                t != null && p > t) {
              setState(() => error = 'Enter a title and valid page counts.');
              return;
            }
            final b = Book(
              id: widget.book.id,
              title: title.text.trim(),
              author: author.text.trim(),
              page: p,
              total: t,
              status: t != null && p == t ? 'Finished' : status,
              archived: widget.book.archived,
            );
            if (await perform(context, () => widget.c.saveBook(b)) &&
                context.mounted) {
              Navigator.pop(context);
            }
          },
          child: const Text('Save book'),
        ),
      ],
    ),
  );
}
