import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class OpenFolderOptionsDialog extends StatefulWidget {
  const OpenFolderOptionsDialog({super.key});

  @override
  State<OpenFolderOptionsDialog> createState() =>
      _OpenFolderOptionsDialogState();
}

class _OpenFolderOptionsDialogState extends State<OpenFolderOptionsDialog> {
  bool _includeSubfolders = true;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: RpColors.gray_900,
      title: Text(
        LocaleKeys.menuOpenFolder.tr,
        style: const TextStyle(color: RpColors.white),
      ),
      content: CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        value: _includeSubfolders,
        title: Text(LocaleKeys.openFolderIncludeSubfolders.tr),
        onChanged: (value) =>
            setState(() => _includeSubfolders = value ?? false),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(LocaleKeys.cancel.tr),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, _includeSubfolders),
          child: Text(LocaleKeys.openFolderSelect.tr),
        ),
      ],
    );
  }
}
