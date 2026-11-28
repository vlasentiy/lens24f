import 'package:flutter_test/flutter_test.dart';
import 'package:lens24f/lens24f.dart';
import 'package:lens24f_example/integration/example_lens24.dart';

void main() {
  group('presentScanResult', () {
    test('license_required uses dedicated headline and detail', () {
      const result = CardScanFailure(
        'Evaluation period ended.',
        code: 'license_required',
      );
      final presentation = presentScanResult(result);
      expect(presentation.headline, 'License required');
      expect(presentation.detail, contains('Evaluation period ended.'));
      expect(presentation.detail, contains('commercial license'));
    });

    test('scan_failed uses dedicated headline', () {
      const result = CardScanFailure('Card scan failed.', code: 'scan_failed');
      final presentation = presentScanResult(result);
      expect(presentation.headline, 'Scan failed');
      expect(presentation.detail, 'Card scan failed.');
    });

    test('camera_permission_denied suggests Settings', () {
      const result = CardScanFailure(
        'Camera permission denied.',
        code: 'camera_permission_denied',
      );
      final presentation = presentScanResult(result);
      expect(presentation.headline, 'Camera access required');
      expect(presentation.detail, contains('Settings'));
    });

    test('manual input clarifies result type', () {
      final presentation = presentScanResult(const CardScanManualInput());
      expect(presentation.headline, 'Manual input');
      expect(
        presentation.detail,
        contains('Native cancel wording does not apply'),
      );
    });
  });
}
