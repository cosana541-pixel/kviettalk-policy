import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:google_mobile_ads/src/ad_instance_manager.dart'
    show instanceManager;
import 'package:korean_vietnamese_app/main.dart' as app;
import 'package:korean_vietnamese_app/services/ad_service.dart';
import 'package:korean_vietnamese_app/utils/learning_stats_keys.dart';
import 'package:korean_vietnamese_app/widgets/home_banner_ad.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NoAdAvailable extends LoadAdError {
  _NoAdAvailable() : super(2, 'test', 'No ad available', null);
}

Widget _screen(AdService service, BannerSizeResolver resolveSize) {
  return MaterialApp(
    home: Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (_) => const Scaffold(body: Text('next screen')),
            ),
          ),
          child: const Text('navigate'),
        ),
      ),
      bottomNavigationBar: HomeBannerAd(
        adService: service,
        sizeResolver: resolveSize,
      ),
    ),
  );
}

AnchoredAdaptiveBannerAdSize _size(int width) => AnchoredAdaptiveBannerAdSize(
  Orientation.portrait,
  width: width,
  height: 50,
);

void _expectNoBanner(WidgetTester tester) {
  expect(tester.getSize(find.byType(HomeBannerAd)).height, 0);
  expect(find.byType(AdWidget), findsNothing);
  expect(tester.takeException(), isNull);
}

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = binding.defaultBinaryMessenger;
  final channel = instanceManager.channel;
  const android = TargetPlatformVariant({TargetPlatform.android});

  void mockAds(FutureOr<Object?> Function(MethodCall call) respond) {
    messenger.setMockMethodCallHandler(channel, (call) async => respond(call));
  }

  Object? ready(MethodCall call) =>
      call.method == 'MobileAds#initialize' ? InitializationStatus({}) : null;

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('debug uses the official Google Android test IDs', () {
    expect(AdService.androidAppId, 'ca-app-pub-3940256099942544~3347511713');
    expect(
      AdService.androidBannerAdUnitId,
      'ca-app-pub-3940256099942544/9214589741',
    );
  });

  testWidgets(
    'the unawaited SDK bootstrap exception stays in the ad service',
    (tester) async {
      var bootstrapCalls = 0;
      final response = Completer<Object?>();
      mockAds((call) {
        if (call.method == '_init') {
          bootstrapCalls++;
          throw PlatformException(code: 'test-bootstrap-error');
        }
        return response.future;
      });

      final initialization = AdService.forTesting().initialize();
      await tester.pump();
      expect(bootstrapCalls, 1);
      expect(await initialization, isFalse);
      response.complete(InitializationStatus({}));
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
    variant: android,
  );

  testWidgets('a missing banner size leaves no empty space', (tester) async {
    mockAds(ready);
    var sizeCalls = 0;
    await tester.pumpWidget(
      _screen(AdService.forTesting(), (_) async {
        sizeCalls++;
        return null;
      }),
    );
    await tester.pump();

    expect(sizeCalls, 1);
    _expectNoBanner(tester);
  }, variant: android);

  testWidgets('a banner size failure preserves navigation', (tester) async {
    mockAds(ready);
    var sizeCalls = 0;
    await tester.pumpWidget(
      _screen(AdService.forTesting(), (_) async {
        sizeCalls++;
        throw StateError('size unavailable');
      }),
    );
    await tester.pump();
    expect(sizeCalls, 1);
    _expectNoBanner(tester);

    await tester.tap(find.text('navigate'));
    await tester.pumpAndSettle();
    expect(find.text('next screen'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: android);

  testWidgets('SDK initialization rejection leaves navigation available', (
    tester,
  ) async {
    var initCalls = 0;
    var sizeCalls = 0;
    mockAds((call) {
      if (call.method == 'MobileAds#initialize') {
        initCalls++;
        throw PlatformException(code: 'test-network-unavailable');
      }
      return null;
    });
    await tester.pumpWidget(
      _screen(AdService.forTesting(), (width) async {
        sizeCalls++;
        return _size(width);
      }),
    );
    await tester.pump();
    expect(initCalls, 1);
    expect(sizeCalls, 0);
    _expectNoBanner(tester);
    await tester.tap(find.text('navigate'));
    await tester.pumpAndSettle();
    expect(find.text('next screen'), findsOneWidget);
  }, variant: android);

  testWidgets(
    'concurrent and later callers share one bounded initialization',
    (tester) async {
      final response = Completer<Object?>();
      var calls = 0;
      mockAds((call) {
        if (call.method == 'MobileAds#initialize') {
          calls++;
          return response.future;
        }
        return null;
      });
      final service = AdService.forTesting();
      final pending = service.initialize();
      expect(service.initialize(), same(pending));
      await tester.pump(const Duration(seconds: 29));
      expect(calls, 1);
      var finished = false;
      unawaited(pending.then((_) => finished = true));
      await tester.pump();
      expect(finished, isFalse);
      await tester.pump(const Duration(seconds: 1));
      expect(await pending, isFalse);
      response.complete(InitializationStatus({}));
      await tester.pump();
      expect(await service.initialize(), isFalse);
      expect(calls, 1);
    },
    variant: android,
  );

  testWidgets('real app reaches vocabulary while ads are still unanswered', (
    tester,
  ) async {
    final response = Completer<Object?>();
    var initCalls = 0;
    var adCalls = 0;
    mockAds((call) {
      if (call.method == 'MobileAds#initialize') {
        initCalls++;
        return response.future;
      }
      if (call.method == 'loadBannerAd' ||
          call.method.contains('BannerAdSize')) {
        adCalls++;
      }
      return null;
    });
    SharedPreferences.setMockInitialValues({
      LearningStatsKeys.firstRunGuideSeen: true,
      LearningStatsKeys.favoriteWordIds: ['물|Nước'],
    });
    await tester.runAsync(() => app.main().timeout(const Duration(seconds: 5)));
    await tester.pump();
    await tester.pump();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt(LearningStatsKeys.wordIdSchemaVersion), 2);
    expect(prefs.getStringList(LearningStatsKeys.favoriteWordIds), ['물|Nước']);
    expect(prefs.getStringList(LearningStatsKeys.favoriteWordIdsV2), [
      'word.food.nuoc',
    ]);
    expect(find.text('K-Viet Talk'), findsOneWidget);
    expect(initCalls, 1);
    expect(response.isCompleted, isFalse);
    _expectNoBanner(tester);

    await tester.tap(find.text('Từ vựng').hitTestable().first);
    await tester.pumpAndSettle();
    expect(find.text('Tìm kiếm'), findsOneWidget);
    expect(adCalls, 0);
    expect(response.isCompleted, isFalse);
    response.complete(InitializationStatus({}));
    await tester.pumpAndSettle();
    expect(adCalls, 0);
    expect(tester.takeException(), isNull);
  }, variant: android);

  testWidgets('load and disposal method errors leave no empty ad space', (
    tester,
  ) async {
    final disposed = <int>[];
    int? requested;
    mockAds((call) {
      if (call.method == 'loadBannerAd') {
        requested = call.arguments['adId'] as int;
        throw PlatformException(code: 'test-load-error');
      }
      if (call.method == 'disposeAd') {
        disposed.add(call.arguments['adId'] as int);
        throw PlatformException(code: 'test-dispose-error');
      }
      return ready(call);
    });
    await tester.pumpWidget(
      _screen(AdService.forTesting(), (width) async => _size(width)),
    );
    await tester.pump();
    expect(requested, isNotNull);
    expect(disposed, [requested]);
    _expectNoBanner(tester);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(disposed, [requested]);
    expect(tester.takeException(), isNull);
  }, variant: android);

  testWidgets('a failed ad callback clears and disposes its banner once', (
    tester,
  ) async {
    final disposed = <int>[];
    int? requested;
    mockAds((call) {
      if (call.method == 'loadBannerAd') {
        requested = call.arguments['adId'] as int;
      }
      if (call.method == 'disposeAd') {
        disposed.add(call.arguments['adId'] as int);
      }
      return ready(call);
    });
    await tester.pumpWidget(
      _screen(AdService.forTesting(), (width) async => _size(width)),
    );
    await tester.pump();
    final banner = instanceManager.adFor(requested!)! as BannerAd;
    banner.listener.onAdFailedToLoad!(banner, _NoAdAvailable());
    await tester.pump();
    _expectNoBanner(tester);
    expect(disposed, [requested]);
    await tester.tap(find.text('navigate'));
    await tester.pumpAndSettle();
    expect(find.text('next screen'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(disposed, [requested]);
  }, variant: android);

  testWidgets('late ad callbacks after removal are harmless', (tester) async {
    final load = Completer<Object?>();
    final disposed = <int>[];
    int? requested;
    mockAds((call) {
      if (call.method == 'loadBannerAd') {
        requested = call.arguments['adId'] as int;
        return load.future;
      }
      if (call.method == 'disposeAd') {
        disposed.add(call.arguments['adId'] as int);
      }
      return ready(call);
    });
    await tester.pumpWidget(
      _screen(AdService.forTesting(), (width) async => _size(width)),
    );
    await tester.pump();
    final banner = instanceManager.adFor(requested!)! as BannerAd;
    await tester.pumpWidget(const SizedBox.shrink());
    banner.listener.onAdLoaded!(banner);
    banner.listener.onAdFailedToLoad!(banner, _NoAdAvailable());
    load.completeError(PlatformException(code: 'test-late-load-error'));
    await tester.pump();
    expect(disposed, [requested]);
    expect(tester.takeException(), isNull);
  }, variant: android);

  testWidgets(
    'iOS does not invoke an Android ads channel',
    (tester) async {
      var calls = 0;
      mockAds((_) => calls++);
      final service = AdService.forTesting();
      expect(await service.initialize(), isFalse);
      await tester.pumpWidget(
        _screen(service, (_) async => throw StateError('unexpected request')),
      );
      expect(calls, 0);
      _expectNoBanner(tester);
    },
    variant: const TargetPlatformVariant({TargetPlatform.iOS}),
  );
}
