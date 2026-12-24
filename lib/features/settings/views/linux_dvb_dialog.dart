import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/playback/controller/controls_controller.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/helpers/linux_dvb.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class LinuxDvbDialog {
  LinuxDvbDialog._();

  static Future<void> show(BuildContext context) async {
    if (!Platform.isLinux) {
      RpSnackbar.warning(message: LocaleKeys.linuxMediaInputOnly.tr);
      return;
    }
    late final List<LinuxDvbFrontend> frontends;
    late final List<LinuxDvbScanTable> tables;
    late final List<LinuxDvbScanResult> savedScans;
    try {
      frontends = await LinuxDvbFrontend.list();
      tables = await LinuxDvbScanTable.list();
      savedScans = await LinuxDvbScanner.listSavedScans();
    } catch (error) {
      RpSnackbar.error(
        message:
            LocaleKeys.linuxDvbScanFailed.trParams({'error': error.toString()}),
      );
      return;
    }
    if (!context.mounted) return;

    LinuxDvbFrontend? selectedFrontend =
        frontends.isEmpty ? null : frontends.first;
    LinuxDvbScanTable? selectedTable;
    String? customTablePath;
    var scanResults = savedScans;
    LinuxDvbScanResult? scanResult =
        scanResults.isEmpty ? null : scanResults.first;
    String? selectedChannel = scanResult?.channels.isEmpty == true
        ? null
        : scanResult?.channels.first;
    var scanning = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: RpColors.gray_900,
          title: Text(
            LocaleKeys.menuOpenDigitalTv.tr,
            style: const TextStyle(color: RpColors.white),
          ),
          content: SizedBox(
            width: 520,
            height: 420,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    LocaleKeys.linuxDvbScanHint.tr,
                    style: const TextStyle(color: RpColors.white_300),
                  ),
                  const SizedBox(height: 12),
                  if (frontends.isEmpty)
                    Text(
                      LocaleKeys.linuxNoDvbFrontends.tr,
                      style: const TextStyle(color: RpColors.white_300),
                    )
                  else
                    DropdownButtonFormField<LinuxDvbFrontend>(
                      initialValue: selectedFrontend,
                      decoration: InputDecoration(
                        labelText: LocaleKeys.linuxDvbDevice.tr,
                      ),
                      items: frontends
                          .map(
                            (frontend) => DropdownMenuItem(
                              value: frontend,
                              child: Text(
                                LocaleKeys.linuxDvbFrontend.trParams({
                                  'adapter': frontend.adapter.toString(),
                                  'frontend': frontend.frontend.toString(),
                                  'driver': frontend.driver,
                                  'path': frontend.path,
                                }),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: scanning
                          ? null
                          : (frontend) =>
                              setState(() => selectedFrontend = frontend),
                    ),
                  if (tables.isNotEmpty)
                    DropdownButtonFormField<LinuxDvbScanTable>(
                      initialValue: selectedTable,
                      decoration: InputDecoration(
                        labelText: LocaleKeys.linuxSelectDvbScanTable.tr,
                      ),
                      items: tables
                          .map(
                            (table) => DropdownMenuItem(
                              value: table,
                              child: Text(
                                table.label,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: scanning
                          ? null
                          : (table) => setState(() {
                                selectedTable = table;
                                customTablePath = null;
                              }),
                    ),
                  if (tables.isEmpty && customTablePath == null)
                    Text(
                      LocaleKeys.linuxNoDvbScanTables.tr,
                      style: const TextStyle(color: RpColors.white_300),
                    ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: scanning
                          ? null
                          : () async {
                              final selection =
                                  await FilePicker.platform.pickFiles(
                                type: FileType.any,
                                allowMultiple: false,
                              );
                              final selectedFiles = selection?.files ?? [];
                              if (selectedFiles.isEmpty) return;
                              final filePath = selectedFiles.single.path;
                              if (filePath != null) {
                                setState(() {
                                  customTablePath = filePath;
                                  selectedTable = null;
                                });
                              }
                            },
                      icon: const Icon(Icons.folder_open),
                      label: Text(LocaleKeys.linuxChooseDvbScanTable.tr),
                    ),
                  ),
                  if (customTablePath != null)
                    Text(
                      customTablePath!,
                      style: const TextStyle(color: RpColors.white_300),
                      overflow: TextOverflow.ellipsis,
                    ),
                  const SizedBox(height: 12),
                  if (scanning) ...[
                    const LinearProgressIndicator(),
                    const SizedBox(height: 8),
                    Text(
                      LocaleKeys.linuxDvbScanning.tr,
                      style: const TextStyle(color: RpColors.white_300),
                    ),
                  ],
                  if (scanResults.isNotEmpty)
                    DropdownButtonFormField<String>(
                      initialValue: scanResult?.configurationPath,
                      decoration: InputDecoration(
                        labelText: LocaleKeys.linuxDvbSavedScans.tr,
                      ),
                      items: scanResults
                          .map(
                            (result) => DropdownMenuItem(
                              value: result.configurationPath,
                              child: Text(
                                result.label,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: scanning
                          ? null
                          : (configurationPath) {
                              if (configurationPath == null) return;
                              final selected = scanResults.firstWhere(
                                (result) =>
                                    result.configurationPath ==
                                    configurationPath,
                              );
                              setState(() {
                                scanResult = selected;
                                selectedChannel = selected.channels.first;
                              });
                            },
                    ),
                  if (scanResult != null) ...[
                    DropdownButtonFormField<String>(
                      initialValue: selectedChannel,
                      decoration: InputDecoration(
                        labelText: LocaleKeys.linuxDvbChannels.tr,
                      ),
                      items: scanResult!.channels
                          .map(
                            (channel) => DropdownMenuItem(
                              value: channel,
                              child: Text(channel),
                            ),
                          )
                          .toList(),
                      onChanged: (channel) =>
                          setState(() => selectedChannel = channel),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${scanResult!.channels.length} '
                      '${LocaleKeys.linuxDvbChannels.tr.toLowerCase()}',
                      style: const TextStyle(color: RpColors.white_300),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: scanning ? null : () => Navigator.pop(dialogContext),
              child: Text(LocaleKeys.cancel.tr),
            ),
            TextButton(
              onPressed: scanning ||
                      selectedFrontend == null ||
                      (customTablePath == null && selectedTable == null)
                  ? null
                  : () async {
                      setState(() {
                        scanning = true;
                        scanResult = null;
                        selectedChannel = null;
                      });
                      try {
                        final result = await LinuxDvbScanner.scan(
                          frontend: selectedFrontend!,
                          scanTablePath: customTablePath ?? selectedTable!.path,
                        );
                        if (!dialogContext.mounted) return;
                        setState(() {
                          scanResults = [result, ...scanResults];
                          scanResult = result;
                          selectedChannel = result.channels.first;
                        });
                      } catch (error) {
                        RpSnackbar.error(
                          message: LocaleKeys.linuxDvbScanFailed
                              .trParams({'error': error.toString()}),
                        );
                      } finally {
                        if (dialogContext.mounted) {
                          setState(() => scanning = false);
                        }
                      }
                    },
              child: Text(LocaleKeys.linuxDvbScan.tr),
            ),
            ElevatedButton(
              onPressed: scanResult == null || selectedChannel == null
                  ? null
                  : () async {
                      try {
                        await ControlsController.to.openDvbChannel(
                          channel: selectedChannel!,
                          channelsFile: scanResult!.configurationPath,
                        );
                        if (dialogContext.mounted) {
                          Navigator.pop(dialogContext);
                        }
                      } catch (error) {
                        RpSnackbar.error(
                          message: LocaleKeys.linuxDvbScanFailed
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
}
