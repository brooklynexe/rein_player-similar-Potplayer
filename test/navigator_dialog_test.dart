import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/player_frame/views/navigator_dialog.dart';
import 'package:rein_player/utils/localization/app_translations.dart';

void main() {
  late Directory directory;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('rein-navigator-test-');
    await Directory('${directory.path}/sample-folder').create();
    await File('${directory.path}/sample-video.mp4').writeAsBytes([]);
    await File('${directory.path}/notes.txt').writeAsString('not media');
  });

  tearDown(() async {
    await directory.delete(recursive: true);
  });

  testWidgets('lists media and folders, filters unsupported files', (
    tester,
  ) async {
    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslations(),
        locale: const Locale('id'),
        fallbackLocale: const Locale('en', 'US'),
        home: NavigatorDialog(
          initialDirectory: directory.path,
          directoryLoader: (path) async =>
              Directory(path).listSync(followLinks: false),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Penjelajah File'), findsNWidgets(2));
    expect(find.text('Cari file dan folder'), findsOneWidget);
    expect(find.text('sample-folder'), findsOneWidget);
    expect(find.text('sample-video.mp4'), findsOneWidget);
    expect(find.text('notes.txt'), findsNothing);

    await tester.enterText(find.byType(TextField).last, 'sample-video');
    await tester.pump();
    expect(find.text('sample-video.mp4'), findsOneWidget);
    expect(find.text('sample-folder'), findsNothing);
  });
}
