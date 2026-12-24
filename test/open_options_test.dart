import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/features/settings/models/settings.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/helpers/linux_media_input_locations.dart';
import 'package:rein_player/utils/helpers/subtitle_combiner.dart';

void main() {
  test('Open options survive settings serialization', () {
    final settings = Settings(
      openFileFilter: OpenFileFilter.playlists,
      defaultOpenAction: DefaultOpenAction.navigator,
      urlHistory: ['https://example.test/video.m3u8'],
      rememberUrlHistory: false,
      autoPasteUrlFromClipboard: true,
    );

    final restored = Settings.fromJson(settings.toJson());

    expect(restored.openFileFilter, OpenFileFilter.playlists);
    expect(restored.defaultOpenAction, DefaultOpenAction.navigator);
    expect(restored.urlHistory, settings.urlHistory);
    expect(restored.rememberUrlHistory, isFalse);
    expect(restored.autoPasteUrlFromClipboard, isTrue);
  });

  test('combined subtitle cues are sorted and emitted as SRT', () {
    final combined = RpSubtitleCombiner.combine([
      'WEBVTT\n\n00:00:02.500 --> 00:00:04.000\nSecond',
      '1\n00:00:01,000 --> 00:00:02,000\nFirst',
    ]);

    expect(
      combined,
      '1\n00:00:01,000 --> 00:00:02,000\nFirst\n\n'
      '2\n00:00:02,500 --> 00:00:04,000\nSecond',
    );
  });

  test('subtitle combining rejects files without valid cues', () {
    expect(
      () => RpSubtitleCombiner.combine(['not a subtitle']),
      throwsFormatException,
    );
  });

  test('Linux media source URIs use backend-specific schemes', () {
    expect(
      LinuxMediaInputLocations.videoDevice(
        backend: PlaybackBackendKind.mpv,
        devicePath: '/dev/video0',
      ),
      'av://v4l2:/dev/video0',
    );
    expect(
      LinuxMediaInputLocations.videoDevice(
        backend: PlaybackBackendKind.vlc,
        devicePath: '/dev/video0',
      ),
      'v4l2:///dev/video0',
    );
    expect(
      LinuxMediaInputLocations.videoDevice(
        backend: PlaybackBackendKind.gstreamer,
        devicePath: '/dev/video0',
      ),
      'v4l2:///dev/video0',
    );
    expect(
      LinuxMediaInputLocations.opticalDisc(
        backend: PlaybackBackendKind.mpv,
        devicePath: '/dev/sr0',
        bluRay: true,
      ),
      'bd://',
    );
    expect(
      LinuxMediaInputLocations.opticalDisc(
        backend: PlaybackBackendKind.vlc,
        devicePath: '/dev/sr0',
        bluRay: false,
      ),
      'dvd:///dev/sr0',
    );
    expect(
      LinuxMediaInputLocations.opticalDisc(
        backend: PlaybackBackendKind.gstreamer,
        devicePath: '/dev/sr0',
        bluRay: false,
      ),
      'dvd://',
    );
    expect(
      LinuxMediaInputLocations.opticalDisc(
        backend: PlaybackBackendKind.vlc,
        devicePath: '/media/disc images/movie #1.iso',
        bluRay: false,
      ),
      'dvd:///media/disc%20images/movie%20%231.iso',
    );
    expect(
      LinuxMediaInputLocations.opticalDisc(
        backend: PlaybackBackendKind.vlc,
        devicePath: '/media/discs/movie.iso',
        bluRay: true,
      ),
      'bluray:///media/discs/movie.iso',
    );
    expect(
      () => LinuxMediaInputLocations.opticalDisc(
        backend: PlaybackBackendKind.gstreamer,
        devicePath: '/dev/sr0',
        bluRay: true,
      ),
      throwsUnsupportedError,
    );
  });
}
