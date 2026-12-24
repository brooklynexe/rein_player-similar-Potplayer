import 'package:rein_player/core/playback_backend.dart';

class LinuxMediaInputLocations {
  LinuxMediaInputLocations._();

  static String videoDevice({
    required PlaybackBackendKind backend,
    required String devicePath,
  }) {
    return switch (backend) {
      PlaybackBackendKind.mpv => 'av://v4l2:$devicePath',
      PlaybackBackendKind.vlc => 'v4l2://$devicePath',
      PlaybackBackendKind.gstreamer => 'v4l2://$devicePath',
    };
  }

  static String opticalDisc({
    required PlaybackBackendKind backend,
    required String devicePath,
    required bool bluRay,
  }) {
    return switch (backend) {
      PlaybackBackendKind.mpv => bluRay ? 'bd://' : 'dvd://',
      PlaybackBackendKind.vlc => '${bluRay ? 'bluray' : 'dvd'}://$devicePath',
      PlaybackBackendKind.gstreamer => bluRay
          ? throw UnsupportedError(
              'GStreamer does not provide a Blu-ray source in this app.',
            )
          : 'dvd://',
    };
  }
}
