import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:media_kit/media_kit.dart';
import 'package:path/path.dart' as path;
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/core/video_player.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/features/playback/controller/volume_controller.dart';
import 'package:rein_player/features/player_frame/controller/window_actions_controller.dart';
import 'package:rein_player/features/playlist/controller/album_content_controller.dart';
import 'package:rein_player/features/playlist/controller/album_controller.dart';
import 'package:rein_player/features/playlist/controller/playlist_controller.dart';
import 'package:rein_player/features/playlist/controller/external_playlist_parser.dart';
import 'package:rein_player/features/playlist/models/playlist_item.dart';
import 'package:rein_player/features/settings/controller/seek_settings_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/features/settings/views/open_folder_options_dialog.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/constants/rp_sizes.dart';
import 'package:rein_player/utils/constants/rp_text.dart';
import 'package:rein_player/utils/constants/rp_extensions.dart';
import 'package:rein_player/utils/helpers/media_helper.dart';
import 'package:rein_player/utils/helpers/linux_disc_image.dart';
import 'package:rein_player/utils/helpers/linux_media_input_locations.dart';
import 'package:rein_player/utils/helpers/duration_helper.dart';
import 'package:rein_player/utils/local_storage/rp_local_storage.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';
import 'package:window_manager/window_manager.dart';

import '../models/video_audio_item.dart';

class ControlsController extends GetxController {
  static ControlsController get to => Get.find();

  final storage = RpLocalStorage();
  final Player player =
      VideoAndControlController.to.videoPlayerController.player;

  Timer? _seekDebounceTimer;
  LinuxDiscImageMount? _mountedDiscImage;
  String? _mountedDiscPlaybackLocation;

  RxDouble currentVideoProgress = 0.0.obs;
  RxBool isProgressIndicatorOnDrag = false.obs;

  Rx<Duration?> videoPosition = Rx<Duration?>(null);
  Rx<Duration?> videoDuration = Rx<Duration?>(null);

  bool get _usesNativeBackend =>
      SettingsController.to.settings.playbackBackend != PlaybackBackendKind.mpv;

  @override
  void onClose() {
    _seekDebounceTimer?.cancel();
    final mount = _mountedDiscImage;
    if (mount != null) {
      unawaited(
        LinuxDiscImage.unmount(mount).catchError((Object error) {
          debugPrint(
              'Could not unmount the disc image during shutdown: $error');
        }),
      );
      _mountedDiscImage = null;
      _mountedDiscPlaybackLocation = null;
    }
    super.onClose();
  }

  Future<void> _seek(Duration position) async {
    if (_usesNativeBackend) {
      await NativePlaybackBackendController.to
          .seek(position.inMilliseconds / 1000);
    } else {
      await player.seek(position);
    }
  }

  Future<void> seekToStart() => _seek(Duration.zero);

  void play() async {
    final currentVideoUrl = VideoAndControlController.to.currentVideoUrl;
    if (currentVideoUrl.isEmpty) {
      await _pickFileAndPlay();
    } else if (_usesNativeBackend) {
      await NativePlaybackBackendController.to.play();
    } else {
      await player.play();
    }
  }

  void pause() async {
    if (_usesNativeBackend) {
      await NativePlaybackBackendController.to.pause();
    } else {
      await player.pause();
    }
  }

  Future<void> stop() async {
    if (_usesNativeBackend) {
      await NativePlaybackBackendController.to.stop();
    } else {
      await player.stop();
    }
    await _unmountDiscImage();
    resetPlayer();
  }

  void pauseOrPlay() async {
    if (_usesNativeBackend) {
      if (NativePlaybackBackendController.to.isPlaying.value) {
        await NativePlaybackBackendController.to.pause();
      } else {
        await NativePlaybackBackendController.to.play();
      }
    } else {
      await player.playOrPause();
    }
  }

  Future<void> open() async {
    await _pickFileAndPlay();
  }

