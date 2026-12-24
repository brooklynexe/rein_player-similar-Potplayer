import 'package:get/get.dart';
import 'package:rein_player/features/playback/controller/controls_controller.dart';
import 'package:rein_player/features/player_frame/views/navigator_dialog.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/features/settings/views/open_url_dialog.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';

class OpenActionController {
  OpenActionController._();

  static Future<void> executeDefaultOpenAction() async {
    switch (SettingsController.to.settings.defaultOpenAction) {
      case DefaultOpenAction.files:
        await ControlsController.to.open();
      case DefaultOpenAction.url:
        final context = Get.context;
        if (context != null) await OpenUrlDialog.show(context);
      case DefaultOpenAction.folder:
        await ControlsController.to.openFolder();
      case DefaultOpenAction.navigator:
        Get.dialog(const NavigatorDialog());
    }
  }
}
