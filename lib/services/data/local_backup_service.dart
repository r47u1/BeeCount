import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/db.dart';

/// Local SQLite database backup & restore helper.
/// Keeps backups simple, self-contained, and completely offline.
class LocalBackupService {
  LocalBackupService._();

  static const _dbFileName = 'beecount.sqlite';
  static const _sqliteMagic = 'SQLite format 3\u0000';

  static Future<File> _getDatabaseFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File(p.join(dir.path, _dbFileName));
  }

  /// Flushes the WAL journal, copies `beecount.sqlite` to a timestamped
  /// backup file, and opens the system share/save sheet.
  static Future<File> backupAndShare(BeeDatabase db) async {
    // Ensure latest committed writes are flushed from WAL into the main db file.
    try {
      await db.customStatement('PRAGMA wal_checkpoint(TRUNCATE);');
    } catch (_) {
      // Ignore on journal modes that don't support wal_checkpoint.
    }

    final dbFile = await _getDatabaseFile();
    if (!await dbFile.exists()) {
      throw Exception('Database file not found at ${dbFile.path}');
    }

    final tempDir = await getTemporaryDirectory();
    final stamp = DateFormat('yyyy-MM-dd_HHmm').format(DateTime.now());
    final backupPath = p.join(tempDir.path, 'beecount-backup-$stamp.sqlite');
    final backupFile = await dbFile.copy(backupPath);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(backupFile.path, mimeType: 'application/octet-stream')],
        subject: 'BeeCount Local Backup ($stamp)',
      ),
    );
    return backupFile;
  }

  /// Lets the user pick a `.sqlite` / `.db` backup file and validates its
  /// SQLite magic header before confirming restore.
  static Future<File?> pickAndValidateBackup() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.any,
      withData: false,
    );
    final selectedPath = result?.files.single.path;
    if (selectedPath == null || selectedPath.isEmpty) return null;

    final file = File(selectedPath);
    if (!await file.exists()) {
      throw Exception('Selected backup file could not be read.');
    }

    final length = await file.length();
    if (length < 16) {
      throw Exception('Invalid backup file (too small).');
    }

    final headerBytes = await file.openRead(0, 16).expand((b) => b).toList();
    final header = latin1.decode(headerBytes.take(16).toList());
    if (header != _sqliteMagic) {
      throw Exception('Selected file is not a valid SQLite database backup.');
    }
    return file;
  }

  /// Closes the live database handle, clears stale WAL/SHM files, and
  /// replaces `beecount.sqlite` with [backupFile].
  static Future<void> restoreFromFile(BeeDatabase db, File backupFile) async {
    final dbFile = await _getDatabaseFile();
    final dbPath = dbFile.path;

    // Close open connections so we can safely overwrite the file.
    await db.close();

    // Remove stale WAL/SHM files so SQLite won't replay old frames.
    for (final suffix in const ['-wal', '-shm']) {
      final sidecar = File('$dbPath$suffix');
      if (await sidecar.exists()) {
        await sidecar.delete();
      }
    }

    await backupFile.copy(dbPath);
  }
}
