import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../domain/reports.dart';

class Exports {
  static Future<void> shareText(BuildContext context, String text) async {
    final box = context.findRenderObject() as RenderBox?;
    await SharePlus.instance.share(
      ShareParams(
        text: text,
        subject: 'My FOCUS 360 progress',
        sharePositionOrigin: box == null
            ? null
            : box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }

  static Future<void> copy(String text) =>
      Clipboard.setData(ClipboardData(text: text));
  static Future<bool> save(
    String name,
    String extension,
    Uint8List bytes,
  ) async {
    final path = await FilePicker.saveFile(
      dialogTitle: 'Save FOCUS 360 export',
      fileName: name,
      mimeType: switch (extension) {
        'pdf' => 'application/pdf',
        'csv' => 'text/csv',
        _ => 'application/json',
      },
      bytes: bytes,
    );
    return path != null;
  }

  static Future<bool> csv(ProgressReport r) => save(
    'focus360_${r.start}_${r.end}.csv',
    'csv',
    Uint8List.fromList([0xef, 0xbb, 0xbf, ...utf8.encode(r.csv)]),
  );
  static Future<Uint8List> pdf(ProgressReport r) async {
    final regular = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Roboto-Regular.ttf'),
    );
    final bold = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Roboto-Bold.ttf'),
    );
    final doc = pw.Document();
    final green = PdfColor.fromHex('#087A55'),
        gray = PdfColor.fromHex('#52635B');
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        maxPages: 1000,
        margin: const pw.EdgeInsets.all(40),
        theme: pw.ThemeData.withFont(base: regular, bold: bold),
        footer: (ctx) => pw.Padding(
          padding: const pw.EdgeInsets.only(top: 16),
          child: pw.Text(
            'FOCUS 360 | Private notes excluded | ${ctx.pageNumber} / ${ctx.pagesCount}',
            style: pw.TextStyle(fontSize: 9, color: gray),
          ),
        ),
        build: (_) => [
          pw.Text(
            'FOCUS 360',
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
              color: green,
            ),
          ),
          pw.SizedBox(height: 22),
          pw.Text(
            'Progress report',
            style: pw.TextStyle(fontSize: 30, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 12),
          pw.Text('${r.start} to ${r.end} | ${r.duration} calendar days'),
          pw.Text(
            'Timezone: ${r.data.zone}',
            style: pw.TextStyle(fontSize: 10, color: gray),
          ),
          pw.SizedBox(height: 24),
          pw.Container(
            padding: const pw.EdgeInsets.all(20),
            decoration: pw.BoxDecoration(
              color: PdfColor.fromHex('#EAF0ED'),
              borderRadius: pw.BorderRadius.circular(10),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  '${r.percent} completion',
                  style: pw.TextStyle(
                    fontSize: 26,
                    fontWeight: pw.FontWeight.bold,
                    color: green,
                  ),
                ),
                pw.Text(
                  '${r.completed} / ${r.eligible.length} eligible habit-days | ${r.excused} excused',
                ),
                pw.Text(
                  '${r.missed} missed | ${r.pending} pending | ${r.upcoming} upcoming | ${r.excused} excused',
                ),
                pw.SizedBox(height: 12),
                pw.Text(
                  '${r.focusMinutes} focus minutes | ${r.readingMinutes} reading minutes',
                ),
                pw.Text(
                  '${r.meditationMinutes} meditation minutes | ${r.pages} pages read',
                ),
                pw.Text('${r.perfectDays} days with all goals complete'),
              ],
            ),
          ),
          pw.SizedBox(height: 24),
          pw.Text(
            'Habit overview',
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 10),
          if (r.breakdown.isNotEmpty)
            pw.TableHelper.fromTextArray(
              headers: [
                'Habit',
                'Done',
                'Missed',
                'Pending',
                'Upcoming',
                'Excused',
              ],
              data: r.breakdown
                  .map(
                    (h) => [
                      h.name,
                      '${h.done}/${h.total}',
                      '${h.missed}',
                      '${h.pending}',
                      '${h.upcoming}',
                      '${h.excused}',
                    ],
                  )
                  .toList(),
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              headerDecoration: pw.BoxDecoration(color: green),
              cellStyle: const pw.TextStyle(fontSize: 10),
              cellPadding: const pw.EdgeInsets.all(9),
              border: null,
              oddRowDecoration: pw.BoxDecoration(
                color: PdfColor.fromHex('#F5F7F6'),
              ),
            ),
          pw.SizedBox(height: 20),
          pw.Text(
            'Daily overview',
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 10),
          pw.TableHelper.fromTextArray(
            headers: [
              'Date',
              'Done',
              'Missed',
              'Pending',
              'Upcoming',
              'Excused',
            ],
            data: r.daily
                .map(
                  (d) => [
                    d.day,
                    '${d.completed}/${d.eligible}',
                    '${d.missed}',
                    '${d.pending}',
                    '${d.upcoming}',
                    '${d.excused}',
                  ],
                )
                .toList(),
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
            headerDecoration: pw.BoxDecoration(color: green),
            cellStyle: const pw.TextStyle(fontSize: 9),
            cellPadding: const pw.EdgeInsets.all(7),
            border: null,
            oddRowDecoration: pw.BoxDecoration(
              color: PdfColor.fromHex('#F5F7F6'),
            ),
          ),
          pw.SizedBox(height: 20),
          pw.Text(
            'Every scheduled habit',
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 10),
          if (r.items.isNotEmpty)
            pw.TableHelper.fromTextArray(
              headers: ['Date', 'Habit', 'Status', 'Goal', 'Recorded'],
              data: r.items
                  .map(
                    (o) => [
                      o.day,
                      o.habit.name,
                      r.statusFor(o),
                      o.habit.goal,
                      r.recordedFor(o),
                    ],
                  )
                  .toList(),
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              headerDecoration: pw.BoxDecoration(color: green),
              cellStyle: const pw.TextStyle(fontSize: 8),
              cellPadding: const pw.EdgeInsets.all(6),
              border: null,
              oddRowDecoration: pw.BoxDecoration(
                color: PdfColor.fromHex('#F5F7F6'),
              ),
            ),
          if (r.items.isEmpty)
            pw.Text('No habits were scheduled in this range.'),
          pw.SizedBox(height: 20),
          if (r.end == r.today)
            pw.Text(
              'Today is still in progress. Deferred bedtime confirmations may be pending.',
              style: pw.TextStyle(fontSize: 10, color: gray),
            ),
          if (r.end.compareTo(r.today) > 0)
            pw.Text(
              'Future dates are shown as upcoming plans and are excluded from the completion rate.',
              style: pw.TextStyle(fontSize: 10, color: gray),
            ),
          pw.SizedBox(height: 8),
          pw.Text(
            'Self-reported activity, based on recorded check-ins and accepted sessions. Future planned dates and excused habits are excluded from completion. Journal text, ratings and private notes are not included.',
            style: pw.TextStyle(fontSize: 10, color: gray),
          ),
        ],
      ),
    );
    return doc.save();
  }
}
