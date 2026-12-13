import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService {
  AdService._();

  @visibleForTesting
  AdService.forTesting() : this._();

  static final instance = AdService._();
  static const traceStartup =
      kDebugMode && bool.fromEnvironment('KV_STARTUP_TIMING');

  static bool get supportsAds =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<bool>? _initialization;

  static const testAndroidAppId = 'ca-app-pub-3940256099942544~3347511713';
  static const testAndroidBannerAdUnitId =
      'ca-app-pub-3940256099942544/9214589741';

  static const _releaseAndroidAppId = String.fromEnvironment(
    'ADMOB_ANDROID_APP_ID',
  );
  static const _releaseAndroidBannerAdUnitId = String.fromEnvironment(
    'ADMOB_ANDROID_BANNER_AD_UNIT_ID',
  );

  static String get androidAppId => kReleaseMode
      ? _requiredReleaseId(
          _releaseAndroidAppId,
          'ADMOB_ANDROID_APP_ID',
          testAndroidAppId,
        )
      : testAndroidAppId;

  static String get androidBannerAdUnitId => kReleaseMode
      ? _requiredReleaseId(
          _releaseAndroidBannerAdUnitId,
          'ADMOB_ANDROID_BANNER_AD_UNIT_ID',
          testAndroidBannerAdUnitId,
        )
      : testAndroidBannerAdUnitId;

  Future<bool> initialize() {
    if (!supportsAds) {
      return Future.value(false);
    }
    return _initialization ??= _initialize();
  }

  Future<bool> _initialize() {
    final result = Completer<bool>();
    final timing = traceStartup ? (Stopwatch()..start()) : null;

    void finish(bool ready) {
      if (result.isCompleted) {
        return;
      }
      if (timing != null) {
        debugPrint(
          'KV startup adsReady=$ready adsInitMs=${timing.elapsedMilliseconds}',
        );
      }
      result.complete(ready);
    }

    // Mobile Ads 7.0.0 also starts an unawaited platform call in its singleton
    // constructor. Keep that error inside the SDK initialization boundary.
    unawaited(
      runZonedGuarded<Future<void>>(() async {
        try {
          if (kReleaseMode) {
            androidAppId;
            androidBannerAdUnitId;
          }
          await MobileAds.instance.initialize().timeout(
            const Duration(seconds: 30),
          );
          finish(true);
        } catch (_) {
          finish(false);
        }
      }, (_, _) => finish(false)),
    );

    return result.future;
  }

  static String _requiredReleaseId(
    String value,
    String defineName,
    String testId,
  ) {
    if (value.isEmpty || value == testId) {
      throw StateError('$defineName must contain a production AdMob ID.');
    }
    return value;
  }
}
