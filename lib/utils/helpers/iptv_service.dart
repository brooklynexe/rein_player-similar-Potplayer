import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:xml/xml.dart';

class IptvChannel {
  const IptvChannel({
    required this.id,
    required this.name,
    required this.url,
    this.group = '',
    this.epgId = '',
  });

  final String id;
  final String name;
  final String url;
  final String group;
  final String epgId;
}

class IptvProgram {
  const IptvProgram({
    required this.title,
    required this.start,
    required this.stop,
  });

  final String title;
  final DateTime start;
  final DateTime stop;
}

class IptvService {
  IptvService._();

  static const _maxSourceBytes = 32 * 1024 * 1024;
  static const _supportedStreamSchemes = {
    'http',
    'https',
    'rtsp',
    'rtsps',
    'rtmp',
    'rtmps',
    'udp',
  };

  static Future<List<IptvChannel>> loadM3u(String source) async {
    if (source.trim().isEmpty) {
      throw const FormatException('Choose an IPTV playlist source.');
    }
    final contents = await _readSource(source);
    final lines =
        const LineSplitter().convert(contents.replaceFirst('\uFEFF', ''));
    final channels = <IptvChannel>[];
    final seenUrls = <String>{};
    String? pendingInfo;
    for (final rawLine in lines) {
      final line = rawLine.trim();
      if (line.isEmpty) continue;
      if (line.startsWith('#EXTINF:')) {
        pendingInfo = line;
        continue;
      }
      if (line.startsWith('#')) continue;
      final resolved = _resolveStreamUrl(line, source);
      if (resolved == null || !seenUrls.add(resolved)) {
        pendingInfo = null;
        continue;
      }
      final attributes = _parseAttributes(pendingInfo ?? '');
      final title = _extractExtinfTitle(pendingInfo ?? '');
      channels.add(
        IptvChannel(
          id: 'm3u-${channels.length + 1}',
          name: title.isNotEmpty
              ? title
              : attributes['tvg-name'] ?? _fallbackName(resolved),
          url: resolved,
          group: attributes['group-title'] ?? '',
          epgId: attributes['tvg-id'] ?? '',
        ),
      );
      pendingInfo = null;
      if (channels.length >= 10000) break;
    }
    return channels;
  }

  static Future<List<IptvChannel>> loadXtream({
    required String server,
    required String username,
    required String password,
  }) async {
    final base = _parseHttpUri(server);
    if (username.trim().isEmpty || password.isEmpty) {
      throw const FormatException('Xtream username and password are required.');
    }
    final apiUri = base.replace(
      path: '${base.path.replaceFirst(RegExp(r'/+$'), '')}/player_api.php',
      queryParameters: {
        'username': username,
        'password': password,
        'action': 'get_live_streams',
      },
    );
    final channelsData = jsonDecode(await _fetchText(apiUri));
    if (channelsData is! List) {
      throw const FormatException('Xtream returned an invalid channel list.');
    }

    final categoriesUri = base.replace(
      path: '${base.path.replaceFirst(RegExp(r'/+$'), '')}/player_api.php',
      queryParameters: {
        'username': username,
        'password': password,
        'action': 'get_live_categories',
      },
    );
    final categoriesData = jsonDecode(await _fetchText(categoriesUri));
    final categories = <String, String>{};
    if (categoriesData is List) {
      for (final category in categoriesData.whereType<Map>()) {
        final id = category['category_id']?.toString();
        final name = category['category_name']?.toString();
        if (id != null && name != null) categories[id] = name;
      }
    }

    final channels = <IptvChannel>[];
    for (final entry in channelsData.whereType<Map>()) {
      final streamId = int.tryParse(entry['stream_id']?.toString() ?? '');
      if (streamId == null) continue;
      final extension = _safeExtension(
        entry['container_extension']?.toString() ?? 'ts',
      );
      final streamUri = base.replace(
        pathSegments: [
          ...base.pathSegments.where((segment) => segment.isNotEmpty),
          'live',
          username,
          password,
          '$streamId.$extension',
        ],
        query: null,
        fragment: null,
      );
      final name = entry['name']?.toString().trim();
      final categoryId = entry['category_id']?.toString() ?? '';
      channels.add(
        IptvChannel(
          id: entry['epg_channel_id']?.toString().isNotEmpty == true
              ? entry['epg_channel_id'].toString()
              : 'xtream-$streamId',
          name: name == null || name.isEmpty ? 'Channel $streamId' : name,
          url: streamUri.toString(),
          group: categories[categoryId] ?? '',
          epgId: entry['epg_channel_id']?.toString() ?? '',
        ),
      );
      if (channels.length >= 10000) break;
    }
    return channels;
  }

  static Future<Map<String, List<IptvProgram>>> loadXmlTv(
    String source,
  ) async {
    if (source.trim().isEmpty) return {};
    final document = XmlDocument.parse(await _readSource(source));
    final guide = <String, List<IptvProgram>>{};
    for (final element in document.findAllElements('programme')) {
      final channel = element.getAttribute('channel')?.trim();
      final startText = element.getAttribute('start');
      final stopText = element.getAttribute('stop');
      final titleElements = element.findElements('title');
      final title =
          titleElements.isEmpty ? null : titleElements.first.innerText.trim();
      if (channel == null ||
          channel.isEmpty ||
          startText == null ||
          stopText == null ||
          title == null ||
          title.isEmpty) {
        continue;
      }
      final start = _parseXmlTvDate(startText);
      final stop = _parseXmlTvDate(stopText);
      if (start == null || stop == null || stop.isBefore(start)) continue;
      guide.putIfAbsent(channel, () => []).add(
            IptvProgram(title: title, start: start, stop: stop),
          );
    }
    for (final programs in guide.values) {
      programs.sort((left, right) => left.start.compareTo(right.start));
    }
    return guide;
  }

