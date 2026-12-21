import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/khata_models.dart';

class BackupService {
  static const String _backupFileName = 'khata_pro_backup.json';
  static const List<String> _driveScopes = [
    'https://www.googleapis.com/auth/drive.appdata',
  ];

  bool _initialized = false;
  GoogleSignInAccount? _currentUser;

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    await GoogleSignIn.instance.initialize();
    _initialized = true;
  }

  /// Real Google Sign-In v7 flow. Throws if platform OAuth / SHA-1 is not configured.
  Future<GoogleAccountInfo?> signInWithGoogle() async {
    await _ensureInitialized();
    final user = await GoogleSignIn.instance.authenticate();
    _currentUser = user;
    return GoogleAccountInfo(
      name: user.displayName ?? user.email,
      email: user.email,
      photoUrl: user.photoUrl,
    );
  }

  Future<void> signOutGoogle() async {
    _currentUser = null;
    try {
      await _ensureInitialized();
      await GoogleSignIn.instance.signOut();
    } catch (_) {
      // Ignore sign-out errors when offline or in test environments.
    }
  }

  Future<Map<String, String>> _authHeaders() async {
    await _ensureInitialized();
    final user = _currentUser ?? await GoogleSignIn.instance.authenticate();
    _currentUser = user;
    final auth = await user.authorizationClient.authorizeScopes(_driveScopes);
    return {'Authorization': 'Bearer ${auth.accessToken}'};
  }

  Future<CloudSnapshot> uploadToDriveAppData({
    required String jsonPayload,
    required int cashCount,
    required int bakiCount,
    required int payoutCount,
  }) async {
    final headers = await _authHeaders();
    final payloadBytes = utf8.encode(jsonPayload);
    final checksum = sha256.convert(payloadBytes).toString().substring(0, 12);

    final boundary = 'khata_boundary_${DateTime.now().millisecondsSinceEpoch}';
    final metadata = jsonEncode({
      'name': _backupFileName,
      'parents': ['appDataFolder'],
    });
    final body = '--$boundary\r\n'
        'Content-Type: application/json; charset=UTF-8\r\n\r\n'
        '$metadata\r\n'
        '--$boundary\r\n'
        'Content-Type: application/json; charset=UTF-8\r\n\r\n'
        '$jsonPayload\r\n'
        '--$boundary--';

    final res = await http.post(
      Uri.parse(
        'https://www.googleapis.com/upload/drive/v3/files?uploadType=multipart',
      ),
      headers: {
        ...headers,
        'Content-Type': 'multipart/related; boundary=$boundary',
      },
      body: utf8.encode(body),
    );

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Drive upload failed (${res.statusCode})');
    }

    final now = DateTime.now();
    final label =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} '
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    return CloudSnapshot(
      id: 'sn${now.microsecondsSinceEpoch}',
      label: label,
      sizeKb: (payloadBytes.length / 1024).ceil().clamp(1, 999999),
      cashCount: cashCount,
      bakiCount: bakiCount,
      payoutCount: payoutCount,
      provider: 'drive',
      checksum: checksum,
    );
  }

  Future<String> downloadFromDriveAppData() async {
    final headers = await _authHeaders();
    final listRes = await http.get(
      Uri.parse(
        'https://www.googleapis.com/drive/v3/files'
        '?spaces=appDataFolder&q=name%3D%27$_backupFileName%27'
        '&orderBy=modifiedTime%20desc&pageSize=1&fields=files(id,name)',
      ),
      headers: headers,
    );
    if (listRes.statusCode < 200 || listRes.statusCode >= 300) {
      throw Exception('Drive lookup failed (${listRes.statusCode})');
    }
    final decoded = jsonDecode(listRes.body) as Map<String, dynamic>;
    final files = (decoded['files'] as List<dynamic>?) ?? [];
    if (files.isEmpty) {
      throw Exception('No cloud backup found in Google Drive AppData.');
    }
    final fileId = (files.first as Map<String, dynamic>)['id'] as String;
    final dlRes = await http.get(
      Uri.parse('https://www.googleapis.com/drive/v3/files/$fileId?alt=media'),
      headers: headers,
    );
    if (dlRes.statusCode < 200 || dlRes.statusCode >= 300) {
      throw Exception('Drive download failed (${dlRes.statusCode})');
    }
    return utf8.decode(dlRes.bodyBytes);
  }

  Future<void> saveLocalBackupFile(String jsonPayload) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/$_backupFileName');
      await file.writeAsString(jsonPayload);
    } catch (_) {
      // Ignore when filesystem channel is unavailable (e.g. unit tests).
    }
  }

  /// Removes cached backup JSON and any temporary PDF/JSON export files.
  Future<void> deleteAllLocalCachedFiles() async {
    for (final getter in [getApplicationDocumentsDirectory, getTemporaryDirectory]) {
      try {
        final dir = await getter();
        if (!await dir.exists()) continue;
        await for (final entity in dir.list()) {
          if (entity is! File) continue;
          final name = entity.uri.pathSegments.isEmpty
              ? ''
              : entity.uri.pathSegments.last.toLowerCase();
          final matches = name == _backupFileName.toLowerCase() ||
              name.startsWith('khata_pro_') ||
              name.startsWith('khata_') ||
              name.endsWith('_backup.json') ||
              name.endsWith('_statement.pdf') ||
              name.endsWith('_slip.pdf');
          if (matches) {
            await entity.delete();
          }
        }
      } catch (_) {
        // Safe no-op in headless unit tests or restricted storage.
      }
    }
  }

  Future<void> shareJsonBackup(String jsonPayload) async {
    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$_backupFileName');
      await file.writeAsString(jsonPayload);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: 'Khata Pro offline JSON backup',
        ),
      );
    } catch (_) {
      await SharePlus.instance.share(
        ShareParams(text: jsonPayload, subject: 'Khata Pro Backup JSON'),
      );
    }
  }
}
