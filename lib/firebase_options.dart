import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

class DefaultFirebaseOptions {
  const DefaultFirebaseOptions._();

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        return ios;
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDUtbKwhqBnU_SCcVwDLVSj3ZH5dzocpFk',
    appId: '1:976243748306:android:5df5e41a11d1825d1dec0b',
    messagingSenderId: '976243748306',
    projectId: 'safaksayar-cf3d0',
    storageBucket: 'safaksayar-cf3d0.firebasestorage.app',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyB3U4hFv54Wa2sEwmZ45GSL_7N87gzAIw0',
    appId: '1:976243748306:web:09fba72f9d52afdc1dec0b',
    messagingSenderId: '976243748306',
    projectId: 'safaksayar-cf3d0',
    authDomain: 'safaksayar-cf3d0.firebaseapp.com',
    storageBucket: 'safaksayar-cf3d0.firebasestorage.app',
    measurementId: 'G-MP8H22LW4W',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAtKetCj_dLdMeJlEBS_fJXc-R5KHG0q8o',
    appId: '1:976243748306:ios:dcdb48c692d140c01dec0b',
    messagingSenderId: '976243748306',
    projectId: 'safaksayar-cf3d0',
    storageBucket: 'safaksayar-cf3d0.firebasestorage.app',
    iosBundleId: 'com.safaksayar.app',
  );

}
