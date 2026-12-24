import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/core/remote_backend.dart';
import 'package:rein_player/features/playlist/controller/album_controller.dart';
import 'package:rein_player/features/playlist/models/album.dart';
import 'package:rein_player/utils/constants/rp_sizes.dart';
import 'package:rein_player/utils/local_storage/rp_local_storage.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';
import 'package:window_manager/window_manager.dart';

import '../views/add_playlist_modal.dart';

class PlaylistController extends GetxController {
  static PlaylistController get to => Get.find();

  final storage = RpLocalStorage();

  final isPlaylistWindowOpened = false.obs;
  Rx<double> playlistWindowWidth = RpSizes.minPlaylistWindowSize.obs;

  /// add playlist
  final playlistNameController = TextEditingController();
  final RxString selectedFolderPath = "".obs;
  final RxString selectedAlbumName = "".obs;
  final Rx<AlbumType> selectedAlbumType = AlbumType.internalPlaylist.obs;
  final RxString remoteProtocol = 'ftp'.obs;
  final RxString remoteHost = ''.obs;
  final RxString remoteEndpoint = ''.obs;
  final RxString remoteBucket = ''.obs;
  final RxString remotePath = ''.obs;
  final RxString remoteRegion = 'us-east-1'.obs;
  final RxInt remotePort = 21.obs;
  final RxString remoteUsername = ''.obs;
  final RxString remotePassword = ''.obs;
  final RxBool remoteUseSsl = false.obs;
  final RxBool remotePassive = true.obs;
  final Rx<ExternalSourceMode> externalSourceMode =
      ExternalSourceMode.fileSelection.obs;
  final RxString externalSource = ''.obs;
  final remoteHostController = TextEditingController();
  final remoteEndpointController = TextEditingController();
  final remoteBucketController = TextEditingController();
  final remotePathController = TextEditingController();
  final remoteRegionController = TextEditingController(text: 'us-east-1');
  final remotePortController = TextEditingController(text: '21');
  final remoteUsernameController = TextEditingController();
  final remotePasswordController = TextEditingController();
  final externalSourceController = TextEditingController();
  final RxBool rememberPlaybackPositions = false.obs;
  final FocusNode playlistNameFocusNode = FocusNode();

  void togglePlaylistWindow() {
    // Toggle immediately for instant UI feedback
    final wasOpened = isPlaylistWindowOpened.value;
    isPlaylistWindowOpened.value = !wasOpened;

    // Resize window in background without blocking UI
    _resizeWindowForPlaylist(wasOpened);
  }

