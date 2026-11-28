// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';

import 'license_token.dart';

/// Writes [test/fixtures/license_vectors.json] for cross-platform verifier tests.
Future<void> main() async {
  final seed = List<int>.generate(32, (i) => i + 1);
  final publicKey = await publicKeyForSeed(seed);

  const dual = LicenseClaims(
    iosBundleId: 'com.test.vectors',
    androidApplicationId: 'com.test.vectors',
    issuedAtSeconds: 1_700_000_000,
    expiresAtSeconds: 1_800_000_000,
  );
  const iosOnly = LicenseClaims(
    iosBundleId: 'com.test.vectors',
    issuedAtSeconds: 1_700_000_000,
  );
  const expired = LicenseClaims(
    androidApplicationId: 'com.test.vectors',
    issuedAtSeconds: 1_700_000_000,
    expiresAtSeconds: 1_700_086_400,
  );
  const hyphenIos = LicenseClaims(
    iosBundleId: 'com.my-company.app',
    issuedAtSeconds: 1_700_000_000,
  );

  final validToken = await signLicense(dual, privateSeed: seed);
  final iosOnlyToken = await signLicense(iosOnly, privateSeed: seed);
  final expiredToken = await signLicense(expired, privateSeed: seed);
  final hyphenToken = await signLicense(hyphenIos, privateSeed: seed);

  final root = Directory.current;
  final out = File('${root.path}/test/fixtures/license_vectors.json');
  out.parent.createSync(recursive: true);
  final jsonBody = const JsonEncoder.withIndent('  ').convert({
      'publicKeyHex': encodeHex(publicKey),
      'validToken': validToken,
      'iosOnlyToken': iosOnlyToken,
      'expiredToken': expiredToken,
      'hyphenIosToken': hyphenToken,
      'bundleId': 'com.test.vectors',
      'androidApplicationId': 'com.test.vectors',
      'hyphenIosBundleId': 'com.my-company.app',
      'validNowUnix': 1_750_000_000,
      'expiredNowUnix': 1_700_086_400,
    });
  out.writeAsStringSync(jsonBody);

  final androidRes = File(
    '${root.path}/android/src/test/resources/license_vectors.json',
  );
  androidRes.parent.createSync(recursive: true);
  androidRes.writeAsStringSync(jsonBody);

  print('Wrote ${out.path}');
  print('Wrote ${androidRes.path}');
}
