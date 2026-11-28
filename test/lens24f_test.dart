import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'package:lens24f/lens24f.dart';
import 'package:lens24f/lens24f_method_channel.dart';
import 'package:lens24f/lens24f_platform_interface.dart';

class MockLens24fPlatform
    with MockPlatformInterfaceMixin
    implements Lens24fPlatform {
  @override
  Future<String?> getPlatformVersion() => Future.value('42');

  String? lastInitLicense;

  @override
  Future<void> init({String? license}) async {
    lastInitLicense = license;
  }

  @override
  Future<CardScanResult> scan(CardScanOptions options) {
    return Future.value(
      const CardScanSuccess(ScannedCard(cardNumber: '4111111111111111')),
    );
  }
}

void main() {
  final Lens24fPlatform initialPlatform = Lens24fPlatform.instance;

  test('$MethodChannelLens24f is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelLens24f>());
  });

  test('getPlatformVersion', () async {
    Lens24f lens24fPlugin = Lens24f();
    MockLens24fPlatform fakePlatform = MockLens24fPlatform();
    Lens24fPlatform.instance = fakePlatform;

    expect(await lens24fPlugin.getPlatformVersion(), '42');
  });

  test('scan', () async {
    Lens24f lens24fPlugin = Lens24f();
    MockLens24fPlatform fakePlatform = MockLens24fPlatform();
    Lens24fPlatform.instance = fakePlatform;

    final outcome = await lens24fPlugin.scan();
    expect(outcome, isA<CardScanSuccess>());
    expect((outcome as CardScanSuccess).card.cardNumber, '4111111111111111');
  });

  test('init forwards license to platform', () async {
    MockLens24fPlatform fakePlatform = MockLens24fPlatform();
    Lens24fPlatform.instance = fakePlatform;

    await Lens24f.init(license: 'L24.1.test');
    expect(fakePlatform.lastInitLicense, 'L24.1.test');

    await Lens24f.init();
    expect(fakePlatform.lastInitLicense, isNull);
  });
}
