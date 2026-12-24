import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/utils/helpers/linux_video_devices.dart';

void main() {
  test('V4L2 integer controls are parsed with their range and value', () {
    final parsedControl = LinuxV4l2Control.tryParse(
      'brightness 0x00980900 (int) : min=0 max=255 step=1 '
      'default=128 value=96',
    );

    expect(parsedControl, isNotNull);
    final control = parsedControl!;
    expect(control.name, 'brightness');
    expect(control.minimum, 0);
    expect(control.maximum, 255);
    expect(control.step, 1);
    expect(control.value, 96);
    expect(control.isAdjustableInteger, isTrue);
  });

  test('V4L2 controls without numeric ranges are ignored', () {
    expect(
      LinuxV4l2Control.tryParse(
        'focus_auto 0x009a090c (bool) : default=1 value=1',
      ),
      isNull,
    );
    expect(
      LinuxV4l2Control.tryParse(
        'brightness 0x00980900 (int) : min=10 max=0 step=0 value=2',
      ),
      isNull,
    );
  });
}
