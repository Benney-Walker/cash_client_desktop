import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Flutter runs this before every test file in this folder.
///
/// Tests draw text in a font whose letters are all 1 em wide squares, so
/// text comes out far wider than in the app and lays out differently. The
/// app's own font is loaded here so the tests measure text as the app does.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await _loadInter();
  await testMain();
}

const String _fontFamily = 'Inter';
const String _fontFolder = 'assets/fonts/inter';
const List<String> _fontFiles = [
  'Inter-Regular.ttf',
  'Inter-Medium.ttf',
  'Inter-SemiBold.ttf',
  'Inter-Bold.ttf',
];

Future<void> _loadInter() async {
  final loader = FontLoader(_fontFamily);
  for (final file in _fontFiles) {
    final bytes = File('$_fontFolder/$file').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}
