import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lens24f/card_scan_options.dart';
import 'package:lens24f/card_scan_result.dart';
import 'package:lens24f/lens24f_method_channel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  MethodChannelLens24f platform = MethodChannelLens24f();
  const MethodChannel channel = MethodChannel('lens24f');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          switch (methodCall.method) {
            case 'initLicense':
              return null;
            case 'scanCard':
              return <String, Object?>{'cardNumber': '42'};
            default:
              return null;
          }
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('initLicense', () async {
    MethodCall? captured;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          captured = methodCall;
          return null;
        });

    await platform.init(license: 'L24.1.payload.sig');
    expect(captured?.method, 'initLicense');
    expect(captured?.arguments, {'license': 'L24.1.payload.sig'});

    await platform.init();
    expect(captured?.method, 'initLicense');
    expect(captured?.arguments, {'license': null});
  });

  test('initLicense invalid_license rethrows', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          throw PlatformException(
            code: 'invalid_license',
            message: 'License string is malformed.',
          );
        });

    expect(
      () => platform.init(license: 'bad'),
      throwsA(
        isA<PlatformException>().having(
          (e) => e.code,
          'code',
          'invalid_license',
        ),
      ),
    );
  });

  test('scanCard sends default CardScanOptions wire map', () async {
    MethodCall? captured;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          captured = methodCall;
          return <String, Object?>{'cardNumber': '1'};
        });

    await platform.scan(const CardScanOptions());
    expect(captured?.method, 'scanCard');
    final args = captured?.arguments as Map<Object?, Object?>;
    expect(args['scanExpirationDate'], true);
    expect(args['scanCardHolder'], true);
    expect(args['vibrationEnabled'], true);
    expect(args['saveCard'], false);
    expect(args['hint'], isNull);
    expect(args['toolbarTitle'], isNull);
    expect(args['manualInputButtonText'], isNull);
    expect(args['bottomHint'], isNull);
    expect(args['frameColor'], isNull);
  });

  test(
    'scanCard sends populated options including saveCard and frameColor',
    () async {
      MethodCall? captured;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
            captured = methodCall;
            return <String, Object?>{'cardNumber': '1'};
          });

      const frame = Color(0x11223344);
      await platform.scan(
        CardScanOptions(
          scanExpirationDate: false,
          scanCardHolder: false,
          vibrationEnabled: false,
          saveCardImage: true,
          localization: const CardScanLocalization(
            scanHint: 'hint',
            toolbarTitle: 'title',
            manualInputButtonText: 'manual',
            bottomHint: 'bottom',
          ),
          frameColor: frame,
        ),
      );

      final args = captured?.arguments as Map<Object?, Object?>;
      expect(args['scanExpirationDate'], false);
      expect(args['scanCardHolder'], false);
      expect(args['vibrationEnabled'], false);
      expect(args['saveCard'], true);
      expect(args['hint'], 'hint');
      expect(args['toolbarTitle'], 'title');
      expect(args['manualInputButtonText'], 'manual');
      expect(args['bottomHint'], 'bottom');
      expect(args['frameColor'], frame.toARGB32());
    },
  );

  test('scan success with full result map', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          return <String, Object?>{
            'cardNumber': '4111111111111111',
            'cardHolderName': 'Jane Doe',
            'expirationDate': '12/28',
            'cardImageBase64': 'Zm9v',
          };
        });

    final outcome = await platform.scan(const CardScanOptions());
    expect(outcome, isA<CardScanSuccess>());
    final card = (outcome as CardScanSuccess).card;
    expect(card.cardNumber, '4111111111111111');
    expect(card.cardHolderName, 'Jane Doe');
    expect(card.expirationDate, '12/28');
    expect(card.cardImageBase64, 'Zm9v');
  });

  test('scan null map returns CardScanFailure', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          return null;
        });

    final outcome = await platform.scan(const CardScanOptions());
    expect(outcome, isA<CardScanFailure>());
    expect((outcome as CardScanFailure).message, 'No card data returned.');
  });

  test('scan success', () async {
    final outcome = await platform.scan(const CardScanOptions());
    expect(outcome, isA<CardScanSuccess>());
    expect((outcome as CardScanSuccess).card.cardNumber, '42');
  });

  test('scan cancelled', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          throw PlatformException(
            code: 'cancelled',
            message: 'Card scan was cancelled.',
          );
        });

    expect(
      await platform.scan(const CardScanOptions()),
      isA<CardScanCancelled>(),
    );
  });

  test('scan manual input', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          throw PlatformException(
            code: 'manual_input',
            message: 'Card scan was cancelled.',
          );
        });

    expect(
      await platform.scan(const CardScanOptions()),
      isA<CardScanManualInput>(),
    );
  });

  test('scan license required', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          throw PlatformException(
            code: 'license_required',
            message: 'Evaluation period ended.',
          );
        });

    final outcome = await platform.scan(const CardScanOptions());
    expect(outcome, isA<CardScanFailure>());
    final failure = outcome as CardScanFailure;
    expect(failure.message, 'Evaluation period ended.');
    expect(failure.code, 'license_required');
  });

  test('scan camera permission denied', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          throw PlatformException(
            code: 'camera_permission_denied',
            message: 'Camera permission denied.',
          );
        });

    final outcome = await platform.scan(const CardScanOptions());
    expect(outcome, isA<CardScanFailure>());
    final failure = outcome as CardScanFailure;
    expect(failure.message, 'Camera permission denied.');
    expect(failure.code, 'camera_permission_denied');
  });

  test('scan failure', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          throw PlatformException(
            code: 'scan_failed',
            message: 'Card scan failed.',
          );
        });

    final outcome = await platform.scan(const CardScanOptions());
    expect(outcome, isA<CardScanFailure>());
    final failure = outcome as CardScanFailure;
    expect(failure.message, 'Card scan failed.');
    expect(failure.code, 'scan_failed');
  });

  test('scan already_scanning rethrows', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          throw PlatformException(
            code: 'already_scanning',
            message: 'A card scan is already in progress.',
          );
        });

    expect(
      () => platform.scan(const CardScanOptions()),
      throwsA(
        isA<PlatformException>().having(
          (e) => e.code,
          'code',
          'already_scanning',
        ),
      ),
    );
  });

  test('scan no_activity rethrows', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          throw PlatformException(
            code: 'no_activity',
            message: 'Plugin is not attached to an Activity.',
          );
        });

    expect(
      () => platform.scan(const CardScanOptions()),
      throwsA(
        isA<PlatformException>().having((e) => e.code, 'code', 'no_activity'),
      ),
    );
  });
}
