import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class InstagramUsageService {
  static const _channel = MethodChannel('focus360/instagram_usage');

  bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<bool> hasAccess() async => supported
      ? await _channel.invokeMethod<bool>('hasUsageAccess') ?? false
      : false;

  Future<void> openUsageSettings() async {
    if (supported) await _channel.invokeMethod<void>('openUsageSettings');
  }

  Future<void> configure(bool enabled, int limitMinutes) async {
    if (supported) {
      await _channel.invokeMethod<void>('configure', {
        'enabled': enabled,
        'limitMinutes': limitMinutes,
      });
    }
  }

  Future<int> minutesToday() async =>
      supported ? await _channel.invokeMethod<int>('minutesToday') ?? 0 : 0;

  Future<void> checkNow() async {
    if (supported) await _channel.invokeMethod<void>('checkNow');
  }
}

final instagramUsage = InstagramUsageService();
