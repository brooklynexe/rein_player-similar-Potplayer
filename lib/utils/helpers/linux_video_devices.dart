import 'dart:io';

class LinuxVideoDevice {
  const LinuxVideoDevice({
    required this.path,
    required this.name,
    required this.driver,
  });

  final String path;
  final String name;
  final String driver;

  static Future<List<LinuxVideoDevice>> list({bool tunersOnly = false}) async {
    final devices = <LinuxVideoDevice>[];
    await for (final entity in Directory('/dev').list(followLinks: false)) {
      final name =
          entity.uri.pathSegments.isEmpty ? '' : entity.uri.pathSegments.last;
      if (!RegExp(r'^video\d+$').hasMatch(name) ||
          FileSystemEntity.typeSync(entity.path, followLinks: true) ==
              FileSystemEntityType.notFound) {
        continue;
      }

      final sysfsPath = '/sys/class/video4linux/$name';
      final deviceName = await _readTrimmed('$sysfsPath/name');
      final driverPath = '$sysfsPath/device/driver';
      var driver = 'Unknown';
      if (await Link(driverPath).exists()) {
        driver = _basename(await Link(driverPath).resolveSymbolicLinks());
      }
      if (tunersOnly) {
        final capabilities = await Process.run(
          'v4l2-ctl',
          ['--device', entity.path, '--all'],
        );
        if (capabilities.exitCode != 0 ||
            !RegExp(
              r'^\s*Tuner\s*:',
              caseSensitive: false,
              multiLine: true,
            ).hasMatch(
              capabilities.stdout.toString(),
            )) {
          continue;
        }
      }
      devices.add(
        LinuxVideoDevice(
          path: entity.path,
          name: deviceName ?? name,
          driver: driver,
        ),
      );
    }
    devices.sort((left, right) => left.path.compareTo(right.path));
    return devices;
  }

  static Future<List<LinuxV4l2Control>> readControls(String devicePath) async {
    final result = await Process.run(
      'v4l2-ctl',
      ['--device', devicePath, '--list-ctrls'],
    );
    if (result.exitCode != 0) {
      throw ProcessException(
        'v4l2-ctl',
        ['--device', devicePath, '--list-ctrls'],
        result.stderr.toString(),
        result.exitCode,
      );
    }
    return result.stdout
        .toString()
        .split(RegExp(r'\r?\n'))
        .map(LinuxV4l2Control.tryParse)
        .whereType<LinuxV4l2Control>()
        .toList();
  }

  static Future<void> setControl({
    required String devicePath,
    required LinuxV4l2Control control,
    required int value,
  }) async {
    if (value < control.minimum ||
        value > control.maximum ||
        (value - control.minimum) % control.step != 0) {
      throw ArgumentError.value(value, 'value', 'Outside control range');
    }
    final argument = '${control.name}=$value';
    final result = await Process.run(
      'v4l2-ctl',
      ['--device', devicePath, '--set-ctrl', argument],
    );
    if (result.exitCode != 0) {
      throw ProcessException(
        'v4l2-ctl',
        ['--device', devicePath, '--set-ctrl', argument],
        result.stderr.toString(),
        result.exitCode,
      );
    }
  }

  static Future<void> setTunerFrequency({
    required String devicePath,
    required double frequencyMhz,
  }) async {
    if (!frequencyMhz.isFinite || frequencyMhz <= 0) {
      throw ArgumentError.value(
        frequencyMhz,
        'frequencyMhz',
        'Frequency must be a positive number.',
      );
    }
    final argument = '--set-freq=$frequencyMhz';
    final result = await Process.run(
      'v4l2-ctl',
      ['--device', devicePath, argument],
    );
    if (result.exitCode != 0) {
      throw ProcessException(
        'v4l2-ctl',
        ['--device', devicePath, argument],
        result.stderr.toString(),
        result.exitCode,
      );
    }
  }

  static Future<String?> _readTrimmed(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) return null;
    final value = (await file.readAsString()).trim();
    return value.isEmpty ? null : value;
  }

  static String _basename(String filePath) =>
      filePath.split(Platform.pathSeparator).last;
}

class LinuxV4l2Control {
  const LinuxV4l2Control({
    required this.name,
    required this.type,
    required this.minimum,
    required this.maximum,
    required this.step,
    required this.value,
    required this.writable,
  });

  static final _controlPattern = RegExp(
    r'^\s*([a-zA-Z0-9_]+)\s+0x[0-9a-fA-F]+\s+\(([^)]+)\)\s*:\s*(.*)$',
  );
  static final _numberPattern = RegExp(r'\b(min|max|step|value)=(-?\d+)\b');

  final String name;
  final String type;
  final int minimum;
  final int maximum;
  final int step;
  final int value;
  final bool writable;

  bool get isAdjustableInteger =>
      writable &&
      (type == 'int' || type == 'bool') &&
      maximum > minimum &&
      maximum - minimum <= 10000 &&
      maximum - minimum >= step &&
      step > 0;

  static LinuxV4l2Control? tryParse(String line) {
    final controlMatch = _controlPattern.firstMatch(line);
    if (controlMatch == null) return null;
    final values = {
      for (final match in _numberPattern.allMatches(controlMatch.group(3)!))
        match.group(1)!: int.parse(match.group(2)!),
    };
    final minimum = values['min'];
    final maximum = values['max'];
    final step = values['step'];
    final value = values['value'];
    if (minimum == null ||
        maximum == null ||
        step == null ||
        value == null ||
        step <= 0 ||
        maximum < minimum) {
      return null;
    }
    return LinuxV4l2Control(
      name: controlMatch.group(1)!,
      type: controlMatch.group(2)!,
      minimum: minimum,
      maximum: maximum,
      step: step,
      value: value,
      writable: !RegExp(r'\b(?:read-only|inactive)\b').hasMatch(line),
    );
  }
}
