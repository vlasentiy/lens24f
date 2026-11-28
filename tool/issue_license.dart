import 'dart:io';

import 'package:cryptography/cryptography.dart';

import 'license/license_token.dart';

/// Mints Lens24 license strings on your machine.
///
/// The private key never leaves your machine. Default path:
/// `tool/keys/ed25519_private.hex`, or set `LENS24_LICENSE_SEED_FILE`.
/// Buyers only receive the printed license string.
///
/// ```
/// dart run tool/issue_license.dart --generate-keys
/// dart run tool/issue_license.dart --ios com.buyer.app --android com.buyer.app
/// dart run tool/issue_license.dart --verify 'L24.1....' --ios com.buyer.app
/// ```
Future<void> main(List<String> args) async {
  final options = _Options.parse(args);
  if (options.help) {
    stdout.writeln(_usage);
    return;
  }

  final root = _packageRoot();
  final seedPath = Platform.environment['LENS24_LICENSE_SEED_FILE'];
  final privateKeyFile = File(
    seedPath ?? '${root.path}/tool/keys/ed25519_private.hex',
  );
  final publicKeyFile = File('${root.path}/tool/keys/license_public_key.dart');

  if (options.generateKeys) {
    await _generateKeys(
      privateKeyFile: privateKeyFile,
      publicKeyFile: publicKeyFile,
      force: options.force,
    );
    return;
  }

  if (!privateKeyFile.existsSync()) {
    _fail(
      'No private key at ${privateKeyFile.path}. Run with --generate-keys first.',
    );
  }
  final privateSeed = decodeHex(privateKeyFile.readAsStringSync());
  final publicKey = await publicKeyForSeed(privateSeed);

  if (options.verifyToken != null) {
    final check = await verifyLicense(
      options.verifyToken!,
      publicKeyBytes: publicKey,
      iosBundleId: options.iosBundleId,
      androidApplicationId: options.androidApplicationId,
    );
    stdout.writeln(check.status.name);
    if (check.claims != null) {
      stdout.writeln(check.claims!.canonicalJson);
    }
    if (!check.isValid) {
      exitCode = 1;
    }
    return;
  }

  final issuedAt =
      options.issuedAtSeconds ??
      DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;
  final claims = LicenseClaims(
    iosBundleId: options.iosBundleId,
    androidApplicationId: options.androidApplicationId,
    issuedAtSeconds: issuedAt,
    expiresAtSeconds: options.expiresAtSeconds,
  );
  final token = await signLicense(claims, privateSeed: privateSeed);
  stderr.writeln('Signed ${claims.canonicalJson}');
  stdout.writeln(token);
}

Future<void> _generateKeys({
  required File privateKeyFile,
  required File publicKeyFile,
  required bool force,
}) async {
  if (privateKeyFile.existsSync() && !force) {
    _fail(
      'Private key already exists at ${privateKeyFile.path}.\n'
      'Refusing to replace it, because existing licenses would stop verifying.\n'
      'Pass --force only if you intend to rotate the key.',
    );
  }

  final keyPair = await Ed25519().newKeyPair();
  final privateSeed = await keyPair.extractPrivateKeyBytes();
  final publicKey = await keyPair.extractPublicKey();
  privateKeyFile.parent.createSync(recursive: true);
  privateKeyFile.writeAsStringSync('${encodeHex(privateSeed)}\n');
  if (!Platform.isWindows) {
    await Process.run('chmod', ['600', privateKeyFile.path]);
  }
  publicKeyFile.writeAsStringSync(_publicKeyDart(publicKey.bytes));
  stderr
    ..writeln('Wrote private key (gitignored): ${privateKeyFile.path}')
    ..writeln('Wrote public key: ${publicKeyFile.path}')
    ..writeln('Public key hex: ${encodeHex(publicKey.bytes)}')
    ..writeln('Do not email or commit the private key.');
}

