import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';

class NativeBackendVideo extends StatelessWidget {
  const NativeBackendVideo({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = NativePlaybackBackendController.to;
    return Obx(() {
      final textureId = controller.textureId.value;
      if (textureId == null) {
        return const ColoredBox(color: Colors.black);
      }
      return Texture(
        textureId: textureId,
        filterQuality: FilterQuality.medium,
      );
    });
  }
}
