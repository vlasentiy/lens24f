import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import '../lib/lens24f.dart';
import '../lib/lens24f_method_channel.dart';
import '../lib/lens24f_platform_interface.dart';

class MockLens24fPlatform
    with MockPlatformInterfaceMixin
    implements Lens24fPlatform {

  @override
  Future<String?> getPlatformVersion() => Future.value('42');

  @override
  Future<ScannedCard> scanCard({
    bool scanExpirationDate = true,
    bool scanCardHolder = true,
    bool vibrationEnabled = true,
    bool saveCard = false,
    String? hint,
    String? toolbarTitle,
    String? manualInputButtonText,
    String? bottomHint,
    Color? frameColor,
  }) {
    return Future.value(const ScannedCard(cardNumber: '4111111111111111'));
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

  test('scanCard', () async {
    Lens24f lens24fPlugin = Lens24f();
    MockLens24fPlatform fakePlatform = MockLens24fPlatform();
    Lens24fPlatform.instance = fakePlatform;

    expect((await lens24fPlugin.scanCard()).cardNumber, '4111111111111111');
  });
}
