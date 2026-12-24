import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/playback/controller/controls_controller.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class LinuxMediaInputDialog {
  LinuxMediaInputDialog._();

  static Future<void> showVideoDevices(
    BuildContext context, {
    required bool analogTuner,
  }) async {
    if (!Platform.isLinux) {
      RpSnackbar.warning(message: LocaleKeys.linuxMediaInputOnly.tr);
      return;
    }
    final devices = await _listDevicePaths(RegExp(r'^video\d+$'));
    if (!context.mounted) return;
    var selectedPath = devices.isEmpty ? null : devices.first;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: RpColors.gray_900,
          title: Text(
            analogTuner
                ? LocaleKeys.menuOpenAnalogTv.tr
                : LocaleKeys.menuOpenVideoDevice.tr,
            style: const TextStyle(color: RpColors.white),
          ),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  analogTuner
                      ? LocaleKeys.linuxAnalogTunerNote.tr
                      : LocaleKeys.linuxVideoDeviceNote.tr,
                  style: const TextStyle(color: RpColors.white_300),
                ),
                const SizedBox(height: 8),
                if (devices.isEmpty)
                  Text(
                    LocaleKeys.linuxNoVideoDevices.tr,
                    style: const TextStyle(color: RpColors.white_300),
                  )
                else
                  RadioGroup<String>(
                    groupValue: selectedPath,
                    onChanged: (value) => setState(() => selectedPath = value),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: devices
                          .map(
                            (devicePath) => RadioListTile<String>(
                              value: devicePath,
                              title: Text(
                                devicePath,
                                style: const TextStyle(color: RpColors.white),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(LocaleKeys.cancel.tr),
            ),
            ElevatedButton(
              onPressed: selectedPath == null
                  ? null
                  : () async {
                      try {
                        await ControlsController.to
                            .openLinuxVideoDevice(selectedPath!);
                        if (dialogContext.mounted) {
                          Navigator.pop(dialogContext);
                        }
                      } catch (error) {
                        RpSnackbar.error(
                          message: LocaleKeys.linuxMediaInputFailed
                              .trParams({'error': error.toString()}),
                        );
                      }
                    },
              child: Text(LocaleKeys.navigatorOpen.tr),
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> showOpticalDisc(
    BuildContext context, {
    required bool bluRay,
  }) async {
    if (!Platform.isLinux) {
      RpSnackbar.warning(message: LocaleKeys.linuxMediaInputOnly.tr);
      return;
    }
    final devices = await _listDevicePaths(RegExp(r'^(?:sr\d+|cdrom|dvd)$'));
    if (!context.mounted) return;
    var selectedPath = devices.isEmpty ? null : devices.first;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: RpColors.gray_900,
          title: Text(
            bluRay ? LocaleKeys.menuOpenBluRay.tr : LocaleKeys.menuOpenDvd.tr,
            style: const TextStyle(color: RpColors.white),
          ),
          content: SizedBox(
            width: 400,
            child: devices.isEmpty
                ? Text(
                    LocaleKeys.linuxNoOpticalDevices.tr,
                    style: const TextStyle(color: RpColors.white_300),
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      RadioGroup<String>(
                        groupValue: selectedPath,
                        onChanged: (value) =>
                            setState(() => selectedPath = value),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: devices
                              .map(
                                (devicePath) => RadioListTile<String>(
                                  value: devicePath,
                                  title: Text(
                                    devicePath,
                                    style: const TextStyle(
                                      color: RpColors.white,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ],
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(LocaleKeys.cancel.tr),
            ),
            ElevatedButton(
              onPressed: selectedPath == null
                  ? null
                  : () async {
                      try {
                        await ControlsController.to.openLinuxOpticalDisc(
                          devicePath: selectedPath!,
                          bluRay: bluRay,
                        );
                        if (dialogContext.mounted) {
                          Navigator.pop(dialogContext);
                        }
                      } catch (error) {
                        RpSnackbar.error(
                          message: LocaleKeys.linuxMediaInputFailed
                              .trParams({'error': error.toString()}),
                        );
                      }
                    },
              child: Text(LocaleKeys.navigatorOpen.tr),
            ),
          ],
        ),
      ),
    );
  }

  static Future<List<String>> _listDevicePaths(RegExp deviceName) async {
    final paths = <String>[];
    await for (final entity in Directory('/dev').list(followLinks: false)) {
      final name =
          entity.uri.pathSegments.isEmpty ? '' : entity.uri.pathSegments.last;
      if (deviceName.hasMatch(name) &&
          FileSystemEntity.typeSync(entity.path, followLinks: true) !=
              FileSystemEntityType.notFound) {
        paths.add(entity.path);
      }
    }
    paths.sort();
    return paths;
  }
}
