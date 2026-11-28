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
            case 'getPlatformVersion':
              return '42';
            default:
              return null;
          }
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('getPlatformVersion', () async {
    expect(await platform.getPlatformVersion(), '42');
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
    expect((outcome as CardScanFailure).message, 'Evaluation period ended.');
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
    expect((outcome as CardScanFailure).message, 'Card scan failed.');
  });
}
