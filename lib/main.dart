import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'src/app.dart';
import 'src/core/config/api_config.dart';
import 'src/core/network/auth_session_service.dart';
import 'src/features/ads/data/ad_config.dart';
import 'src/features/ads/presentation/controllers/banner_ad_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarContrastEnforced: false,
    ),
  );
  Future<void>? adsInitFuture;
  if (AdConfig.adsEnabled) {
    adsInitFuture = MobileAds.instance
        .initialize()
        .then<void>((_) {})
        .catchError((e) {
          debugPrint('[MobileAds] Initialization failed: $e');
        });
  }
  runApp(
    ProviderScope(
      overrides: [
        if (adsInitFuture != null)
          mobileAdsInitProvider.overrideWithValue(adsInitFuture),
      ],
      child: const ListixApp(),
    ),
  );
  if (ApiConfig.isConfigured) {
    unawaited(
      AuthSessionService.instance.initialize().catchError((e) {
        debugPrint('[AuthSessionService] Initialization failed: $e');
      }),
    );
  }
}
