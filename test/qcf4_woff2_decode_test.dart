import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon/data/woff2/woff_decoder.dart';

void main() {
  test('QCF4 WOFF2 fonts decode to SFNT with pure Dart Brotli', () {
    final files = Directory('assets/quran/qcf4')
        .listSync()
        .whereType<File>()
        .where((file) => file.path.endsWith('.woff2'))
        .toList();
    expect(files, hasLength(48));
    for (final file in files) {
      final bytes = Uint8List.fromList(file.readAsBytesSync());
      final (result, sfnt) = decodeFontIfWoff(bytes);
      expect(result, WoffDecodeResult.ok, reason: file.path);
      expect(sfnt, isNotNull, reason: file.path);
      expect(sfnt!.length, greaterThan(bytes.length), reason: file.path);
      // SFNT TrueType signature 0x00010000
      expect(sfnt.sublist(0, 4), [0, 1, 0, 0], reason: file.path);
    }
  });
}
