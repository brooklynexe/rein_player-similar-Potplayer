import 'dart:async';
import 'package:get/get.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/core/video_player.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';

class PlaybackSpeedController extends GetxController {
  static PlaybackSpeedController get to => Get.find();

  final List<double> speedOptions = [
    0.25,
    0.5,
    0.75,
    1.0,
    1.25,
    1.5,
    1.75,
    2.0
  ];

  final RxInt currentSpeedIndex = 3.obs;

  final Rx<double> currentSpeed = 1.0.obs;

  final RxBool showOverlay = false.obs;

  Timer? _overlayTimer;

  void increaseSpeed() {
    if (currentSpeedIndex.value < speedOptions.length - 1) {
      currentSpeedIndex.value++;
      updateSpeed(speedOptions[currentSpeedIndex.value]);
    }
  }

  void decreaseSpeed() {
    if (currentSpeedIndex.value > 0) {
      currentSpeedIndex.value--;
      updateSpeed(speedOptions[currentSpeedIndex.value]);
    }
  }

  void updateSpeed(double speed) {
    currentSpeed.value = speed;
    if (SettingsController.to.settings.playbackBackend ==
        PlaybackBackendKind.mpv) {
      unawaited(VideoPlayer.getInstance.player.setRate(speed));
    } else {
      unawaited(NativePlaybackBackendController.to.setRate(speed));
    }

    showOverlay.value = true;

    _overlayTimer?.cancel();
    _overlayTimer = Timer(const Duration(seconds: 2), () {
      showOverlay.value = false;
    });
  }

  String get speedText => '${currentSpeed.value}x';
}
