import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'card_scan_options.dart';
import 'card_scan_result.dart';
import 'lens24f_method_channel.dart';

abstract class Lens24fPlatform extends PlatformInterface {
  /// Constructs a Lens24fPlatform.
  Lens24fPlatform() : super(token: _token);

  static final Object _token = Object();

  static Lens24fPlatform _instance = MethodChannelLens24f();

  /// The default instance of [Lens24fPlatform] to use.
  ///
  /// Defaults to [MethodChannelLens24f].
  static Lens24fPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [Lens24fPlatform] when
  /// they register themselves.
  static set instance(Lens24fPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }

  /// Stores [license] on the native side for later verification.
  ///
  /// Pass `null` or omit to clear a previously set license (evaluation mode).
  Future<void> init({String? license}) {
    throw UnimplementedError('init() has not been implemented.');
  }

  Future<CardScanResult> scan(CardScanOptions options) {
    throw UnimplementedError('scan() has not been implemented.');
  }
}
