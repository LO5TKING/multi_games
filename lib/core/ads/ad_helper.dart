import 'dart:io';

import 'package:flutter/foundation.dart';

/// Platform-specific AdMob App IDs and Ad Unit IDs shared across all games.
class AdHelper {
  const AdHelper._();

  /// Production Android AdMob App ID (also set in AndroidManifest.xml).
  static const String androidAppId = 'ca-app-pub-5325526810455053~9915622579';

  /// Production Android Rewarded Ad Unit ID.
  static const String androidRewardedAdUnitId =
      'ca-app-pub-5325526810455053/7696653340';

  /// Official Google test rewarded ad unit IDs used in debug builds so
  /// development testing does not trigger live AdMob policy issues.
  static const String _androidTestRewardedAdUnitId =
      'ca-app-pub-3940256099942544/5224354917';
  static const String _iosTestRewardedAdUnitId =
      'ca-app-pub-3940256099942544/1712485313';

  /// Replace with your production iOS Rewarded Ad Unit ID once created.
  static const String iosRewardedAdUnitId = _iosTestRewardedAdUnitId;

  /// Whether Google Mobile Ads is supported on the current runtime platform.
  static bool get isMobileAdsSupported =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  /// Returns the platform-specific Rewarded Ad Unit ID for all games.
  ///
  /// Uses Google's test ID in debug mode and your live ID in release builds.
  static String get rewardedAdUnitId {
    if (kIsWeb) {
      return '';
    }
    if (Platform.isAndroid) {
      return kDebugMode
          ? _androidTestRewardedAdUnitId
          : androidRewardedAdUnitId;
    }
    if (Platform.isIOS) {
      return kDebugMode ? _iosTestRewardedAdUnitId : iosRewardedAdUnitId;
    }
    return '';
  }
}
