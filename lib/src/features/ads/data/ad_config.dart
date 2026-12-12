import 'dart:io' show Platform;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_environment.dart';

class AdUnitIds {
  final String appId;
  final String bannerId;
  final String interstitialId;

  const AdUnitIds({
    required this.appId,
    required this.bannerId,
    required this.interstitialId,
  });

  bool get isConfigured =>
      appId.trim().isNotEmpty &&
      bannerId.trim().isNotEmpty &&
      interstitialId.trim().isNotEmpty;
}

abstract final class AdConfig {
  static const AdUnitIds testIds = AdUnitIds(
    appId: 'ca-app-pub-3940256099942544~3347511713',
    bannerId: 'ca-app-pub-3940256099942544/6300978111',
    interstitialId: 'ca-app-pub-3940256099942544/1033173712',
  );

  static const AdUnitIds productionIds = AdUnitIds(
    appId: String.fromEnvironment('ADMOB_APP_ID'),
    bannerId: String.fromEnvironment('ADMOB_BANNER_ID'),
    interstitialId: String.fromEnvironment('ADMOB_INTERSTITIAL_ID'),
  );

  static AdUnitIds forEnvironment(AppEnvironment environment) =>
      switch (environment) {
        AppEnvironment.prod => productionIds,
        AppEnvironment.dev || AppEnvironment.preview => testIds,
      };

  static AdUnitIds get current => forEnvironment(AppEnvironmentConfig.current);

  static String get bannerId => current.bannerId;

  static String get interstitialId => current.interstitialId;

  static bool get isTestRun => Platform.environment.containsKey('FLUTTER_TEST');

  static bool isEnabledFor(
    AppEnvironment environment, {
    required bool isTestRun,
  }) => !isTestRun && forEnvironment(environment).isConfigured;

  static bool get adsEnabled =>
      isEnabledFor(AppEnvironmentConfig.current, isTestRun: isTestRun);
}

final adsEnabledProvider = Provider<bool>((ref) => AdConfig.adsEnabled);
