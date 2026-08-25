import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:arun_portfolio/data/portfolio_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Bundled assets', () {
    test('the resume PDF is bundled and is a real PDF', () async {
      final ByteData data =
          await rootBundle.load(PortfolioData.resumeAssetPath);

      expect(data.lengthInBytes, greaterThan(1000),
          reason: 'Resume looks empty or truncated');

      // %PDF-  — the file must actually be a PDF, not a renamed placeholder.
      final Uint8List head = data.buffer.asUint8List(0, 5);
      expect(String.fromCharCodes(head), '%PDF-');
    });

    test('the download filename ends in .pdf', () {
      expect(PortfolioData.resumeFileName, endsWith('.pdf'));
      expect(PortfolioData.resumeAssetPath,
          endsWith(PortfolioData.resumeFileName));
    });
  });
}
