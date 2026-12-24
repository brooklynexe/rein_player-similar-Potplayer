import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/utils/helpers/iptv_service.dart';

void main() {
  test('M3U extended entries provide IPTV titles, groups, and EPG IDs',
      () async {
    final directory = await Directory.systemTemp.createTemp('iptv-test-');
    addTearDown(() => directory.delete(recursive: true));
    final playlist = File('${directory.path}/channels.m3u8');
    await playlist.writeAsString(
      '#EXTM3U\n'
      '#EXTINF:-1 tvg-id="news.us" tvg-name="News" group-title="News",News HD\n'
      'https://stream.example/live/news.m3u8?token=private-value\n'
      '#EXTINF:-1 group-title="Movies",Movie Channel\n'
      'https://stream.example/live/movies.ts\n',
    );

    final channels = await IptvService.loadM3u(playlist.path);

    expect(channels, hasLength(2));
    expect(channels.first.name, 'News HD');
    expect(channels.first.group, 'News');
    expect(channels.first.epgId, 'news.us');
    expect(channels.first.id, 'm3u-1');
    expect(channels.first.id, isNot(contains('private-value')));
    expect(channels.last.url, 'https://stream.example/live/movies.ts');
  });

  test('Xtream channel responses include live URLs and category names',
      () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) async {
      final response =
          request.uri.queryParameters['action'] == 'get_live_categories'
              ? '[{"category_id":"4","category_name":"News"}]'
              : '[{"stream_id":23,"name":"News One","category_id":"4",'
                  '"epg_channel_id":"news.one","container_extension":"m3u8"}]';
      request.response
        ..statusCode = HttpStatus.ok
        ..write(response);
      await request.response.close();
    });

    final channels = await IptvService.loadXtream(
      server: 'http://${server.address.address}:${server.port}',
      username: 'test-user',
      password: 'test-password',
    );

    expect(channels, hasLength(1));
    expect(channels.single.name, 'News One');
    expect(channels.single.group, 'News');
    expect(channels.single.epgId, 'news.one');
    expect(
      channels.single.url,
      contains('/live/test-user/test-password/23.m3u8'),
    );
  });

  test('XMLTV returns current and next programs using UTC offsets', () async {
    final directory = await Directory.systemTemp.createTemp('iptv-epg-test-');
    addTearDown(() => directory.delete(recursive: true));
    final guideFile = File('${directory.path}/guide.xml');
    await guideFile.writeAsString(
      '<tv>'
      '<programme channel="news.us" start="20261224070000 +0000" '
      'stop="20261224080000 +0000"><title>Morning news</title></programme>'
      '<programme channel="news.us" start="20261224080000 +0000" '
      'stop="20261224090000 +0000"><title>Daily report</title></programme>'
      '</tv>',
    );
    final guide = await IptvService.loadXmlTv(guideFile.path);
    final programs = IptvService.currentAndNext(
      guide['news.us']!,
      DateTime.utc(2026, 12, 24, 7, 30),
    );

    expect(programs.map((program) => program.title), [
      'Morning news',
      'Daily report',
    ]);
  });
}
