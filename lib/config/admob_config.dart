import 'package:flutter/foundation.dart';

class AdMobConfig {
  const AdMobConfig._();

  static const bool _enabled = true;
  static const bool _showAdsInDebug = false;

  static const String androidAppId = 'ca-app-pub-7230130719049537~3632103376';
  static const String androidBannerAdUnitId =
      'ca-app-pub-7230130719049537/8501286676';

  static const String debugBannerAdUnitId =
      'ca-app-pub-3940256099942544/6300978111';

  static bool get shouldLoadAdsOnAndroid {
    if (!_enabled ||
        kIsWeb ||
        defaultTargetPlatform != TargetPlatform.android) {
      return false;
    }
    return kReleaseMode || _showAdsInDebug;
  }
}
