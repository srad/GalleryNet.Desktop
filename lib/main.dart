import 'dart:io';

import 'package:flutter/material.dart';

import 'mirror/mirror_database.dart';

/// TEMPORARY phase-1 scaffold entry point.
///
/// Its only job right now is to prove the local database actually opens on
/// Windows. That is worth doing before any feature work because native SQLite
/// arrives through `package:sqlite3` v3 **build hooks** rather than a Flutter
/// plugin, which is the one dependency in this app that can fail at run time
/// while `flutter analyze` stays perfectly clean.
///
/// Replaced by the tray shell in the next step.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final report = await _probeDatabase();
  // ignore: avoid_print
  print('DB PROBE: $report');

  if (Platform.environment['GALLERYNET_PROBE_ONLY'] == '1') {
    exit(report.startsWith('ok') ? 0 : 1);
  }

  runApp(_ProbeApp(report: report));
}

Future<String> _probeDatabase() async {
  final db = MirrorDatabase();
  try {
    await db.replaceAll([
      MirrorEntriesCompanion.insert(
        mediaId: 'probe-1',
        relativePath: 'Photos/2026/2026-08-05_probe.jpg',
        sizeBytes: 1,
        modifiedAt: DateTime.utc(2026, 8, 5),
        state: MirrorEntryState.indexed,
      ),
    ]);
    final count = await db.countEntries();
    await db.removeMedia(['probe-1']);
    final after = await db.countEntries();
    return 'ok — wrote 1, read $count, deleted to $after';
  } catch (error) {
    return 'FAILED — $error';
  } finally {
    await db.close();
  }
}

class _ProbeApp extends StatelessWidget {
  const _ProbeApp({required this.report});

  final String report;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GalleryNet',
      home: Scaffold(
        body: Center(child: Text(report)),
      ),
    );
  }
}
