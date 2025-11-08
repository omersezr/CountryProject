import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'dart:io';

/// AdMob Integration Service
/// Manages banner, interstitial, and rewarded ads
/// Free users see ads; Premium users are ad-free
class AdService {
  static final AdService _instance = AdService._internal();
  factory AdService() => _instance;
  AdService._internal();

  // Ad Unit IDs (TODO: Replace with your actual AdMob IDs)
  static const String _androidBannerId = 'ca-app-pub-3940256099942544/6300978111'; // Test ID
  static const String _iosBannerId = 'ca-app-pub-3940256099942544/2934735716'; // Test ID
  
  static const String _androidInterstitialId = 'ca-app-pub-3940256099942544/1033173712'; // Test ID
  static const String _iosInterstitialId = 'ca-app-pub-3940256099942544/4411468910'; // Test ID
  
  static const String _androidRewardedId = 'ca-app-pub-3940256099942544/5224354917'; // Test ID
  static const String _iosRewardedId = 'ca-app-pub-3940256099942544/1712485313'; // Test ID

  BannerAd? _bannerAd;
  InterstitialAd? _interstitialAd;
  RewardedAd? _rewardedAd;

  bool _isInitialized = false;
  DateTime? _lastInterstitialShow;
  int _interstitialCount = 0;

  // Metrics for admin
  int bannerImpressions = 0;
  int interstitialImpressions = 0;
  int rewardedImpressions = 0;
  int bannerClicks = 0;

  /// Initialize Mobile Ads SDK
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      await MobileAds.instance.initialize();
      _isInitialized = true;
      print('✅ AdMob initialized successfully');
    } catch (e) {
      print('❌ AdMob initialization failed: $e');
    }
  }

  /// Load banner ad
  Future<BannerAd?> loadBannerAd() async {
    if (!_isInitialized) await initialize();

    final adUnitId = Platform.isAndroid ? _androidBannerId : _iosBannerId;

    _bannerAd = BannerAd(
      adUnitId: adUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          print('✅ Banner ad loaded');
          bannerImpressions++;
        },
        onAdFailedToLoad: (ad, error) {
          print('❌ Banner ad failed to load: $error');
          ad.dispose();
          _bannerAd = null;
        },
        onAdOpened: (ad) {
          bannerClicks++;
        },
      ),
    );

    await _bannerAd!.load();
    return _bannerAd;
  }

  /// Load and show interstitial ad
  Future<void> showInterstitialAd({
    VoidCallback? onAdDismissed,
    VoidCallback? onAdFailedToShow,
  }) async {
    if (!_isInitialized) await initialize();

    // Frequency cap: Max 1 per 5 minutes
    if (_lastInterstitialShow != null) {
      final timeSince = DateTime.now().difference(_lastInterstitialShow!);
      if (timeSince.inMinutes < 5) {
        print('⏰ Interstitial ad frequency cap hit (5 min)');
        onAdDismissed?.call();
        return;
      }
    }

    // Daily cap: Max 10 per day
    if (_interstitialCount >= 10) {
      print('⏰ Interstitial ad daily cap reached (10/day)');
      onAdDismissed?.call();
      return;
    }

    final adUnitId = Platform.isAndroid ? _androidInterstitialId : _iosInterstitialId;

    await InterstitialAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
            onAdShowedFullScreenContent: (ad) {
              print('✅ Interstitial ad showed');
              interstitialImpressions++;
              _interstitialCount++;
              _lastInterstitialShow = DateTime.now();
            },
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _interstitialAd = null;
              onAdDismissed?.call();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              print('❌ Interstitial ad failed to show: $error');
              ad.dispose();
              _interstitialAd = null;
              onAdFailedToShow?.call();
            },
          );

          _interstitialAd!.show();
        },
        onAdFailedToLoad: (error) {
          print('❌ Interstitial ad failed to load: $error');
          _interstitialAd = null;
          onAdFailedToShow?.call();
        },
      ),
    );
  }

  /// Load and show rewarded ad
  Future<void> showRewardedAd({
    required Function(int amount) onUserEarnedReward,
    VoidCallback? onAdDismissed,
    VoidCallback? onAdFailedToShow,
  }) async {
    if (!_isInitialized) await initialize();

    final adUnitId = Platform.isAndroid ? _androidRewardedId : _iosRewardedId;

    await RewardedAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
            onAdShowedFullScreenContent: (ad) {
              print('✅ Rewarded ad showed');
              rewardedImpressions++;
            },
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _rewardedAd = null;
              onAdDismissed?.call();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              print('❌ Rewarded ad failed to show: $error');
              ad.dispose();
              _rewardedAd = null;
              onAdFailedToShow?.call();
            },
          );

          _rewardedAd!.show(
            onUserEarnedReward: (ad, reward) {
              print('🎁 User earned reward: ${reward.amount} ${reward.type}');
              onUserEarnedReward(reward.amount.toInt());
            },
          );
        },
        onAdFailedToLoad: (error) {
          print('❌ Rewarded ad failed to load: $error');
          _rewardedAd = null;
          onAdFailedToShow?.call();
        },
      ),
    );
  }

  /// Dispose banner ad
  void disposeBanner() {
    _bannerAd?.dispose();
    _bannerAd = null;
  }

  /// Dispose all ads
  void dispose() {
    _bannerAd?.dispose();
    _interstitialAd?.dispose();
    _rewardedAd?.dispose();
  }

  /// Reset daily counter (call at midnight)
  void resetDailyCounter() {
    _interstitialCount = 0;
  }

  /// Get ad metrics for admin dashboard
  Map<String, dynamic> getMetrics() {
    return {
      'bannerImpressions': bannerImpressions,
      'interstitialImpressions': interstitialImpressions,
      'rewardedImpressions': rewardedImpressions,
      'bannerClicks': bannerClicks,
      'bannerCTR': bannerImpressions > 0 ? (bannerClicks / bannerImpressions * 100) : 0,
      'estimatedRevenue': _calculateEstimatedRevenue(),
    };
  }

  double _calculateEstimatedRevenue() {
    // Rough estimates (actual will vary)
    const bannerECPM = 0.30; // $0.30 per 1000 impressions
    const interstitialECPM = 3.50; // $3.50 per 1000 impressions
    const rewardedECPM = 10.00; // $10.00 per 1000 impressions

    final bannerRev = (bannerImpressions / 1000) * bannerECPM;
    final interstitialRev = (interstitialImpressions / 1000) * interstitialECPM;
    final rewardedRev = (rewardedImpressions / 1000) * rewardedECPM;

    return bannerRev + interstitialRev + rewardedRev;
  }
}

