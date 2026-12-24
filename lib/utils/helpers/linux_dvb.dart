import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class LinuxDvbFrontend {
  const LinuxDvbFrontend({
    required this.adapter,
    required this.frontend,
    required this.path,
    required this.driver,
  });

  final int adapter;
  final int frontend;
  final String path;
  final String driver;

  static Future<List<LinuxDvbFrontend>> list() async {
    final root = Directory('/dev/dvb');
    if (!await root.exists()) return [];
    final frontends = <LinuxDvbFrontend>[];
    await for (final adapterEntity in root.list()) {
      final adapterMatch =
          RegExp(r'^adapter(\d+)$').firstMatch(p.basename(adapterEntity.path));
      if (adapterMatch == null || adapterEntity is! Directory) continue;
      final adapter = int.parse(adapterMatch.group(1)!);
      await for (final frontendEntity in adapterEntity.list()) {
        final frontendMatch = RegExp(r'^frontend(\d+)$')
            .firstMatch(p.basename(frontendEntity.path));
        if (frontendMatch == null ||
            FileSystemEntity.typeSync(frontendEntity.path) ==
                FileSystemEntityType.notFound) {
          continue;
        }
        final sysfsDriver = '/sys/class/dvb/dvb$adapter.frontend'
            '${frontendMatch.group(1)}/device/driver';
        var driver = 'Unknown';
        if (await Link(sysfsDriver).exists()) {
          driver = p.basename(await Link(sysfsDriver).resolveSymbolicLinks());
        }
        frontends.add(
          LinuxDvbFrontend(
            adapter: adapter,
            frontend: int.parse(frontendMatch.group(1)!),
            path: frontendEntity.path,
            driver: driver,
          ),
        );
      }
    }
    frontends.sort((left, right) => left.path.compareTo(right.path));
    return frontends;
  }
}

class LinuxDvbScanTable {
  const LinuxDvbScanTable({
    required this.label,
    required this.path,
  });

  final String label;
  final String path;

  static Future<List<LinuxDvbScanTable>> list() async {
    final root = Directory('/usr/share/dvbv5');
    if (!await root.exists()) return [];
    final tables = <LinuxDvbScanTable>[];
    await for (final entity in root.list(recursive: true, followLinks: false)) {
      if (entity is! File) continue;
      final relativePath = p.relative(entity.path, from: root.path);
      tables.add(LinuxDvbScanTable(label: relativePath, path: entity.path));
    }
    tables.sort((left, right) => left.label.compareTo(right.label));
    return tables;
  }
}

class LinuxDvbScanResult {
  const LinuxDvbScanResult({
    required this.configurationPath,
    required this.channels,
  });

  final String configurationPath;
  final List<String> channels;

  String get label => p.basename(configurationPath);
}

class LinuxDvbScanner {
  LinuxDvbScanner._();

  static Future<List<LinuxDvbScanResult>> listSavedScans() async {
    final supportDirectory = await getApplicationSupportDirectory();
    final directory = Directory(p.join(supportDirectory.path, 'dvb'));
    if (!await directory.exists()) return [];
    final results = <LinuxDvbScanResult>[];
    await for (final entity in directory.list(followLinks: false)) {
      if (entity is! File || !entity.path.endsWith('.conf')) continue;
      final channels = parseChannels(await entity.readAsString());
      if (channels.isNotEmpty) {
        results.add(
          LinuxDvbScanResult(
            configurationPath: entity.path,
            channels: channels,
          ),
        );
      }
    }
    results.sort((left, right) =>
        right.configurationPath.compareTo(left.configurationPath));
    return results;
  }

  static Future<LinuxDvbScanResult> scan({
    required LinuxDvbFrontend frontend,
    required String scanTablePath,
  }) async {
    if (!await File(scanTablePath).exists()) {
      throw ArgumentError.value(
        scanTablePath,
        'scanTablePath',
        'The DVB scan table does not exist.',
      );
    }
    final supportDirectory = await getApplicationSupportDirectory();
    final outputDirectory = Directory(p.join(supportDirectory.path, 'dvb'));
    await outputDirectory.create(recursive: true);
    final outputPath = p.join(
      outputDirectory.path,
      'channels-${DateTime.now().millisecondsSinceEpoch}.conf',
    );
    final arguments = [
      '--adapter=${frontend.adapter}',
      '--frontend=${frontend.frontend}',
      '--output-format=dvbv5',
      '--output=$outputPath',
      scanTablePath,
    ];
    final process = await Process.start('dvbv5-scan', arguments);
    final stdoutFuture = process.stdout.transform(utf8.decoder).join();
    final stderrFuture = process.stderr.transform(utf8.decoder).join();
    final exitCode = await process.exitCode.timeout(
      const Duration(minutes: 20),
      onTimeout: () {
        process.kill();
        return 124;
      },
    );
    final stdout = await stdoutFuture;
    final stderr = await stderrFuture;
    if (exitCode == 124) {
      throw const ProcessException(
        'dvbv5-scan',
        [],
        'DVB scan timed out after 20 minutes.',
        124,
      );
    }
    if (exitCode != 0) {
      throw ProcessException(
        'dvbv5-scan',
        arguments,
        '$stderr\n$stdout',
        exitCode,
      );
    }
    final configuration = File(outputPath);
    if (!await configuration.exists()) {
      throw StateError('dvbv5-scan did not create its channel file.');
    }
    final contents = await configuration.readAsString();
    final channels = parseChannels(contents);
    if (channels.isEmpty) {
      throw StateError('DVB scan completed but found no TV services.');
    }
    return LinuxDvbScanResult(
      configurationPath: outputPath,
      channels: channels,
    );
  }

  static List<String> parseChannels(String contents) {
    final channels = <String>[];
    for (final line in const LineSplitter().convert(contents)) {
      final trimmed = line.trim();
      if (!trimmed.startsWith('[') || !trimmed.endsWith(']')) continue;
      final name = trimmed.substring(1, trimmed.length - 1).trim();
      if (name.isNotEmpty) channels.add(name);
    }
    return channels;
  }
}