  Future<void> openUrl(
    String url, {
    bool recordInHistory = true,
    String? sourceDevice,
    bool preserveMountedDiscImage = false,
  }) async {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme.isEmpty) {
      throw ArgumentError.value(url, 'url', 'Invalid URL');
    }

    final name = uri.pathSegments.isNotEmpty
        ? uri.pathSegments.last
        : uri.host.isNotEmpty
            ? uri.host
            : url;
    final item = VideoOrAudioItem(
      name,
      uri.toString(),
      sourceDevice: sourceDevice,
    );
    await _loadSourceAndAddToPlaylist(item);
    if (!preserveMountedDiscImage) await _unmountDiscImage();
    if (recordInHistory && !_hasSensitiveUrlCredential(uri)) {
      await SettingsController.to.addUrlToHistory(uri.toString());
    }
  }

  bool _hasSensitiveUrlCredential(Uri uri) {
    const sensitiveParameterNames =
        r'(?:access_?token|refresh_?token|token|api_?key|key|auth(?:orization)?|password|pass|secret|signature|sig|credential|session(?:id)?|x-amz-.*)';
    final sensitiveQueryParameter = RegExp(
      '^$sensitiveParameterNames\$',
      caseSensitive: false,
    );
    final sensitiveFragmentParameter = RegExp(
      '(?:^|[?&#])$sensitiveParameterNames=',
      caseSensitive: false,
    );
    return uri.userInfo.isNotEmpty ||
        uri.queryParameters.keys.any(sensitiveQueryParameter.hasMatch) ||
        sensitiveFragmentParameter.hasMatch(uri.fragment);
  }

  Future<void> openFolder() async {
    final directoryPath = await FilePicker.platform.getDirectoryPath();
    if (directoryPath == null || directoryPath.isEmpty) return;
    final includeSubfolders = await Get.dialog<bool>(
      const OpenFolderOptionsDialog(),
    );
    if (includeSubfolders == null) return;

    await AlbumController.to.setDefaultAlbum(
      directoryPath,
      makeDirectoryPath: false,
    );
    await AlbumContentController.to.loadDirectory(directoryPath);
    if (includeSubfolders) {
      late final List<PlaylistItem> nestedFiles;
      try {
        nestedFiles = await _listMediaFilesRecursively(directoryPath);
      } on FileSystemException catch (error) {
        RpSnackbar.error(
          message: LocaleKeys.openFolderListFailed
              .trParams({'error': error.toString()}),
        );
        return;
      }
      for (final item in nestedFiles) {
        AlbumContentController.to.addToCurrentPlaylistContent(item);
      }
    }
    final firstMedia =
        AlbumContentController.to.currentContent.firstWhereOrNull(
      (item) => !item.isDirectory && RpMediaHelper.isMediaFile(item.location),
    );
    if (firstMedia == null) return;

    AlbumController.to.updateAlbumCurrentItemToPlay(firstMedia.location);
    await AlbumController.to.dumpAllAlbumsToStorage();
    await VideoAndControlController.to.loadVideoFromUrl(
      VideoOrAudioItem(firstMedia.name, firstMedia.location),
    );
    WindowActionsController.to.maximizeWindow();
  }

  Future<List<PlaylistItem>> _listMediaFilesRecursively(
    String directoryPath,
  ) async {
    final items = <PlaylistItem>[];
    await for (final entity in Directory(directoryPath).list(
      recursive: true,
      followLinks: false,
    )) {
      if (FileSystemEntity.typeSync(entity.path, followLinks: false) !=
              FileSystemEntityType.file ||
          !RpMediaHelper.isMediaFile(entity.path)) {
        continue;
      }
      items.add(
        PlaylistItem(
          name: path.basename(entity.path),
          location: entity.path,
          isDirectory: false,
          type: RpMediaHelper.getPlaylistItemType(entity.path),
        ),
      );
    }
    items.sort((left, right) => left.location.compareTo(right.location));
    return items;
  }

  Future<void> openLinuxVideoDevice(String devicePath) async {
    if (!Platform.isLinux ||
        !RegExp(r'^/dev/video\d+$').hasMatch(devicePath) ||
        FileSystemEntity.typeSync(devicePath) ==
            FileSystemEntityType.notFound) {
      throw ArgumentError.value(
          devicePath, 'devicePath', 'Invalid V4L2 device');
    }
    final backend = SettingsController.to.settings.playbackBackend;
    await openUrl(
      LinuxMediaInputLocations.videoDevice(
        backend: backend,
        devicePath: devicePath,
      ),
      recordInHistory: false,
    );
  }

  Future<void> openDvbChannel({
    required String channel,
    required String channelsFile,
  }) async {
    if (!Platform.isLinux || channel.trim().isEmpty) {
      throw ArgumentError.value(channel, 'channel', 'Invalid DVB channel');
    }
    await NativePlaybackBackendController.to.setDvbChannelsFile(channelsFile);
    await NativePlaybackBackendController.to
        .setBackend(PlaybackBackendKind.gstreamer);
    await SettingsController.to
        .updatePlaybackBackend(PlaybackBackendKind.gstreamer);
    await openUrl(
      'dvb://${Uri.encodeComponent(channel)}',
      recordInHistory: false,
    );
  }

  Future<void> openLinuxOpticalDisc({
    required String devicePath,
    required bool bluRay,
  }) async {
    if (!Platform.isLinux ||
        !RegExp(r'^/dev/(?:sr\d+|cdrom|dvd)$').hasMatch(devicePath) ||
        FileSystemEntity.typeSync(devicePath) ==
            FileSystemEntityType.notFound) {
      throw ArgumentError.value(
          devicePath, 'devicePath', 'Invalid optical device');
    }
    final backend = SettingsController.to.settings.playbackBackend;
    final location = LinuxMediaInputLocations.opticalDisc(
      backend: backend,
      devicePath: devicePath,
      bluRay: bluRay,
    );
    if (backend == PlaybackBackendKind.mpv) {
      await VideoPlayer.getInstance.setProperty(
        bluRay ? 'bluray-device' : 'dvd-device',
        devicePath,
      );
    }
    await openUrl(
      location,
      recordInHistory: false,
      sourceDevice: devicePath,
    );
  }

  Future<void> openLinuxDiscFile({required bool bluRay}) async {
    if (!Platform.isLinux) {
      throw UnsupportedError('Disc structures are supported on Linux only.');
    }
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: [bluRay ? 'mpls' : 'ifo'],
      allowMultiple: false,
    );
    final filePath = result?.files.single.path;
    if (filePath == null) return;
    final file = File(filePath);
    if (!await file.exists()) {
      throw FileSystemException(
          'Selected disc structure was not found.', filePath);
    }
    final expectedExtension = bluRay ? '.mpls' : '.ifo';
    if (path.extension(filePath).toLowerCase() != expectedExtension) {
      throw ArgumentError.value(filePath, 'filePath', 'Invalid disc structure');
    }
    final selectedDirectory = file.parent;
    final discRoot = bluRay
        ? _findAncestorDirectory(selectedDirectory.path, 'BDMV')
        : _findAncestorDirectory(selectedDirectory.path, 'VIDEO_TS');
    if (discRoot == null) {
      throw ArgumentError.value(filePath, 'filePath', 'Invalid disc structure');
    }
    await _openLinuxDiscRoot(discRoot, bluRay: bluRay);
  }

  Future<void> openLinuxDiscImage({required bool bluRay}) async {
    if (!Platform.isLinux) {
      throw UnsupportedError('Disc images are supported on Linux only.');
    }
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['iso'],
      allowMultiple: false,
    );
    final imagePath = result?.files.single.path;
    if (imagePath == null) return;
    if (path.extension(imagePath).toLowerCase() != '.iso') {
      throw const FormatException('Select a .iso disc image.');
    }
    if (!await File(imagePath).exists()) {
      throw FileSystemException('Disc image was not found.', imagePath);
    }

    final backend = SettingsController.to.settings.playbackBackend;
    if (backend == PlaybackBackendKind.vlc) {
      final location = LinuxMediaInputLocations.opticalDisc(
        backend: backend,
        devicePath: File(imagePath).absolute.path,
        bluRay: bluRay,
      );
      await openUrl(location, recordInHistory: false);
      return;
    }

    final mount = await LinuxDiscImage.mount(imagePath);
    try {
      await LinuxDiscImage.validateDiscType(mount.mountPath, bluRay: bluRay);
      final playbackLocation = LinuxMediaInputLocations.opticalDisc(
        backend: backend,
        devicePath: mount.mountPath,
        bluRay: bluRay,
      );
      await _openLinuxDiscRoot(
        mount.mountPath,
        bluRay: bluRay,
        preserveMountedDiscImage: true,
      );
      final previousMount = _mountedDiscImage;
      _mountedDiscImage = mount;
      _mountedDiscPlaybackLocation = playbackLocation;
      if (previousMount != null) {
        await LinuxDiscImage.unmount(previousMount);
      }
    } catch (_) {
      if (!identical(_mountedDiscImage, mount)) {
        await LinuxDiscImage.unmount(mount);
      }
      rethrow;
    }
  }

  Future<void> openLinuxDiscFolder() async {
    if (!Platform.isLinux) {
      throw UnsupportedError('Disc folders are supported on Linux only.');
    }
    final folderPath = await FilePicker.platform.getDirectoryPath();
    if (folderPath == null || folderPath.isEmpty) return;
    final folder = Directory(folderPath);
    if (!await folder.exists()) {
      throw FileSystemException('Selected folder was not found.', folderPath);
    }
    final folderName = path.basename(folderPath).toUpperCase();
    if (folderName == 'VIDEO_TS' ||
        await Directory(path.join(folderPath, 'VIDEO_TS')).exists()) {
      final root = folderName == 'VIDEO_TS' ? folder.parent.path : folderPath;
      await _openLinuxDiscRoot(root, bluRay: false);
      return;
    }
    if (folderName == 'BDMV' ||
        await Directory(path.join(folderPath, 'BDMV')).exists()) {
      final root = folderName == 'BDMV' ? folder.parent.path : folderPath;
      await _openLinuxDiscRoot(root, bluRay: true);
      return;
    }
    throw ArgumentError.value(
      folderPath,
      'folderPath',
      'No VIDEO_TS or BDMV structure was found.',
    );
  }

  Future<void> _openLinuxDiscRoot(
    String discRoot, {
    required bool bluRay,
    bool preserveMountedDiscImage = false,
  }) async {
    if (!preserveMountedDiscImage) await _unmountDiscImage();
    final backend = SettingsController.to.settings.playbackBackend;
    final location = LinuxMediaInputLocations.opticalDisc(
      backend: backend,
      devicePath: discRoot,
      bluRay: bluRay,
    );
    if (backend == PlaybackBackendKind.mpv) {
      await VideoPlayer.getInstance.setProperty(
        bluRay ? 'bluray-device' : 'dvd-device',
        discRoot,
      );
    }
    await openUrl(
      location,
      recordInHistory: false,
      sourceDevice: backend == PlaybackBackendKind.gstreamer ? discRoot : null,
      preserveMountedDiscImage: preserveMountedDiscImage,
    );
  }

  Future<void> releaseDiscImageForPlayback(String location) async {
    if (_mountedDiscImage != null && location != _mountedDiscPlaybackLocation) {
      await _unmountDiscImage();
    }
  }

  Future<void> _unmountDiscImage() async {
    final mount = _mountedDiscImage;
    if (mount == null) return;
    await LinuxDiscImage.unmount(mount);
    _mountedDiscImage = null;
    _mountedDiscPlaybackLocation = null;
  }

  String? _findAncestorDirectory(String directoryPath, String name) {
    var directory = Directory(directoryPath);
    while (true) {
      if (path.basename(directory.path).toUpperCase() == name) {
        return directory.parent.path;
      }
      final parent = directory.parent;
      if (parent.path == directory.path) return null;
      directory = parent;
    }
  }

  Future<void> openFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim();
    if (text == null || text.isEmpty) return;

    final sources = text
        .split(RegExp(r'[\r\n]+'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    final validSources = sources.where((source) {
      final uri = Uri.tryParse(source);
      return uri?.scheme.isNotEmpty == true ||
          FileSystemEntity.isFileSync(source);
    }).toList();
    if (validSources.isEmpty) return;

    final firstSource = validSources.first;
    final uri = Uri.tryParse(firstSource);
    if (uri?.scheme.isNotEmpty == true) {
      await openUrl(firstSource, recordInHistory: false);
    } else {
      await _openLocalFile(firstSource);
    }

    for (final source in validSources.skip(1)) {
      final sourceUri = Uri.tryParse(source);
      final isUrl = sourceUri?.scheme.isNotEmpty == true;
      final itemName = isUrl
          ? (sourceUri!.pathSegments.isNotEmpty
              ? sourceUri.pathSegments.last
              : sourceUri.host)
          : path.basename(source);
      AlbumContentController.to.addToCurrentPlaylistContent(
        PlaylistItem(
          name: itemName,
          location: source,
          isDirectory: false,
        ),
      );
    }
  }

  Future<void> reopenCurrentItem() async {
    final media = VideoAndControlController.to.currentVideo.value;
    if (media == null) return;
    await VideoAndControlController.to.loadVideoFromUrl(media);
  }

  void goNextItemInPlaylist() {
    AlbumContentController.to.goNextItemInPlaylist();
  }

  void goPreviousItemInPlaylist() {
    AlbumContentController.to.goPreviousItemInPlaylist();
  }

  String getFormattedTimeWatched() {
    if (videoPosition.value == null) return RpText.defaultVideoTimeWatched;
    return RpDurationHelper.formatDuration(videoPosition.value!);
  }

  Duration _calculateSeekTime({required bool isBigSeek}) {
    final seekSettings = SeekSettingsController.to.settings.value;

    if (seekSettings.mode == SeekMode.adaptive) {
      // Percentage-based (adaptive)
      final duration = videoDuration.value;
      if (duration == null) {
        return const Duration(seconds: 10);
      }
      final percentage = isBigSeek
          ? seekSettings.bigSeekPercentage
          : seekSettings.regularSeekPercentage;
      return Duration(seconds: (duration.inSeconds * percentage).round());
    } else {
      // Fixed seconds
      final seconds = isBigSeek
          ? seekSettings.bigSeekSeconds
          : seekSettings.regularSeekSeconds;
      return Duration(seconds: seconds);
    }
  }

  Future<void> seekBackward() async {
    final seekTime = _calculateSeekTime(isBigSeek: false);
    final position = videoPosition.value?.inSeconds ?? 0;
    final seekTo = position - seekTime.inSeconds;
    if (seekTo < 0) return;
    await _seek(Duration(seconds: seekTo));
  }

  Future<void> seekForward() async {
    final seekTime = _calculateSeekTime(isBigSeek: false);
    final position = videoPosition.value?.inSeconds ?? 0;
    final seekTo = position + seekTime.inSeconds;
    await _seek(Duration(seconds: seekTo));
  }

  Future<void> bigSeekBackward() async {
    final seekTime = _calculateSeekTime(isBigSeek: true);
    final position = videoPosition.value?.inSeconds ?? 0;
    final seekTo = position - seekTime.inSeconds;
    if (seekTo < 0) return;
    await _seek(Duration(seconds: seekTo));
  }

  Future<void> bigSeekForward() async {
    final seekTime = _calculateSeekTime(isBigSeek: true);
    final position = videoPosition.value?.inSeconds ?? 0;
    final seekTo = position + seekTime.inSeconds;
    await _seek(Duration(seconds: seekTo));
  }

  String getFormattedTotalDuration() {
    if (videoDuration.value == null) return RpText.defaultVideoDuration;
    return RpDurationHelper.formatDuration(videoDuration.value!);
  }

  void videoOnPanUpdate(RenderBox box, DragUpdateDetails details) {
    if (VideoAndControlController.to.currentVideo.value == null) return;
    double localDx = details.localPosition.dx;
    double totalWidth = box.size.width;
    double newProgress = (localDx / totalWidth).clamp(0.0, 1.0);

    currentVideoProgress.value = newProgress;
    isProgressIndicatorOnDrag.value = true;
  }

  Future<void> videoOnPanEnd() async {
    if (VideoAndControlController.to.currentVideo.value == null) return;
    final progress = currentVideoProgress.value;
    if (videoDuration.value == null) return;
    final duration = videoDuration.value!;
    final seekPosition =
        Duration(seconds: (progress * duration.inSeconds).toInt());

    await _seek(seekPosition);
    isProgressIndicatorOnDrag.value = false;
  }

  Future<void> videoOnTapDown(RenderBox box, TapDownDetails details) async {
    if (VideoAndControlController.to.currentVideo.value == null) return;
    double localDx = details.localPosition.dx;
    double totalWidth = box.size.width;
    double newProgress = (localDx / totalWidth).clamp(0.0, 1.0);

    ControlsController.to.currentVideoProgress.value = newProgress;
    if (ControlsController.to.videoDuration.value != null) {
      final duration = ControlsController.to.videoDuration.value!;
      final seekPosition =
          Duration(seconds: (newProgress * duration.inSeconds).toInt());
      await _seek(seekPosition);
    }
  }

  void updateProgressFromPosition() {
    if (videoPosition.value == null ||
        videoDuration.value == null ||
        videoDuration.value!.inMilliseconds == 0 ||
        isProgressIndicatorOnDrag.value) {
      return;
    }
    double progress = videoPosition.value!.inMilliseconds /
        videoDuration.value!.inMilliseconds;
    progress = progress.clamp(0.0, 1.0);
    currentVideoProgress.value = progress;
  }

  Future<void> updateVideoProgress(double progress,
      {bool delayUiUpdate = false}) async {
    if (videoDuration.value == null) return;

    currentVideoProgress.value = progress;
    final duration = videoDuration.value!;
    final seekPosition =
        Duration(seconds: (progress * duration.inSeconds).toInt());

    if (delayUiUpdate) {
      _seekDebounceTimer?.cancel();
      _seekDebounceTimer = Timer(const Duration(milliseconds: 300), () async {
        await _seek(seekPosition);
      });
    } else {
      _seekDebounceTimer?.cancel();
      await _seek(seekPosition);
    }
  }

  void resetPlayer() {
    if (_usesNativeBackend) {
      unawaited(NativePlaybackBackendController.to.stop());
    }
    videoDuration.value = null;
    videoPosition.value = null;
    currentVideoProgress.value = 0;
    VideoAndControlController.to.currentVideoUrl.value = "";
    VideoAndControlController.to.currentVideo.value = null;
    VolumeController.to.currentVolume.value = 0;
    PlaylistController.to.isPlaylistWindowOpened.value = false;
    windowManager.setSize(RpSizes.initialAppWindowSize);
    _resetDefaultAlbum();
  }

  void resetVideoProgress() {
    currentVideoProgress.value = 0;
    videoPosition.value = null;
    videoDuration.value = null;
  }

  void _resetDefaultAlbum() {
    AlbumController.to.updateSelectedAlbumIndex(0);
    AlbumController.to.updateAlbumCurrentItemToPlay("");
    AlbumController.to.setDefaultAlbum("");
    AlbumContentController.to.currentContent.clear();
  }

  Future<void> _pickFileAndPlay() async {
    final selectedFilter = SettingsController.to.settings.openFileFilter;
    final allowedExtensions = switch (selectedFilter) {
      OpenFileFilter.supported => [
          ...RpFileExtensions.mediaFileExtensions
              .map((ext) => ext.substring(1)),
          'm3u',
          'm3u8',
          'pls',
        ],
      OpenFileFilter.video => RpFileExtensions.videoExtensions
          .map((ext) => ext.substring(1))
          .toList(),
      OpenFileFilter.audio => RpFileExtensions.audioExtensions
          .map((ext) => ext.substring(1))
          .toList(),
      OpenFileFilter.playlists => ['m3u', 'm3u8', 'pls'],
      OpenFileFilter.all => null,
    };
    final fileType = switch (selectedFilter) {
      OpenFileFilter.all => FileType.any,
      _ => FileType.custom,
    };
    final result = await FilePicker.platform.pickFiles(
      type: fileType,
      allowedExtensions: allowedExtensions,
      allowMultiple: true,
    );
    if (result == null) return;

    final selectedItems = <PlaylistItem>[];
    for (final selectedFile in result.files) {
      final filePath = selectedFile.path;
      if (filePath == null) continue;

      final extension = path.extension(filePath).toLowerCase();
      if (const {'.m3u', '.m3u8', '.pls'}.contains(extension)) {
        try {
          final bytes = await File(filePath).readAsBytes();
          if (bytes.length > 8 * 1024 * 1024) {
            RpSnackbar.error(message: LocaleKeys.openPlaylistTooLarge.tr);
            continue;
          }
          selectedItems.addAll(
            ExternalPlaylistParser.parse(
              utf8.decode(bytes, allowMalformed: true),
              File(filePath).absolute.uri,
            ),
          );
        } on FileSystemException catch (error) {
          RpSnackbar.error(
            message: LocaleKeys.openPlaylistReadFailed.trParams({
              'file': selectedFile.name,
              'error': error.toString(),
            }),
          );
          continue;
        }
        continue;
      }

      selectedItems.add(
        PlaylistItem(
          name: selectedFile.name,
          location: filePath,
          isDirectory: false,
          type: RpMediaHelper.getPlaylistItemType(filePath),
        ),
      );
    }

    if (selectedItems.isEmpty) {
      RpSnackbar.info(message: LocaleKeys.snackNoSupportedFilesToOpen.tr);
      return;
    }

    final firstItem = selectedItems.removeAt(0);
    await _loadSourceAndAddToPlaylist(
      VideoOrAudioItem(firstItem.name, firstItem.location),
    );
    for (final item in selectedItems) {
      AlbumContentController.to.addToCurrentPlaylistContent(item);
    }
  }

  Future<void> _openLocalFile(
    String filePath, {
    String? name,
    int? size,
  }) async {
    final item = VideoOrAudioItem(
      name ?? path.basename(filePath),
      filePath,
      size: size ?? 0,
    );
    await _loadSourceAndAddToPlaylist(item);
  }

  Future<void> openFilePath(String filePath) => _openLocalFile(filePath);

  Future<void> _loadSourceAndAddToPlaylist(VideoOrAudioItem item) async {
    await VideoAndControlController.to.loadVideoFromUrl(item);
    final shouldClear = SettingsController.to.settings.playlistLoadBehavior ==
        PlaylistLoadBehavior.clearAndReplace;
    if (shouldClear) {
      AlbumContentController.to.currentContent.clear();
    }
    AlbumContentController.to.addToCurrentPlaylistContent(
      PlaylistItem(
        name: item.name,
        location: item.location,
        isDirectory: false,
      ),
    );
    AlbumController.to.updateSelectedAlbumIndex(0);
    AlbumController.to.updateAlbumCurrentItemToPlay(item.location);
    await AlbumController.to.dumpAllAlbumsToStorage();

    if (!Uri.parse(item.location).hasScheme) {
      await AlbumController.to.setDefaultAlbum(
        item.location,
        currentItemToPlay: item.location,
      );
      await AlbumContentController.to.loadSimilarContentInDefaultAlbum(
        path.basename(item.location),
        path.dirname(item.location),
      );
      AlbumContentController.to.updatePlaylistItemDuration(item.location);
    }

    WindowActionsController.to.maximizeWindow();
    if (_usesNativeBackend) {
      await NativePlaybackBackendController.to.play();
    } else {
      await player.play();
    }
  }
}
