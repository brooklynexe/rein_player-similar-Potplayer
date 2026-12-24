import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/playback/controller/controls_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class OpenUrlDialog {
  static Future<void> show(BuildContext context) async {
    final settingsController = SettingsController.to;
    var initialUrl = '';
    if (settingsController.settings.autoPasteUrlFromClipboard) {
      initialUrl =
          (await Clipboard.getData(Clipboard.kTextPlain))?.text?.trim() ?? '';
    }
    if (!context.mounted) return;
    final urlController = TextEditingController(text: initialUrl);
    final formKey = GlobalKey<FormState>();
    var isOpening = false;
    var rememberHistory = settingsController.settings.rememberUrlHistory;
    var autoPasteClipboard =
        settingsController.settings.autoPasteUrlFromClipboard;
    var showFileUrlList = false;
    String? selectedHistoryUrl;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: RpColors.gray_900,
          title: Text(
            LocaleKeys.menuOpenUrl.tr,
            style: const TextStyle(color: RpColors.white),
          ),
          content: SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Form(
                  key: formKey,
                  child: TextFormField(
                    controller: urlController,
                    autofocus: true,
                    keyboardType: TextInputType.url,
                    style: const TextStyle(color: RpColors.white),
                    decoration: InputDecoration(
                      labelText: LocaleKeys.navigatorMediaUrl.tr,
                      hintText: 'https://example.com/video.mp4',
                      labelStyle: const TextStyle(color: RpColors.white_300),
                    ),
                    validator: (value) {
                      final uri = Uri.tryParse(value?.trim() ?? '');
                      if (uri == null || uri.scheme.isEmpty) {
                        return LocaleKeys.openUrlInvalid.tr;
                      }
                      if (uri.hasAuthority && uri.host.isEmpty) {
                        return LocaleKeys.openUrlInvalidHost.tr;
                      }
                      return null;
                    },
                    onFieldSubmitted: (_) => submit(
                      context,
                      formKey,
                      urlController,
                      () => isOpening,
                      (value) => isOpening = value,
                      setState,
                    ),
                  ),
                ),
                if (settingsController.settings.urlHistory.isNotEmpty)
                  Column(
                    children: [
                      SegmentedButton<bool>(
                        segments: [
                          ButtonSegment(
                            value: false,
                            label: Text(LocaleKeys.openUrlRecentList.tr),
                          ),
                          ButtonSegment(
                            value: true,
                            label: Text(LocaleKeys.openUrlFileList.tr),
                          ),
                        ],
                        selected: {showFileUrlList},
                        onSelectionChanged: (selection) => setState(
                          () => showFileUrlList = selection.single,
                        ),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButton<String>(
                              isExpanded: true,
                              value: null,
                              hint: Text(LocaleKeys.openUrlRecent.tr),
                              items: settingsController.settings.urlHistory
                                  .where(
                                    (url) =>
                                        (Uri.tryParse(url)?.scheme == 'file') ==
                                        showFileUrlList,
                                  )
                                  .map(
                                    (url) => DropdownMenuItem(
                                      value: url,
                                      child: Text(
                                        url,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (url) {
                                if (url == null) return;
                                setState(() {
                                  selectedHistoryUrl = url;
                                  urlController.text = url;
                                  urlController.selection =
                                      TextSelection.collapsed(
                                          offset: url.length);
                                });
                              },
                            ),
                          ),
                          if (selectedHistoryUrl != null &&
                              Uri.tryParse(selectedHistoryUrl!)?.scheme ==
                                  'file')
                            IconButton(
                              tooltip: LocaleKeys.openUrlOpenFileLocation.tr,
                              onPressed: () async {
                                try {
                                  final uri = Uri.parse(selectedHistoryUrl!);
                                  final parent = File.fromUri(uri).parent.uri;
                                  final opened = await launchUrl(
                                    parent,
                                    mode: LaunchMode.externalApplication,
                                  );
                                  if (!opened) {
                                    throw StateError(
                                      'The system could not open the file location.',
                                    );
                                  }
                                } catch (error) {
                                  RpSnackbar.error(
                                    message: LocaleKeys
                                        .openUrlCouldNotOpenLocation
                                        .trParams({
                                      'error': error.toString(),
                                    }),
                                  );
                                }
                              },
                              icon: const Icon(Icons.folder_open),
                            ),
                          IconButton(
                            tooltip: LocaleKeys.openUrlClearHistory.tr,
                            onPressed: () async {
                              await settingsController.clearUrlHistory();
                              setState(() => selectedHistoryUrl = null);
                            },
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                    ],
                  ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: rememberHistory,
                  title: Text(LocaleKeys.openUrlRememberHistory.tr),
                  onChanged: (value) async {
                    rememberHistory = value ?? false;
                    await settingsController.updateUrlHistoryOptions(
                      rememberHistory: rememberHistory,
                      autoPasteFromClipboard: autoPasteClipboard,
                    );
                    setState(() {});
                  },
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: autoPasteClipboard,
                  title: Text(LocaleKeys.openUrlAutoPasteClipboard.tr),
                  onChanged: (value) async {
                    autoPasteClipboard = value ?? false;
                    await settingsController.updateUrlHistoryOptions(
                      rememberHistory: rememberHistory,
                      autoPasteFromClipboard: autoPasteClipboard,
                    );
                    setState(() {});
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isOpening ? null : () => Navigator.pop(context),
              child: Text(
                LocaleKeys.cancel.tr,
                style: const TextStyle(color: RpColors.white_300),
              ),
            ),
            ElevatedButton(
              onPressed: isOpening
                  ? null
                  : () => submit(
                        context,
                        formKey,
                        urlController,
                        () => isOpening,
                        (value) => isOpening = value,
                        setState,
                      ),
              child: Text(LocaleKeys.navigatorOpen.tr),
            ),
          ],
        ),
      ),
    );
    urlController.dispose();
  }

  static Future<void> submit(
    BuildContext context,
    GlobalKey<FormState> formKey,
    TextEditingController urlController,
    bool Function() getIsOpening,
    void Function(bool) setIsOpening,
    StateSetter setState,
  ) async {
    if (getIsOpening() || !formKey.currentState!.validate()) return;
    setIsOpening(true);
    setState(() {});
    try {
      await ControlsController.to.openUrl(urlController.text.trim());
      if (context.mounted) Navigator.pop(context);
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.navigatorCouldNotOpenUrl
            .trParams({'error': error.toString()}),
      );
      setIsOpening(false);
      if (context.mounted) setState(() {});
    }
  }
}
