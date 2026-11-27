import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Runs before every test file (Flutter convention).
///
/// flutter_test renders unknown fonts with a square-glyph test font, which
/// makes text far wider than on a device (the auth footer then wraps onto
/// 3 lines). Load the real fonts so layout tests measure like a phone:
/// - Poppins from assets/fonts (bundled app font)
/// - Roboto from the Flutter SDK (footer font, Android system font)
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();

  await _loadFont('Poppins', [
    'assets/fonts/Poppins-Regular.ttf',
    'assets/fonts/Poppins-Medium.ttf',
    'assets/fonts/Poppins-SemiBold.ttf',
    'assets/fonts/Poppins-Bold.ttf',
  ]);

  await _loadFont('Prompt', ['assets/fonts/Prompt-Medium.ttf']);

  // Variable font (wght 400–800): weight comes from fontVariations.
  await _loadFont('Sen', ['assets/fonts/Sen-Variable.ttf']);

  await _loadFont('Lato', ['assets/fonts/Lato-Regular.ttf']);

  final flutterRoot =
      Platform.environment['FLUTTER_ROOT'] ??
      File(Platform.resolvedExecutable).parent.parent.parent.parent.parent.path;
  await _loadFont('Roboto', [
    '$flutterRoot/bin/cache/artifacts/material_fonts/roboto-regular.ttf',
  ]);

  await testMain();
}

Future<void> _loadFont(String family, List<String> paths) async {
  final loader = FontLoader(family);
  var any = false;
  for (final path in paths) {
    final file = File(path);
    if (!file.existsSync()) continue;
    final bytes = await file.readAsBytes();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
    any = true;
  }
  if (any) await loader.load();
}
