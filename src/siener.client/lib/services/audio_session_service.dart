import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

Future<void> configureMediaAudioSession() async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;

  await WebRTC.initialize(
    options: {
      'androidAudioConfiguration': AndroidAudioConfiguration.media.toMap(),
      'bypassVoiceProcessing': true,
      'audioOutputSampleRate': 48000
    }
  );

  await Helper.setAndroidAudioConfiguration(AndroidAudioConfiguration.media);
}