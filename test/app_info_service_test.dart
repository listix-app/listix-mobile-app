import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:listix/src/core/services/app_info_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel(AppInfoService.defaultChannelName);

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('returns version and buildNumber from platform channel', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          expect(call.method, 'getAppVersion');
          return {'version': '2.4.1', 'buildNumber': '42'};
        });

    final service = AppInfoService();
    final info = await service.getAppVersion();

    expect(info.version, '2.4.1');
    expect(info.buildNumber, '42');
  });

  test('falls back when map fields are empty or missing', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (_) async {
          return {'version': '  ', 'buildNumber': ''};
        });

    final info = await AppInfoService().getAppVersion();

    expect(info.version, AppVersionInfo.fallback.version);
    expect(info.buildNumber, AppVersionInfo.fallback.buildNumber);
  });

  test('falls back when platform returns non-map value', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (_) async => null);

    final info = await AppInfoService().getAppVersion();

    expect(info.version, AppVersionInfo.fallback.version);
    expect(info.buildNumber, AppVersionInfo.fallback.buildNumber);
  });

  test('falls back on MissingPluginException', () async {
    final info = await AppInfoService().getAppVersion();

    expect(info.version, AppVersionInfo.fallback.version);
    expect(info.buildNumber, AppVersionInfo.fallback.buildNumber);
  });

  test('falls back on PlatformException', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (_) async {
          throw PlatformException(code: 'ERR', message: 'boom');
        });

    final info = await AppInfoService().getAppVersion();

    expect(info.version, AppVersionInfo.fallback.version);
    expect(info.buildNumber, AppVersionInfo.fallback.buildNumber);
  });

  test('appVersionProvider resolves from appInfoServiceProvider', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (_) async {
          return {'version': '3.0.0', 'buildNumber': '10'};
        });

    final container = ProviderContainer();
    addTearDown(container.dispose);

    final info = await container.read(appVersionProvider.future);

    expect(info.version, '3.0.0');
    expect(info.buildNumber, '10');
  });
}
