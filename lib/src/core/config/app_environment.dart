import 'package:flutter/services.dart' show appFlavor;

enum AppEnvironment { dev, preview, prod }

abstract final class AppEnvironmentConfig {
  static const String _envName = String.fromEnvironment('APP_ENV');

  static String resolveName({required String envName, String? flavor}) {
    if (envName.trim().isNotEmpty) return envName;
    if (flavor != null && flavor.trim().isNotEmpty) return flavor;
    return 'dev';
  }

  static String get rawName =>
      resolveName(envName: _envName, flavor: appFlavor);

  static AppEnvironment get current => parse(rawName);

  static AppEnvironment parse(String name) =>
      switch (name.trim().toLowerCase()) {
        'prod' || 'production' => AppEnvironment.prod,
        'preview' || 'staging' => AppEnvironment.preview,
        _ => AppEnvironment.dev,
      };
}

extension AppEnvironmentLabel on AppEnvironment {
  String get appTitle => switch (this) {
    AppEnvironment.prod => 'Listix',
    AppEnvironment.dev => 'Listix (dev)',
    AppEnvironment.preview => 'Listix (preview)',
  };

  String? get badgeLabel => switch (this) {
    AppEnvironment.prod => null,
    AppEnvironment.dev => 'DEV',
    AppEnvironment.preview => 'PREVIEW',
  };
}
