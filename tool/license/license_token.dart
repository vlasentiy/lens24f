import 'dart:convert';

import 'package:cryptography/cryptography.dart';

/// Offline Lens24 license string.
///
/// Shape: `L24.1.<base64url payload>.<base64url ed25519 signature>`
///
/// The signature covers the exact payload bytes inside the token. Verifiers
/// must not rebuild the JSON: key order and spacing are part of the signed
/// message. A later native check copies this rule.
const licenseTokenPrefix = 'L24.1';

final _androidAppIdPattern = RegExp(
  r'^[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z0-9_]+)+$',
);
final _iosBundleIdPattern = RegExp(
  r'^[A-Za-z][A-Za-z0-9-]*(\.[A-Za-z0-9-]+)+$',
);
final _ed25519 = Ed25519();

/// Claims inside a license payload.
class LicenseClaims {
  const LicenseClaims({
    this.iosBundleId,
    this.androidApplicationId,
    required this.issuedAtSeconds,
    this.expiresAtSeconds,
  });

  /// iOS `PRODUCT_BUNDLE_IDENTIFIER`. Null when this license is Android-only.
  final String? iosBundleId;

  /// Android `applicationId`. Null when this license is iOS-only.
  final String? androidApplicationId;

  /// Unix seconds when the license was minted.
  final int issuedAtSeconds;

  /// Unix seconds when the license stops being valid. Null means no expiry.
  final int? expiresAtSeconds;

  /// JSON object bytes that get signed. Field order is fixed.
  String get canonicalJson {
    final fields = <String>[];
    if (iosBundleId != null) {
      fields.add('"ios":${jsonEncode(iosBundleId)}');
    }
    if (androidApplicationId != null) {
      fields.add('"android":${jsonEncode(androidApplicationId)}');
    }
    fields.add('"iat":$issuedAtSeconds');
    if (expiresAtSeconds != null) {
      fields.add('"exp":$expiresAtSeconds');
    }
    return '{${fields.join(',')}}';
  }
}

/// Why [verifyLicense] rejected a string.
enum LicenseStatus { valid, malformed, badSignature, expired, appIdMismatch }

/// Result of checking one license string.
class LicenseCheck {
  const LicenseCheck(this.status, {this.claims});

  final LicenseStatus status;
  final LicenseClaims? claims;

  bool get isValid => status == LicenseStatus.valid;
}

/// Mints a license. [privateSeed] is the 32-byte Ed25519 seed.
Future<String> signLicense(
  LicenseClaims claims, {
  required List<int> privateSeed,
}) async {
  _requireClaims(claims);
  if (privateSeed.length != 32) {
    throw ArgumentError.value(
      privateSeed.length,
      'privateSeed',
      'need 32 bytes',
    );
  }
  final payload = utf8.encode(claims.canonicalJson);
  final keyPair = await _ed25519.newKeyPairFromSeed(privateSeed);
  final signature = await _ed25519.sign(payload, keyPair: keyPair);
  return '$licenseTokenPrefix.${_base64Url(payload)}.${_base64Url(signature.bytes)}';
}

/// Checks the signature, then expiry, then optional app ids.
///
/// Pass [iosBundleId] and/or [androidApplicationId] to require an exact match
/// with the signed claims. Omit a side to skip that side.
Future<LicenseCheck> verifyLicense(
  String token, {
  required List<int> publicKeyBytes,
  String? iosBundleId,
  String? androidApplicationId,
  DateTime? now,
}) async {
  if (publicKeyBytes.length != 32) {
    throw ArgumentError.value(
      publicKeyBytes.length,
      'publicKeyBytes',
      'need 32 bytes',
    );
  }

  final parts = token.split('.');
  if (parts.length != 4 || '${parts[0]}.${parts[1]}' != licenseTokenPrefix) {
    return const LicenseCheck(LicenseStatus.malformed);
  }

  final List<int> payload;
  final List<int> signatureBytes;
  try {
    payload = _base64UrlDecode(parts[2]);
    signatureBytes = _base64UrlDecode(parts[3]);
  } on FormatException {
    return const LicenseCheck(LicenseStatus.malformed);
  }
  if (signatureBytes.length != 64) {
    return const LicenseCheck(LicenseStatus.malformed);
  }

  final publicKey = SimplePublicKey(publicKeyBytes, type: KeyPairType.ed25519);
  final signatureOk = await _ed25519.verify(
    payload,
    signature: Signature(signatureBytes, publicKey: publicKey),
  );
  if (!signatureOk) {
    return const LicenseCheck(LicenseStatus.badSignature);
  }

  final LicenseClaims claims;
  try {
    claims = _parseClaims(utf8.decode(payload));
  } on FormatException {
    return const LicenseCheck(LicenseStatus.malformed);
  }

  final nowSeconds =
      (now ?? DateTime.now()).toUtc().millisecondsSinceEpoch ~/ 1000;
  final expiresAt = claims.expiresAtSeconds;
  if (expiresAt != null && nowSeconds >= expiresAt) {
    return LicenseCheck(LicenseStatus.expired, claims: claims);
  }

  if (iosBundleId != null && claims.iosBundleId != iosBundleId) {
    return LicenseCheck(LicenseStatus.appIdMismatch, claims: claims);
  }
  if (androidApplicationId != null &&
      claims.androidApplicationId != androidApplicationId) {
    return LicenseCheck(LicenseStatus.appIdMismatch, claims: claims);
  }

  return LicenseCheck(LicenseStatus.valid, claims: claims);
}

