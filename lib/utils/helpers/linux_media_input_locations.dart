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
      PlaybackBackendKind.gstreamer => throw UnsupportedError(
          'V4L2 device URI playback is not available in the GStreamer backend.',
        ),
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
      PlaybackBackendKind.gstreamer => throw UnsupportedError(
          'Direct optical-disc playback is not available in the GStreamer backend.',
        ),
    };
  }
}
