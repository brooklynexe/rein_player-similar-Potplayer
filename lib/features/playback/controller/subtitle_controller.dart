import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:media_kit/media_kit.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/utils/constants/rp_keys.dart';
import 'package:rein_player/utils/local_storage/rp_local_storage.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

import '../../settings/models/settings.dart';

class SubtitleController extends GetxController {
  static SubtitleController get to => Get.find();

  final storage = RpLocalStorage();

  final player = VideoAndControlController.to.videoPlayerController.player;

  RxBool isSubtitleEnabled = false.obs;
  String currentSubtitleContent = "";
  String? _lastLoadedSubtitlePath;

  @override
  void onInit() async {
    super.onInit();
    final settingsData = await storage.readData(RpKeysConstants.settingsKey);
    if (settingsData != null) {
      final settings = Settings.fromJson((settingsData));
      isSubtitleEnabled.value = settings.isSubtitleEnabled;
    }
  }

  /// load subtitle from file system
  Future<void> loadSubtitle() async {
    if (SettingsController.to.settings.playbackBackend !=
        PlaybackBackendKind.mpv) {
      RpSnackbar.warning(
        message: LocaleKeys.subtitleBackendRequired.tr,
      );
      return;
    }
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['srt', 'vtt', 'ass', 'ssa'],
      allowMultiple: false,
    );

    final filePath = result?.files.single.path;
    if (filePath == null) return;
    await _loadSubtitleFile(filePath);
  }

  Future<void> reloadSubtitle() async {
    if (_lastLoadedSubtitlePath == null) {
      RpSnackbar.info(
        message: LocaleKeys.snackSubtitleReloadUnavailable.tr,
      );
      return;
    }
    await _loadSubtitleFile(_lastLoadedSubtitlePath!);
  }

  Future<void> _loadSubtitleFile(String filePath) async {
    if (SettingsController.to.settings.playbackBackend !=
        PlaybackBackendKind.mpv) {
      RpSnackbar.warning(
        message: LocaleKeys.subtitleBackendRequired.tr,
      );
      return;
    }
    final extension = filePath.split('.').last.toLowerCase();
    if (!const {'srt', 'vtt', 'ass', 'ssa'}.contains(extension)) {
      RpSnackbar.error(message: LocaleKeys.snackSubtitleFormatError.tr);
      return;
    }
    try {
      final content = await File(filePath).readAsString();
      await player.setSubtitleTrack(SubtitleTrack.data(content));
      currentSubtitleContent = content;
      _lastLoadedSubtitlePath = filePath;
      isSubtitleEnabled.value = true;
      RpSnackbar.success(
        title: LocaleKeys.snackSubtitleLoaded.tr,
        message: LocaleKeys.snackSubtitleLoadedMsg.tr,
      );
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.subtitleLoadFailed.trParams({
          'error': error.toString(),
        }),
      );
    }
  }

  Future<void> disableSubtitle() async {
    await player.setSubtitleTrack(SubtitleTrack.no());
  }

  /// toggle subtitle
  void toggleSubtitle() async {
    if (isSubtitleEnabled.value) {
      isSubtitleEnabled.value = false;
      await disableSubtitle();
    } else {
      isSubtitleEnabled.value = true;
      if (currentSubtitleContent.isNotEmpty) {
        await player
            .setSubtitleTrack(SubtitleTrack.data(currentSubtitleContent));
      } else {
        await player.setSubtitleTrack(SubtitleTrack.auto());
      }
    }
    final settings = SettingsController.to.settings;
    settings.isSubtitleEnabled = isSubtitleEnabled.value;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
  }
}
