// Writes database/seed/trails.json from lib/constants/sample_trails.dart.
//
//   dart run tool/export_trails_json.dart
//
// sample_trails.dart stays the single place where trail data is edited.
// Run this after changing it, then run the seed script (database/seed).
import 'dart:convert';
import 'dart:io';

import '../lib/constants/sample_trails.dart';

void main() {
  final out = {
    for (final t in sampleTrails) t.id: t.toMap(),
  };
  final file = File('database/seed/trails.json');
  file.parent.createSync(recursive: true);
  file.writeAsStringSync('${const JsonEncoder.withIndent('  ').convert(out)}\n');
  stdout.writeln('Wrote ${out.length} trails to ${file.path}');
}
