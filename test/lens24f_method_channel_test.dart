import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../lib/lens24f_method_channel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  MethodChannelLens24f platform = MethodChannelLens24f();
  const MethodChannel channel = MethodChannel('lens24f');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (MethodCall methodCall) async {
        if (methodCall.method == 'scanCard') {
          return <String, Object?>{'cardNumber': '42'};
        }
        return '42';
      },
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
  });

  test('getPlatformVersion', () async {
    expect(await platform.getPlatformVersion(), '42');
  });

  test('scanCard', () async {
    expect((await platform.scanCard()).cardNumber, '42');
  });
}