  static List<IptvProgram> currentAndNext(
    List<IptvProgram> programs,
    DateTime now,
  ) {
    final currentIndex = programs.indexWhere(
      (program) => !now.isBefore(program.start) && now.isBefore(program.stop),
    );
    if (currentIndex >= 0) {
      return [
        programs[currentIndex],
        if (currentIndex + 1 < programs.length) programs[currentIndex + 1],
      ];
    }
    final nextIndex =
        programs.indexWhere((program) => program.start.isAfter(now));
    return nextIndex < 0 ? [] : [programs[nextIndex]];
  }

  static String? _resolveStreamUrl(String value, String source) {
    final parsed = Uri.tryParse(value);
    final sourceUri = Uri.tryParse(source);
    final resolved = parsed?.hasScheme == true
        ? parsed
        : sourceUri?.scheme == 'http' || sourceUri?.scheme == 'https'
            ? sourceUri!.resolveUri(parsed ?? Uri(path: value))
            : null;
    if (resolved == null ||
        !_supportedStreamSchemes.contains(resolved.scheme.toLowerCase()) ||
        resolved.host.isEmpty) {
      return null;
    }
    return resolved.toString();
  }

  static Map<String, String> _parseAttributes(String line) {
    final attributes = <String, String>{};
    final pattern = RegExp(r'''([A-Za-z0-9_-]+)="([^"]*)"''');
    for (final match in pattern.allMatches(line)) {
      attributes[match.group(1)!.toLowerCase()] = match.group(2)!;
    }
    return attributes;
  }

  static String _extractExtinfTitle(String line) {
    var quoted = false;
    for (var index = 0; index < line.length; index++) {
      if (line[index] == '"') quoted = !quoted;
      if (!quoted && line[index] == ',') {
        return line.substring(index + 1).trim();
      }
    }
    return '';
  }

  static String _fallbackName(String location) {
    final uri = Uri.parse(location);
    final segment = uri.pathSegments.isEmpty ? '' : uri.pathSegments.last;
    return segment.isEmpty ? location : Uri.decodeComponent(segment);
  }

  static String _safeExtension(String value) {
    final normalized = value.toLowerCase().replaceFirst(RegExp(r'^\.'), '');
    return RegExp(r'^[a-z0-9]{1,8}$').hasMatch(normalized) ? normalized : 'ts';
  }

  static Uri _parseHttpUri(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null ||
        !const {'http', 'https'}.contains(uri.scheme.toLowerCase()) ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment) {
      throw const FormatException(
        'Enter a server URL with an HTTP or HTTPS scheme.',
      );
    }
    return uri;
  }

  static Future<String> _readSource(String source) async {
    final uri = Uri.tryParse(source.trim());
    if (uri != null && const {'http', 'https'}.contains(uri.scheme)) {
      return _fetchText(uri);
    }
    final file = File(source);
    if (!await file.exists()) {
      throw FileSystemException('IPTV source was not found.', source);
    }
    if (await file.length() > _maxSourceBytes) {
      throw const FormatException('IPTV source exceeds the 32 MB limit.');
    }
    return utf8.decode(await file.readAsBytes(), allowMalformed: true);
  }

  static Future<String> _fetchText(Uri uri) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15);
    try {
      final request =
          await client.getUrl(uri).timeout(const Duration(seconds: 20));
      request.followRedirects = true;
      final response = await request.close().timeout(
            const Duration(seconds: 30),
          );
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException(
            'IPTV source returned HTTP ${response.statusCode}.');
      }
      final bytes = BytesBuilder(copy: false);
      var length = 0;
      await for (final chunk in response.timeout(const Duration(seconds: 30))) {
        length += chunk.length;
        if (length > _maxSourceBytes) {
          throw const FormatException('IPTV response exceeds the 32 MB limit.');
        }
        bytes.add(chunk);
      }
      return utf8.decode(bytes.takeBytes(), allowMalformed: true);
    } finally {
      client.close(force: true);
    }
  }

  static DateTime? _parseXmlTvDate(String value) {
    final match = RegExp(
      r'^(\d{4})(\d{2})(\d{2})(\d{2})(\d{2})(\d{2})(?:\s*([+-])(\d{2})(\d{2}))?',
    ).firstMatch(value.trim());
    if (match == null) return null;
    try {
      final local = DateTime.utc(
        int.parse(match.group(1)!),
        int.parse(match.group(2)!),
        int.parse(match.group(3)!),
        int.parse(match.group(4)!),
        int.parse(match.group(5)!),
        int.parse(match.group(6)!),
      );
      final sign = match.group(7) == '-' ? -1 : 1;
      final offsetMinutes = match.group(7) == null
          ? 0
          : sign *
              (int.parse(match.group(8)!) * 60 + int.parse(match.group(9)!));
      return local.subtract(Duration(minutes: offsetMinutes));
    } on FormatException {
      return null;
    }
  }
}
