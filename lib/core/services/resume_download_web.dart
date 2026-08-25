import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// Triggers a browser download by wrapping [bytes] in a Blob and clicking a
/// synthetic anchor with the `download` attribute.
///
/// The object URL is revoked immediately afterwards so the blob does not stay
/// pinned in memory for the life of the tab.
Future<bool> saveFile({
  required Uint8List bytes,
  required String fileName,
  required String mimeType,
}) async {
  final web.Blob blob = web.Blob(
    <JSUint8Array>[bytes.toJS].toJS,
    web.BlobPropertyBag(type: mimeType),
  );

  final String url = web.URL.createObjectURL(blob);
  final web.HTMLAnchorElement anchor =
      web.document.createElement('a') as web.HTMLAnchorElement
        ..href = url
        ..download = fileName
        ..style.display = 'none';

  web.document.body?.appendChild(anchor);
  anchor.click();
  anchor.remove();
  web.URL.revokeObjectURL(url);

  return true;
}
