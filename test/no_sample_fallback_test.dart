import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Example data lives in Firestore (SeedService); no in-memory sample
/// fallback may come back into the app.
void main() {
  test('lib/ has no in-memory sample fallback left', () {
    const forbidden = [
      'SampleData.',
      'AdminSampleData',
      'AdminSampleStore',
      'SampleOrders',
      'showSampleData',
      'showSampleOrders',
      'SampleChip',
      'sampleNotSaved',
      'Sample data - not saved',
      'enabledOverride',
      'sample_orders.dart',
      'admin_sample_data.dart',
    ];
    final hits = <String>[];
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      final text = file.readAsStringSync();
      for (final word in forbidden) {
        if (text.contains(word)) hits.add('${file.path}: $word');
      }
    }
    expect(hits, isEmpty);
    expect(File('lib/data/sample_orders.dart').existsSync(), isFalse);
    expect(File('lib/data/admin_sample_data.dart').existsSync(), isFalse);
    expect(File('lib/widgets/sample_chip.dart').existsSync(), isFalse);
  });
}
