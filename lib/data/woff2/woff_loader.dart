import 'package:flutter/services.dart';

import 'woff_decoder.dart';

/// Loads a WOFF / WOFF2 / TTF / OTF asset and registers it with Flutter.
Future<bool> loadWoffFontFromAsset({
  required String fontFamily,
  required String assetPath,
  AssetBundle? bundle,
}) async {
  final byteData = await (bundle ?? rootBundle).load(assetPath);
  return loadWoffFontFromBytes(
    fontFamily: fontFamily,
    bytes: byteData.buffer.asUint8List(
      byteData.offsetInBytes,
      byteData.lengthInBytes,
    ),
  );
}

/// Decodes WOFF bytes if needed, then registers the SFNT with [FontLoader].
Future<bool> loadWoffFontFromBytes({
  required String fontFamily,
  required Uint8List bytes,
}) async {
  final (decodeResult, sfntBytes) = decodeFontIfWoff(bytes);

  final Uint8List ttfBytes;
  switch (decodeResult) {
    case WoffDecodeResult.notWoff:
      ttfBytes = bytes;
    case WoffDecodeResult.ok:
      ttfBytes = sfntBytes!;
    case WoffDecodeResult.woff2Unsupported:
    case WoffDecodeResult.malformed:
      return false;
  }

  final loader = FontLoader(fontFamily);
  loader.addFont(Future.value(ByteData.sublistView(ttfBytes)));
  await loader.load();
  return true;
}
