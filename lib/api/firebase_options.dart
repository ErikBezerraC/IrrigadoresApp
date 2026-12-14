
import 'package:firebase_core/firebase_core.dart'
    show FirebaseOptions;

import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'Plataforma não configurada para Firebase.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCKM4cHpI3zwfidV5WpgpAvEjxFdEjaTPc',
    appId: '1:73467841764:web:e68f78f1ecbd186c6630f1',
    messagingSenderId: '73467841764',
    projectId: 'monitor-umidade-solo',
    authDomain: 'monitor-umidade-solo.firebaseapp.com',
    databaseURL: 'https://monitor-umidade-solo-default-rtdb.firebaseio.com',
    storageBucket: 'monitor-umidade-solo.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCKM4cHpI3zwfidV5WpgpAvEjxFdEjaTPc',
    appId: '1:73467841764:web:e68f78f1ecbd186c6630f1',
    messagingSenderId: '73467841764',
    projectId: 'monitor-umidade-solo',
    databaseURL: 'https://monitor-umidade-solo-default-rtdb.firebaseio.com',
    storageBucket: 'monitor-umidade-solo.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCKM4cHpI3zwfidV5WpgpAvEjxFdEjaTPc',
    appId: '1:73467841764:web:e68f78f1ecbd186c6630f1',
    messagingSenderId: '73467841764',
    projectId: 'monitor-umidade-solo',
    storageBucket: 'monitor-umidade-solo.firebasestorage.app',
    iosBundleId: 'monitor-umidade-solo.firebasestorage.app',
  );
}