  Future<void> pickExternalPlaylist() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['m3u', 'm3u8', 'pls'],
      allowMultiple: false,
    );
    if (result == null || result.files.single.path == null) return;
    externalSource.value = result.files.single.path!;
    externalSourceController.text = externalSource.value;
  }

  Future<void> _resizeWindowForPlaylist(bool wasOpened) async {
    final isMaximized = await windowManager.isMaximized();

    // If maximized, don't resize - let the layout handle it
    if (isMaximized) {
      return;
    }

    // If not maximized, resize the window
    final currentSize = await windowManager.getSize();

    if (wasOpened) {
      // Closing playlist - subtract playlist width
      await windowManager.setSize(Size(
          currentSize.width - playlistWindowWidth.value, currentSize.height));
    } else {
      // Opening playlist - add playlist width
      final newWidth = currentSize.width + playlistWindowWidth.value;
      await windowManager.setSize(Size(newWidth, currentSize.height));
    }
  }

  void updatePlaylistWindowSizeOnDrag(DragUpdateDetails details) {
    final dx = details.delta.dx;
    final videoAndControlScreenSize =
        VideoAndControlController.to.videoAndControlScreenSize.value;

    if (dx > 0 && playlistWindowWidth.value > RpSizes.minPlaylistWindowSize) {
      playlistWindowWidth.value -= dx;
    } else if (dx < 0 &&
        videoAndControlScreenSize > RpSizes.minWindowAndControlScreenSize) {
      playlistWindowWidth.value -= dx;
    }
  }

  Future<void> showAddPlaylistModal() {
    return Get.dialog(const RpAddPlaylistModal(), barrierDismissible: false);
  }

  Future<void> showAddRemoteNavigatorModal() async {
    clearForm();
    selectedAlbumType.value = AlbumType.remoteFileNavigator;
    final connected = await Get.dialog<bool>(
      const RpAddPlaylistModal(openRemoteNavigator: true),
      barrierDismissible: false,
    );
    if (connected == true && !isPlaylistWindowOpened.value) {
      togglePlaylistWindow();
    }
  }

  void updateRemoteProtocol(String protocol) {
    final currentPort = int.tryParse(remotePortController.text.trim());
    if (currentPort != null) remotePort.value = currentPort;
    final oldDefault = _defaultRemotePort(
      remoteProtocol.value,
      remoteUseSsl.value,
    );
    remoteProtocol.value = protocol;
    if (remotePort.value == oldDefault) {
      remotePort.value = _defaultRemotePort(protocol, remoteUseSsl.value);
      remotePortController.text = remotePort.value.toString();
    }
  }

  void updateRemoteUseSsl(bool useSsl) {
    final currentPort = int.tryParse(remotePortController.text.trim());
    if (currentPort != null) remotePort.value = currentPort;
    final oldDefault = _defaultRemotePort(
      remoteProtocol.value,
      remoteUseSsl.value,
    );
    remoteUseSsl.value = useSsl;
    if (remotePort.value == oldDefault) {
      remotePort.value = _defaultRemotePort(remoteProtocol.value, useSsl);
      remotePortController.text = remotePort.value.toString();
    }
  }

  int _defaultRemotePort(String protocol, bool useSsl) {
    if (protocol == 'ftp') return useSsl ? 990 : 21;
    return useSsl ? 443 : 80;
  }

  Future<void> pickFolder() async {
    String? folderPath = await FilePicker.platform.getDirectoryPath();
    selectedFolderPath.value = folderPath ?? "";
  }

  Future<void> createAlbum({
    required String name,
    required AlbumType type,
    String folderPath = '',
    bool openRemoteNavigator = false,
  }) async {
    remoteHost.value = remoteHostController.text.trim();
    remoteEndpoint.value = remoteEndpointController.text.trim();
    remoteBucket.value = remoteBucketController.text.trim();
    remotePath.value = remotePathController.text.trim();
    remoteRegion.value = remoteRegionController.text.trim().isEmpty
        ? 'us-east-1'
        : remoteRegionController.text.trim();
    final parsedRemotePort = int.tryParse(remotePortController.text.trim());
    if (type == AlbumType.remoteFileNavigator &&
        (parsedRemotePort == null ||
            parsedRemotePort < 1 ||
            parsedRemotePort > 65535)) {
      RpSnackbar.error(message: LocaleKeys.remoteInvalidPort.tr);
      return;
    }
    if (parsedRemotePort != null) remotePort.value = parsedRemotePort;
    remoteUsername.value = remoteUsernameController.text;
    remotePassword.value = remotePasswordController.text;
    externalSource.value = externalSourceController.text.trim();
    if (name.trim().isEmpty) {
      RpSnackbar.error(message: LocaleKeys.snackFillAllFields.tr);
      return;
    }

    if ((type == AlbumType.internalPlaylist ||
            type == AlbumType.localFileNavigator) &&
        (folderPath.isEmpty ||
            AlbumController.to.albums
                .any((album) => album.location == folderPath))) {
      RpSnackbar.error(message: LocaleKeys.snackFillAllFields.tr);
      return;
    }

    if (type == AlbumType.remoteFileNavigator && remoteHost.value.isEmpty) {
      if (remoteProtocol.value != 's3' && remoteProtocol.value != 'rclone') {
        RpSnackbar.error(message: LocaleKeys.snackFillAllFields.tr);
        return;
      }
    }

    if (type == AlbumType.remoteFileNavigator &&
        remoteProtocol.value == 's3' &&
        (remoteBucket.value.isEmpty ||
            remoteUsername.value.isEmpty ||
            remotePassword.value.isEmpty)) {
      RpSnackbar.error(message: LocaleKeys.snackFillAllFields.tr);
      return;
    }

    if (type == AlbumType.remoteFileNavigator &&
        remoteProtocol.value == 'rclone' &&
        remoteHost.value.isEmpty) {
      RpSnackbar.error(message: LocaleKeys.snackFillAllFields.tr);
      return;
    }

    if (type == AlbumType.externalPlaylist &&
        externalSourceMode.value != ExternalSourceMode.playedItems &&
        externalSourceMode.value != ExternalSourceMode.bookmarkedItems &&
        externalSource.value.isEmpty) {
      RpSnackbar.error(message: LocaleKeys.snackFillAllFields.tr);
      return;
    }

    final albumId = type == AlbumType.remoteFileNavigator
        ? 'remote-${DateTime.now().microsecondsSinceEpoch}'
        : '';
    final album = Album(
      id: albumId.isEmpty ? null : albumId,
      name: name.trim(),
      location: (type == AlbumType.internalPlaylist ||
              type == AlbumType.localFileNavigator)
          ? folderPath
          : '',
      type: type,
      remoteProtocol: remoteProtocol.value,
      remoteHost: remoteHost.value,
      remoteEndpoint: remoteEndpoint.value,
      remoteBucket: remoteBucket.value,
      remotePath: remotePath.value,
      remoteRegion: remoteRegion.value,
      remotePort: remotePort.value,
      remoteUsername: remoteUsername.value,
      remoteKeyringAccount: remotePassword.value.isEmpty ? '' : albumId,
      remoteUseSsl: remoteUseSsl.value,
      remotePassive: remotePassive.value,
      externalSource: externalSource.value,
      externalSourceMode: externalSourceMode.value,
      rememberPlaybackPositions: rememberPlaybackPositions.value,
    );
    if (type == AlbumType.remoteFileNavigator) {
      try {
        RemoteBackend.buildRootUri(album);
      } on FormatException catch (error) {
        RpSnackbar.error(
          message: LocaleKeys.remoteInvalidAddress.trParams({
            'error': error.message,
          }),
        );
        return;
      }
      if (remotePassword.value.isNotEmpty) {
        try {
          await RemoteBackend().storePassword(albumId, remotePassword.value);
        } catch (error) {
          RpSnackbar.error(
            message: LocaleKeys.remoteCredentialStoreFailed.trParams({
              'error': error.toString(),
            }),
          );
          return;
        }
      }
    }
    AlbumController.to.albums.add(album);
    await AlbumController.to.dumpAllAlbumsToStorage();
    await AlbumController.to
        .updateSelectedAlbumIndex(AlbumController.to.albums.length - 1);
    clearForm();
    Get.back(result: openRemoteNavigator ? true : null);
  }

  void createNewPlaylist() async {
    if (playlistNameController.text.trim().isEmpty ||
        selectedFolderPath.isEmpty) {
      RpSnackbar.error(message: LocaleKeys.snackFillAllFields.tr);
      return;
    }

    if (AlbumController.to.albums
        .any((album) => album.location == selectedFolderPath.value)) {
      RpSnackbar.warning(
        title: LocaleKeys.snackAlreadyAdded.tr,
        message: LocaleKeys.snackAlreadyAddedMsg.tr,
      );
      return;
    }

    AlbumController.to.albums.add(
      Album(
        name: playlistNameController.value.text.trim(),
        location: selectedFolderPath.value,
      ),
    );

    /// dump list to local storage
    AlbumController.to.dumpAllAlbumsToStorage();
    await AlbumController.to
        .updateSelectedAlbumIndex(AlbumController.to.albums.length - 1);
    clearForm();
    Get.back();

    RpSnackbar.success(
      title: LocaleKeys.snackPlaylistCreated.tr,
      message: LocaleKeys.snackPlaylistCreatedMsg.tr,
    );
  }

  void clearForm() {
    playlistNameController.clear();
    selectedFolderPath.value = '';
    selectedAlbumName.value = '';
    selectedAlbumType.value = AlbumType.internalPlaylist;
    remoteProtocol.value = 'ftp';
    remoteHost.value = '';
    remoteEndpoint.value = '';
    remoteBucket.value = '';
    remotePath.value = '';
    remoteRegion.value = 'us-east-1';
    remotePort.value = 21;
    remotePortController.text = '21';
    remoteUsername.value = '';
    remotePassword.value = '';
    remoteUseSsl.value = false;
    remotePassive.value = true;
    externalSourceMode.value = ExternalSourceMode.fileSelection;
    externalSource.value = '';
    remoteHostController.clear();
    remoteEndpointController.clear();
    remoteBucketController.clear();
    remotePathController.clear();
    remoteRegionController.text = 'us-east-1';
    remoteUsernameController.clear();
    remotePasswordController.clear();
    externalSourceController.clear();
    rememberPlaybackPositions.value = false;
  }

  @override
  void onClose() {
    playlistNameController.dispose();
    playlistNameFocusNode.dispose();
    remoteHostController.dispose();
    remoteEndpointController.dispose();
    remoteBucketController.dispose();
    remotePathController.dispose();
    remoteRegionController.dispose();
    remotePortController.dispose();
    remoteUsernameController.dispose();
    remotePasswordController.dispose();
    externalSourceController.dispose();
    super.onClose();
  }
}
