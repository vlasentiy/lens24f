import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';

// ignore: depend_on_referenced_packages
import '../tool/license/license_token.dart';

void main() {
  test('sign and verify a dual-platform license', () async {
    final keyPair = await Ed25519().newKeyPair();
    final privateSeed = await keyPair.extractPrivateKeyBytes();
    final publicKey = (await keyPair.extractPublicKey()).bytes;

    const claims = LicenseClaims(
      iosBundleId: 'com.vlasentiy.lens24fExample',
      androidApplicationId: 'com.vlasentiy.lens24f_example',
      issuedAtSeconds: 1_700_000_000,
    );

    final token = await signLicense(claims, privateSeed: privateSeed);
    expect(token.startsWith('L24.1.'), isTrue);

    final check = await verifyLicense(
      token,
      publicKeyBytes: publicKey,
      iosBundleId: claims.iosBundleId,
      androidApplicationId: claims.androidApplicationId,
      now: DateTime.utc(2024),
    );
    expect(check.isValid, isTrue);
    expect(check.claims!.canonicalJson, claims.canonicalJson);
  });

  test('tampered signature is rejected', () async {
    final keyPair = await Ed25519().newKeyPair();
    final privateSeed = await keyPair.extractPrivateKeyBytes();
    final publicKey = (await keyPair.extractPublicKey()).bytes;

    final token = await signLicense(
      const LicenseClaims(
        iosBundleId: 'com.buyer.app',
        issuedAtSeconds: 1_700_000_000,
      ),
      privateSeed: privateSeed,
    );

    final parts = token.split('.');
    final payload = parts[2];
    final tamperedPayload = payload.replaceFirst('a', 'b');
    expect(tamperedPayload, isNot(equals(payload)));
    final tampered = '${parts[0]}.${parts[1]}.$tamperedPayload.${parts[3]}';

    final check = await verifyLicense(
      tampered,
      publicKeyBytes: publicKey,
      iosBundleId: 'com.buyer.app',
    );
    expect(check.status, LicenseStatus.badSignature);
  });

  test('expired license is rejected', () async {
    final keyPair = await Ed25519().newKeyPair();
    final privateSeed = await keyPair.extractPrivateKeyBytes();
    final publicKey = (await keyPair.extractPublicKey()).bytes;

    final token = await signLicense(
      const LicenseClaims(
        androidApplicationId: 'com.buyer.app',
        issuedAtSeconds: 1_700_000_000,
        expiresAtSeconds: 1_700_086_400,
      ),
      privateSeed: privateSeed,
    );

    final check = await verifyLicense(
      token,
      publicKeyBytes: publicKey,
      androidApplicationId: 'com.buyer.app',
      now: DateTime.fromMillisecondsSinceEpoch(1_700_086_400_000, isUtc: true),
    );
    expect(check.status, LicenseStatus.expired);
  });

  test('wrong bundle id is rejected', () async {
    final keyPair = await Ed25519().newKeyPair();
    final privateSeed = await keyPair.extractPrivateKeyBytes();
    final publicKey = (await keyPair.extractPublicKey()).bytes;

    final token = await signLicense(
      const LicenseClaims(
        iosBundleId: 'com.buyer.app',
        issuedAtSeconds: 1_700_000_000,
      ),
      privateSeed: privateSeed,
    );

    final check = await verifyLicense(
      token,
      publicKeyBytes: publicKey,
      iosBundleId: 'com.other.app',
    );
    expect(check.status, LicenseStatus.appIdMismatch);
  });
}
