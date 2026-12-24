import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/utils/helpers/linux_disc_image.dart';

void main() {
  test('disc image validation checks DVD and Blu-ray structures', () async {
    final root = await Directory.systemTemp.createTemp('rein-disc-iso-');
    try {
      await Directory('${root.path}/VIDEO_TS').create();
      await Directory('${root.path}/BDMV').create();

      await LinuxDiscImage.validateDiscType(root.path, bluRay: false);
      await LinuxDiscImage.validateDiscType(root.path, bluRay: true);

      await Directory('${root.path}/VIDEO_TS').delete();
      await expectLater(
        LinuxDiscImage.validateDiscType(root.path, bluRay: false),
        throwsFormatException,
      );
    } finally {
      await root.delete(recursive: true);
    }
  });
}
