import 'dart:io';

class LinuxDiscImageMount {
  const LinuxDiscImageMount({
    required this.loopDevice,
    required this.mountPath,
  });

  final String loopDevice;
  final String mountPath;
}

class LinuxDiscImage {
  LinuxDiscImage._();

  static Future<LinuxDiscImageMount> mount(String imagePath) async {
    if (!Platform.isLinux) {
      throw UnsupportedError('Disc images are supported on Linux only.');
    }
    if (!imagePath.toLowerCase().endsWith('.iso')) {
      throw const FormatException('Select a .iso disc image.');
    }
    final image = File(imagePath);
    if (!await image.exists()) {
      throw FileSystemException('Disc image was not found.', imagePath);
    }

    final setup = await _run([
      'loop-setup',
      '--file',
      image.absolute.path,
      '--read-only',
    ]);
    final loopDevice =
        RegExp(r'\b/dev/loop\d+\b').firstMatch(setup.stdout)?.group(0);
    if (loopDevice == null) {
      throw const FormatException('UDisks did not return a loop device.');
    }

    var mountedSuccessfully = false;
    try {
      final mounted = await _run([
        'mount',
        '--block-device',
        loopDevice,
        '--options',
        'ro',
      ]);
      mountedSuccessfully = true;
      final mountPath = _parseMountPath(mounted.stdout);
      if (mountPath == null || !await Directory(mountPath).exists()) {
        throw const FormatException('UDisks did not return a mount path.');
      }
      return LinuxDiscImageMount(
        loopDevice: loopDevice,
        mountPath: mountPath,
      );
    } catch (_) {
      if (mountedSuccessfully) {
        await _run(['unmount', '--block-device', loopDevice]);
      }
      await _deleteLoopDevice(loopDevice);
      rethrow;
    }
  }

  static Future<void> validateDiscType(
    String mountPath, {
    required bool bluRay,
  }) async {
    final marker = Directory(
      '$mountPath/${bluRay ? 'BDMV' : 'VIDEO_TS'}',
    );
    if (!await marker.exists()) {
      throw FormatException(
        'The ISO does not contain a ${bluRay ? 'BDMV' : 'VIDEO_TS'} folder.',
      );
    }
  }

  static Future<void> unmount(LinuxDiscImageMount mount) async {
    await _run(['unmount', '--block-device', mount.loopDevice]);
    await _deleteLoopDevice(mount.loopDevice);
  }

  static String? _parseMountPath(String output) {
    final match = RegExp(r'\bMounted .+ at (.+)\.$').firstMatch(output.trim());
    if (match == null) return null;
    return match
        .group(1)!
        .replaceAll(r'\040', ' ')
        .replaceAll(r'\011', '\t')
        .replaceAll(r'\134', '\\');
  }

  static Future<void> _deleteLoopDevice(String loopDevice) async {
    await _run(['loop-delete', '--block-device', loopDevice]);
  }

  static Future<ProcessResult> _run(List<String> arguments) async {
    late final ProcessResult result;
    try {
      result = await Process.run(
        'udisksctl',
        arguments,
        environment: Map<String, String>.of(Platform.environment)
          ..['LC_ALL'] = 'C',
        runInShell: false,
      );
    } on ProcessException catch (error) {
      throw StateError('udisksctl is unavailable. Install the udisks2 package. '
          '$error');
    }
    if (result.exitCode != 0) {
      final error = (result.stderr as String).trim();
      throw ProcessException(
        'udisksctl',
        arguments,
        error.isEmpty ? 'Command failed.' : error,
        result.exitCode,
      );
    }
    return result;
  }
}