/// Public key that belongs to [privateSeed].
Future<List<int>> publicKeyForSeed(List<int> privateSeed) async {
  final keyPair = await _ed25519.newKeyPairFromSeed(privateSeed);
  final publicKey = await keyPair.extractPublicKey();
  return publicKey.bytes;
}

String encodeHex(List<int> bytes) {
  final buffer = StringBuffer();
  for (final byte in bytes) {
    buffer.write(byte.toRadixString(16).padLeft(2, '0'));
  }
  return buffer.toString();
}

List<int> decodeHex(String hex) {
  final normalized = hex.trim();
  if (normalized.length.isOdd ||
      !RegExp(r'^[0-9a-fA-F]+$').hasMatch(normalized)) {
    throw const FormatException('expected even-length hex');
  }
  final bytes = <int>[];
  for (var i = 0; i < normalized.length; i += 2) {
    bytes.add(int.parse(normalized.substring(i, i + 2), radix: 16));
  }
  return bytes;
}

void _requireClaims(LicenseClaims claims) {
  final ios = claims.iosBundleId;
  final android = claims.androidApplicationId;
  if (ios == null && android == null) {
    throw ArgumentError(
      'license needs an iOS bundle id, an Android applicationId, or both',
    );
  }
  if (ios != null && !_iosBundleIdPattern.hasMatch(ios)) {
    throw ArgumentError.value(
      ios,
      'iosBundleId',
      'expected a bundle id like com.buyer.app or com.my-company.app',
    );
  }
  if (android != null && !_androidAppIdPattern.hasMatch(android)) {
    throw ArgumentError.value(
      android,
      'androidApplicationId',
      'expected an applicationId like com.buyer.app',
    );
  }
  if (claims.issuedAtSeconds < 0) {
    throw ArgumentError.value(claims.issuedAtSeconds, 'issuedAtSeconds');
  }
  final expiresAt = claims.expiresAtSeconds;
  if (expiresAt != null && expiresAt <= claims.issuedAtSeconds) {
    throw ArgumentError('exp must be later than iat');
  }
}

LicenseClaims _parseClaims(String canonicalJson) {
  final decoded = jsonDecode(canonicalJson);
  if (decoded is! Map) {
    throw const FormatException('payload is not an object');
  }
  final ios = decoded['ios'];
  final android = decoded['android'];
  final issuedAt = decoded['iat'];
  final expiresAt = decoded['exp'];
  if (ios != null && ios is! String) {
    throw const FormatException('ios must be a string');
  }
  if (android != null && android is! String) {
    throw const FormatException('android must be a string');
  }
  if (issuedAt is! int) {
    throw const FormatException('iat must be an int');
  }
  if (expiresAt != null && expiresAt is! int) {
    throw const FormatException('exp must be an int');
  }
  final claims = LicenseClaims(
    iosBundleId: ios as String?,
    androidApplicationId: android as String?,
    issuedAtSeconds: issuedAt,
    expiresAtSeconds: expiresAt as int?,
  );
  _requireClaims(claims);
  if (claims.canonicalJson != canonicalJson) {
    throw const FormatException('payload is not canonical');
  }
  return claims;
}

String _base64Url(List<int> bytes) {
  return base64Url.encode(bytes).replaceAll('=', '');
}

List<int> _base64UrlDecode(String value) {
  final padding = (4 - value.length % 4) % 4;
  return base64Url.decode(value + ('=' * padding));
}
