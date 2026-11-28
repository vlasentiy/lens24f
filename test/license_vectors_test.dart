import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// ignore: depend_on_referenced_packages
import '../tool/license/license_token.dart';

void main() {
  late Map<String, dynamic> vectors;

  setUp(() {
    final file = File('test/fixtures/license_vectors.json');
    expect(
      file.existsSync(),
      isTrue,
      reason: 'run: dart run tool/license/generate_test_vectors.dart',
    );
    vectors = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  });

  test('Dart-minted vectors verify with fixture public key', () async {
    final publicKey = decodeHex(vectors['publicKeyHex'] as String);
    final bundleId = vectors['bundleId'] as String;
    final androidId = vectors['androidApplicationId'] as String;
    final validNow = DateTime.fromMillisecondsSinceEpoch(
      (vectors['validNowUnix'] as int) * 1000,
      isUtc: true,
    );
    final expiredNow = DateTime.fromMillisecondsSinceEpoch(
      (vectors['expiredNowUnix'] as int) * 1000,
      isUtc: true,
    );

    expect(
      (await verifyLicense(
        vectors['validToken'] as String,
        publicKeyBytes: publicKey,
        iosBundleId: bundleId,
        androidApplicationId: androidId,
        now: validNow,
      )).isValid,
      isTrue,
    );

    expect(
      (await verifyLicense(
        vectors['iosOnlyToken'] as String,
        publicKeyBytes: publicKey,
        androidApplicationId: androidId,
        now: validNow,
      )).status,
      LicenseStatus.appIdMismatch,
    );

    expect(
      (await verifyLicense(
        vectors['expiredToken'] as String,
        publicKeyBytes: publicKey,
        androidApplicationId: androidId,
        now: expiredNow,
      )).status,
      LicenseStatus.expired,
    );

    expect(
      (await verifyLicense(
        vectors['hyphenIosToken'] as String,
        publicKeyBytes: publicKey,
        iosBundleId: vectors['hyphenIosBundleId'] as String,
        now: validNow,
      )).isValid,
      isTrue,
    );
  });
}
