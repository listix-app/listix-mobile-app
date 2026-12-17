import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppVersionInfo {
  final String version;
  final String buildNumber;

  const AppVersionInfo({required this.version, required this.buildNumber});

  static const AppVersionInfo fallback = AppVersionInfo(
    version: String.fromEnvironment('APP_VERSION', defaultValue: '1.0.3'),
    buildNumber: String.fromEnvironment('APP_BUILD_NUMBER', defaultValue: '1'),
  );
}

class AppInfoService {
  static const String defaultChannelName = 'com.nmenag.listix/app_info';

  final MethodChannel _channel;

  AppInfoService({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(defaultChannelName);

  Future<AppVersionInfo> getAppVersion() async {
    try {
      final result = await _channel.invokeMethod<dynamic>('getAppVersion');
      if (result is Map) {
        final version = (result['version'] as String?)?.trim();
        final buildNumber = (result['buildNumber'] as String?)?.trim();
        return AppVersionInfo(
          version: (version != null && version.isNotEmpty)
              ? version
              : AppVersionInfo.fallback.version,
          buildNumber: (buildNumber != null && buildNumber.isNotEmpty)
              ? buildNumber
              : AppVersionInfo.fallback.buildNumber,
        );
      }
      return AppVersionInfo.fallback;
    } on MissingPluginException {
      return AppVersionInfo.fallback;
    } on PlatformException {
      return AppVersionInfo.fallback;
    }
  }
}

final appInfoServiceProvider = Provider<AppInfoService>((ref) {
  return AppInfoService();
});

final appVersionProvider = FutureProvider<AppVersionInfo>((ref) {
  return ref.watch(appInfoServiceProvider).getAppVersion();
});
