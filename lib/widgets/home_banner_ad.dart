import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../services/ad_service.dart';

typedef BannerSizeResolver =
    Future<AnchoredAdaptiveBannerAdSize?> Function(int width);

class HomeBannerAd extends StatefulWidget {
  const HomeBannerAd({super.key, this.sizeResolver, this.adService});

  final BannerSizeResolver? sizeResolver;
  final AdService? adService;

  @override
  State<HomeBannerAd> createState() => _HomeBannerAdState();
}

class _HomeBannerAdState extends State<HomeBannerAd> {
  BannerAd? _bannerAd;
  AnchoredAdaptiveBannerAdSize? _adSize;
  bool _isLoaded = false;
  int? _requestedWidth;
  int _loadGeneration = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!AdService.supportsAds) {
      return;
    }

    final width = MediaQuery.sizeOf(context).width.truncate();
    if (width <= 0 || width == _requestedWidth) {
      return;
    }

    _requestedWidth = width;
    unawaited(_loadForWidth(width));
  }

  Future<void> _loadForWidth(int width) async {
    final generation = ++_loadGeneration;
    _clearBanner();

    await WidgetsBinding.instance.endOfFrame;
    if (!_isCurrent(generation)) {
      return;
    }
    final ready = await (widget.adService ?? AdService.instance).initialize();
    if (!ready || !_isCurrent(generation)) {
      return;
    }

    try {
      final size = await (widget.sizeResolver ?? _resolveBannerSize)(
        width,
      ).timeout(const Duration(seconds: 10));
      if (!_isCurrent(generation) || size == null) {
        return;
      }

      late final BannerAd bannerAd;
      bannerAd = BannerAd(
        adUnitId: AdService.androidBannerAdUnitId,
        request: const AdRequest(),
        size: size,
        listener: BannerAdListener(
          onAdLoaded: (_) {
            if (!_isCurrent(generation) || _bannerAd != bannerAd) {
              return;
            }
            setState(() => _isLoaded = true);
            if (AdService.traceStartup) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (_isCurrent(generation) && _bannerAd == bannerAd) {
                  debugPrint('KV startup bannerFrame');
                }
              });
            }
          },
          onAdFailedToLoad: (_, _) {
            if (_isCurrent(generation) && _bannerAd == bannerAd) {
              setState(_clearBanner);
            }
          },
        ),
      );

      _bannerAd = bannerAd;
      _adSize = size;
      await bannerAd.load().timeout(const Duration(seconds: 10));
    } catch (_) {
      if (_isCurrent(generation) && _bannerAd != null) {
        setState(_clearBanner);
      }
    }
  }

  bool _isCurrent(int generation) => mounted && generation == _loadGeneration;

  void _clearBanner() {
    final banner = _bannerAd;
    _bannerAd = null;
    _adSize = null;
    _isLoaded = false;
    if (banner != null) {
      unawaited(_disposeBanner(banner));
    }
  }

  static Future<void> _disposeBanner(BannerAd banner) async {
    try {
      await banner.dispose();
    } catch (_) {
      // The widget has already relinquished the ad.
    }
  }

  static Future<AnchoredAdaptiveBannerAdSize?> _resolveBannerSize(int width) =>
      AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(width);

  @override
  Widget build(BuildContext context) {
    final bannerAd = _bannerAd;
    final adSize = _adSize;
    if (!_isLoaded || bannerAd == null || adSize == null) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      width: double.infinity,
      height: adSize.height.toDouble(),
      child: Center(
        child: SizedBox(
          width: adSize.width.toDouble(),
          height: adSize.height.toDouble(),
          child: AdWidget(ad: bannerAd),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _loadGeneration++;
    _clearBanner();
    super.dispose();
  }
}
