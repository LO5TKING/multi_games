import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:multi_game/core/ads/ad_helper.dart';

/// Shared rewarded-ad loader & presenter powered by `google_mobile_ads`.
///
/// Preloads a rewarded ad using [AdHelper.rewardedAdUnitId] and automatically
/// reloads after each ad is dismissed so it is ready across all games
/// (Sudoku hints, Sudoku game over, 2048 game over, and future games).
class RewardedAdService {
  const RewardedAdService._();

  static bool _isInitialized = false;
  static bool _isLoading = false;
  static RewardedAd? _rewardedAd;

  /// Initializes the Mobile Ads SDK and preloads the first rewarded ad.
  static Future<void> initialize() async {
    if (_isInitialized || !AdHelper.isMobileAdsSupported) {
      return;
    }
    _isInitialized = true;
    await MobileAds.instance.initialize();
    preloadAd();
  }

  /// Preloads a rewarded ad in the background if one is not already loaded.
  static void preloadAd() {
    if (!AdHelper.isMobileAdsSupported || _isLoading || _rewardedAd != null) {
      return;
    }
    final adUnitId = AdHelper.rewardedAdUnitId;
    if (adUnitId.isEmpty) {
      return;
    }
    _isLoading = true;
    RewardedAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _isLoading = false;
          _rewardedAd = ad;
        },
        onAdFailedToLoad: (error) {
          _isLoading = false;
          _rewardedAd = null;
          debugPrint('RewardedAd failed to load: $error');
        },
      ),
    );
  }

  /// Shows a rewarded ad and returns `true` only if the user earned the reward.
  ///
  /// If an ad is not preloaded yet, attempts to load one on demand while
  /// displaying a brief loading indicator.
  static Future<bool> showRewardedAd(
    BuildContext context, {
    required String rewardLabel,
  }) async {
    if (!AdHelper.isMobileAdsSupported) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Rewarded ads are only available on Android/iOS.'),
          ),
        );
      }
      return false;
    }

    if (!_isInitialized) {
      await initialize();
      if (!context.mounted) {
        return false;
      }
    }

    var ad = _rewardedAd;
    if (ad == null) {
      ad = await _loadAdWithDialog(context, rewardLabel);
      if (ad == null) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Ad is not available right now. Please check your connection and try again.',
              ),
            ),
          );
        }
        preloadAd();
        return false;
      }
    }

    _rewardedAd = null;
    final completer = Completer<bool>();
    var earnedReward = false;

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (dismissedAd) {
        dismissedAd.dispose();
        preloadAd();
        if (!completer.isCompleted) {
          completer.complete(earnedReward);
        }
      },
      onAdFailedToShowFullScreenContent: (failedAd, error) {
        debugPrint('RewardedAd failed to show: $error');
        failedAd.dispose();
        preloadAd();
        if (!completer.isCompleted) {
          completer.complete(false);
        }
      },
    );

    await ad.show(
      onUserEarnedReward: (_, _) {
        earnedReward = true;
      },
    );

    return completer.future;
  }

  static Future<RewardedAd?> _loadAdWithDialog(
    BuildContext context,
    String rewardLabel,
  ) async {
    final adUnitId = AdHelper.rewardedAdUnitId;
    if (adUnitId.isEmpty || !context.mounted) {
      return null;
    }

    final completer = Completer<RewardedAd?>();
    var dialogOpen = true;

    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          backgroundColor: const Color(0xFF151336),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFF00D2FF), width: 1.2),
          ),
          content: Row(
            children: [
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Color(0xFF00D2FF),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  'Loading ad for $rewardLabel…',
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
              ),
            ],
          ),
        ),
      ).whenComplete(() => dialogOpen = false),
    );

    void finish(RewardedAd? loadedAd) {
      if (dialogOpen && context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
      if (!completer.isCompleted) {
        completer.complete(loadedAd);
      }
    }

    RewardedAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (loadedAd) => finish(loadedAd),
        onAdFailedToLoad: (error) {
          debugPrint('RewardedAd on-demand load failed: $error');
          finish(null);
        },
      ),
    );

    return completer.future;
  }
}
