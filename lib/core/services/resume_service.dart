import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../data/portfolio_data.dart';
import 'resume_download_stub.dart'
    if (dart.library.js_interop) 'resume_download_web.dart';

/// Loads the bundled résumé and hands it to the browser as a file download.
///
/// The PDF lives in `assets/resume/` and is read through [rootBundle], so the
/// same file is used by both the download button and any future in-page
/// preview — there is no second copy to keep in sync.
class ResumeService {
  const ResumeService._();

  static Future<bool> download() async {
    try {
      final ByteData data =
          await rootBundle.load(PortfolioData.resumeAssetPath);
      final Uint8List bytes = data.buffer
          .asUint8List(data.offsetInBytes, data.lengthInBytes);

      return saveFile(
        bytes: bytes,
        fileName: PortfolioData.resumeFileName,
        mimeType: 'application/pdf',
      );
    } catch (error, stack) {
      debugPrint('Résumé download failed: $error\n$stack');
      return false;
    }
  }
}
