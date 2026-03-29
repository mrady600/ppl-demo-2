import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return const FirebaseOptions(
        apiKey: "AIzaSyBXTx8_1snbh1W5bMDYVnj-CcgeZmPUQdE",
        appId: "1:59889059544:android:e3b5c92b2a94ccb6b679ad",
        messagingSenderId: "59889059544",
        projectId: "my-ppl-gym",
        authDomain: "my-ppl-gym.firebaseapp.com",
        storageBucket: "my-ppl-gym.firebasestorage.app",
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return const FirebaseOptions(
          apiKey: "AIzaSyBXTx8_1snbh1W5bMDYVnj-CcgeZmPUQdE",
          appId: "1:59889059544:android:e3b5c92b2a94ccb6b679ad",
          messagingSenderId: "59889059544",
          projectId: "my-ppl-gym",
          storageBucket: "my-ppl-gym.firebasestorage.app",
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }
}