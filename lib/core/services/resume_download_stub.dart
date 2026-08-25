import 'dart:typed_data';

/// Non-web fallback. The portfolio only targets Flutter Web, so this exists
/// purely to keep the conditional import (and `flutter test`) compiling.
Future<bool> saveFile({
  required Uint8List bytes,
  required String fileName,
  required String mimeType,
}) async =>
    false;
