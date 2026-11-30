import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

// Firebase 프로젝트 world-sudoku-51fc7 (2026-11-30, 콘솔 설정 파일에서 옮김).
// apiKey 는 공개값(README §Firebase). 'TODO' 이면 주간 대결·세계 도전을 숨긴다.
const firebaseConfigured = _androidApiKey != 'TODO' && _iosApiKey != 'TODO';

const _androidApiKey = 'AIzaSyCLaELu2t4afIHZ9M8U58Gb22dSFx960C4';
const _iosApiKey = 'AIzaSyB5cc53DrC8tQAKFifsfkkWJAb1bfYThu4';
const _projectId = 'world-sudoku-51fc7';
const _senderId = '805913378885';

FirebaseOptions get currentFirebaseOptions =>
    defaultTargetPlatform == TargetPlatform.iOS ? _ios : _android;

@visibleForTesting
const androidFirebaseOptions = _android;

@visibleForTesting
const iosFirebaseOptions = _ios;

const _android = FirebaseOptions(
  apiKey: _androidApiKey,
  appId: '1:805913378885:android:09ef895cf59ba35e3d232c',
  messagingSenderId: _senderId,
  projectId: _projectId,
);

const _ios = FirebaseOptions(
  apiKey: _iosApiKey,
  appId: '1:805913378885:ios:9af6a403937f7fdb3d232c',
  messagingSenderId: _senderId,
  projectId: _projectId,
  iosBundleId: 'io.minbuild.sudoku',
);
