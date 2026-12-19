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

  Future<List<Map<String, String>>> installedApps() async {
    if (!supported) return [];
    final raw = await _channel.invokeListMethod<dynamic>('installedApps') ?? [];
    return raw.map((entry) => Map<String, String>.from(entry as Map)).toList();
  }

  Future<void> configure(
    bool enabled,
    int limitMinutes, {
    String packageName = 'com.instagram.android',
    String appName = 'Instagram',
  }) async {
    if (supported) {
      await _channel.invokeMethod<void>('configure', {
        'enabled': enabled,
        'limitMinutes': limitMinutes,
        'packageName': packageName,
        'appName': appName,
      });
    }
  }

  Future<int> minutesToday([
    String packageName = 'com.instagram.android',
  ]) async => supported
      ? await _channel.invokeMethod<int>('minutesToday', {
              'packageName': packageName,
            }) ??
            0
      : 0;

  Future<void> checkNow() async {
    if (supported) await _channel.invokeMethod<void>('checkNow');
  }
}

final instagramUsage = InstagramUsageService();
