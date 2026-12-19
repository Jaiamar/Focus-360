import 'dart:convert';
import 'package:http/http.dart' as http;
import '../data/backup.dart';
import '../domain/models.dart';
import 'google_account.dart';

class DriveCopy {
  const DriveCopy(this.id, this.modified, this.data);
  final String id;
  final DateTime? modified;
  final AppData data;
}

class DriveSyncService {
  static const fileName = 'focus360-sync.json';

  Future<Map<String, String>> _headers() async => {
    'Authorization': 'Bearer ${await googleAccount.driveAccessToken()}',
  };

  void _check(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError(
        'Google Drive request failed (${response.statusCode}). Please try again.',
      );
    }
  }

  Future<DriveCopy?> read() async {
    final headers = await _headers();
    final list = await http.get(
      Uri.https('www.googleapis.com', '/drive/v3/files', {
        'spaces': 'appDataFolder',
        'q': "name = '$fileName' and trashed = false",
        'fields': 'files(id,modifiedTime),nextPageToken',
        'pageSize': '10',
      }),
      headers: headers,
    );
    _check(list);
    final files = (jsonDecode(list.body)['files'] as List)
        .cast<Map<String, dynamic>>();
    if (files.isEmpty) return null;
    files.sort(
      (a, b) =>
          (b['modifiedTime'] as String).compareTo(a['modifiedTime'] as String),
    );
    final file = files.first;
    final id = file['id'] as String;
    final download = await http.get(
      Uri.https('www.googleapis.com', '/drive/v3/files/$id', {'alt': 'media'}),
      headers: headers,
    );
    _check(download);
    final data = importBackup(utf8.decode(download.bodyBytes));
    return DriveCopy(
      id,
      DateTime.tryParse(file['modifiedTime'] as String),
      data,
    );
  }

  Future<void> write(AppData data, {String? fileId}) async {
    final body = utf8.encode(exportBackup(data));
    final headers = await _headers();
    final uri = fileId == null
        ? Uri.https('www.googleapis.com', '/upload/drive/v3/files', {
            'uploadType': 'resumable',
            'fields': 'id',
          })
        : Uri.https('www.googleapis.com', '/upload/drive/v3/files/$fileId', {
            'uploadType': 'resumable',
            'fields': 'id',
          });
    final request = http.Request(fileId == null ? 'POST' : 'PATCH', uri)
      ..headers.addAll(headers)
      ..headers['Content-Type'] = 'application/json; charset=UTF-8'
      ..headers['X-Upload-Content-Type'] = 'application/json'
      ..headers['X-Upload-Content-Length'] = '${body.length}'
      ..body = fileId == null
          ? jsonEncode({
              'name': fileName,
              'parents': ['appDataFolder'],
              'mimeType': 'application/json',
            })
          : '{}';
    final client = http.Client();
    late final http.Response session;
    try {
      session = await http.Response.fromStream(await client.send(request));
    } finally {
      client.close();
    }
    _check(session);
    final location = session.headers['location'];
    if (location == null) {
      throw StateError('Google Drive did not start the upload.');
    }
    final upload = await http.put(
      Uri.parse(location),
      headers: {
        'Content-Type': 'application/json',
        'Content-Length': '${body.length}',
      },
      body: body,
    );
    _check(upload);
  }
}

final driveSync = DriveSyncService();
