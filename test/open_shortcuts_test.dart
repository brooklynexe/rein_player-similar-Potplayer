import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:rein_player/features/settings/controller/keyboard_preferences_controller.dart';
import 'package:rein_player/features/playlist/controller/playlist_controller.dart';
import 'package:rein_player/utils/localization/app_translations.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory storageDirectory;

  setUpAll(() async {
    storageDirectory =
        await Directory.systemTemp.createTemp('rein-player-open-tests-');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => storageDirectory.path,
    );
    await GetStorage.init();
  });

  tearDownAll(() async {
    await GetStorage().erase();
    await storageDirectory.delete(recursive: true);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      null,
    );
  });

  test('Open actions use the PotPlayer shortcut defaults', () {
    const bindings = KeyboardPreferencesController.defaultBindings;

    expect(bindings['open_file'], LogicalKeyboardKey.keyO);
    expect(bindings['open_url'], LogicalKeyboardKey.keyU);
    expect(bindings['open_folder'], LogicalKeyboardKey.f2);
    expect(bindings['open_remote'], LogicalKeyboardKey.f12);
    expect(bindings['open_clipboard'], LogicalKeyboardKey.keyV);
    expect(bindings['reopen_current_item'], LogicalKeyboardKey.keyY);
    expect(bindings['load_subtitle'], LogicalKeyboardKey.keyO);
    expect(bindings['reload_subtitle'], LogicalKeyboardKey.keyY);
    expect(bindings['open_screen_capture'], LogicalKeyboardKey.keyS);
    expect(bindings['default_open_action'], LogicalKeyboardKey.f12);
    expect(bindings['open_video_device'], LogicalKeyboardKey.keyJ);
    expect(bindings['open_analog_tv'], LogicalKeyboardKey.keyW);
    expect(bindings['open_dvb'], LogicalKeyboardKey.keyK);
    expect(bindings['open_bluray'], LogicalKeyboardKey.keyD);
  });

  test('remote connection port defaults track protocol and SSL settings', () {
    final controller = PlaylistController();
    addTearDown(controller.onClose);

    controller.updateRemoteProtocol('webdav');
    expect(controller.remotePort.value, 80);

    controller.updateRemoteUseSsl(true);
    expect(controller.remotePort.value, 443);

    controller.remotePort.value = 8443;
    controller.remotePortController.text = '8443';
    controller.updateRemoteUseSsl(false);
    expect(controller.remotePort.value, 8443);
  });

  test('Open actions have English and Indonesian labels', () {
    final translations = AppTranslations().keys;

    expect(
      translations['en_US']![LocaleKeys.menuOpenRemote],
      'Open Remote Storage',
    );
    expect(
      translations['id']![LocaleKeys.menuOpenRemote],
      'Buka Penyimpanan Jarak Jauh',
    );
    expect(
      translations['id']![LocaleKeys.remotePort],
      'Port',
    );
    expect(
      translations['en_US']![LocaleKeys.menuOpenDigitalTv],
      'Open Digital TV (DVB)',
    );
    expect(
      translations['id']![LocaleKeys.menuOpenDigitalTv],
      'Buka TV Digital (DVB)',
    );
    expect(
      translations['en_US']![LocaleKeys.menuOpenIptv],
      'Open IPTV',
    );
    expect(
      translations['id']![LocaleKeys.menuOpenIptv],
      'Buka IPTV',
    );
    expect(
      translations['en_US']![LocaleKeys.menuOpenDvdIso],
      'Open DVD ISO...',
    );
    expect(
      translations['id']![LocaleKeys.menuOpenBluRayIso],
      'Buka ISO Blu-ray...',
    );
  });
}