String _publicKeyDart(List<int> bytes) {
  final hex = encodeHex(bytes);
  final byteList = bytes.join(', ');
  return '''
/// Ed25519 public key for Lens24 license strings.
///
/// Safe to publish. This key cannot mint licenses.
/// Later iOS and Android verifiers copy [licensePublicKeyBytes].
const String licensePublicKeyHex = '$hex';

const List<int> licensePublicKeyBytes = <int>[$byteList];
''';
}

Directory _packageRoot() {
  var dir = File.fromUri(Platform.script).absolute.parent;
  while (true) {
    if (File('${dir.path}/pubspec.yaml').existsSync() &&
        File(
          '${dir.path}/pubspec.yaml',
        ).readAsStringSync().contains('name: lens24f')) {
      return dir;
    }
    final parent = dir.parent;
    if (parent.path == dir.path) {
      return Directory.current;
    }
    dir = parent;
  }
}

void _fail(String message) {
  stderr.writeln(message);
  exit(64);
}

const _usage = '''
Usage:
  dart run tool/issue_license.dart --generate-keys [--force]
  dart run tool/issue_license.dart --ios <bundle-id> [--android <applicationId>] [--days <n> | --exp <unix>]
  dart run tool/issue_license.dart --android <applicationId> [--ios <bundle-id>] [--days <n> | --exp <unix>]
  dart run tool/issue_license.dart --verify <token> [--ios <bundle-id>] [--android <applicationId>]

At least one of --ios or --android is required when minting.
--days sets expiry to that many days after issue. Omit it for a license that does not expire.
''';

class _Options {
  const _Options({
    required this.help,
    required this.generateKeys,
    required this.force,
    this.iosBundleId,
    this.androidApplicationId,
    this.expiresAtSeconds,
    this.issuedAtSeconds,
    this.verifyToken,
  });

  final bool help;
  final bool generateKeys;
  final bool force;
  final String? iosBundleId;
  final String? androidApplicationId;
  final int? expiresAtSeconds;
  final int? issuedAtSeconds;
  final String? verifyToken;

  static _Options parse(List<String> args) {
    if (args.isEmpty || args.contains('--help') || args.contains('-h')) {
      return const _Options(help: true, generateKeys: false, force: false);
    }

    String? ios;
    String? android;
    String? verify;
    int? days;
    int? exp;
    int? iat;
    var generate = false;
    var force = false;

    for (var i = 0; i < args.length; i++) {
      String take() {
        if (i + 1 >= args.length) {
          _fail('Missing value after ${args[i]}');
        }
        return args[++i];
      }

      switch (args[i]) {
        case '--generate-keys':
          generate = true;
        case '--force':
          force = true;
        case '--ios':
          ios = take();
        case '--android':
          android = take();
        case '--verify':
          verify = take();
        case '--days':
          days = _integer(take(), '--days');
        case '--exp':
          exp = _integer(take(), '--exp');
        case '--iat':
          iat = _integer(take(), '--iat');
        default:
          _fail('Unknown argument ${args[i]}\n\n$_usage');
      }
    }

    if (generate) {
      return _Options(help: false, generateKeys: true, force: force);
    }
    if (days != null && exp != null) {
      _fail('Pass only one of --days or --exp');
    }
    if (verify == null && ios == null && android == null) {
      _fail('Pass --ios, --android, or both.\n\n$_usage');
    }

    final issuedAt =
        iat ?? DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;
    final expiresAt = exp ?? (days == null ? null : issuedAt + days * 86400);
    return _Options(
      help: false,
      generateKeys: false,
      force: force,
      iosBundleId: ios,
      androidApplicationId: android,
      expiresAtSeconds: expiresAt,
      issuedAtSeconds: iat == null && verify != null ? null : issuedAt,
      verifyToken: verify,
    );
  }
}

int _integer(String value, String flag) {
  final parsed = int.tryParse(value);
  if (parsed == null || parsed < 0) {
    _fail('$flag expects a non-negative integer');
  }
  return parsed!;
}
