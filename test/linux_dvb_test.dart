import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/utils/helpers/linux_dvb.dart';

void main() {
  test('DVBv5 channel groups are parsed in file order', () {
    expect(
      LinuxDvbScanner.parseChannels(
        '# generated\n'
        '[News One]\nFREQUENCY = 506000000\n\n'
        '[Culture]\nSERVICE_ID = 2\n',
      ),
      ['News One', 'Culture'],
    );
  });

  test('empty DVBv5 channel sections are ignored', () {
    expect(
      LinuxDvbScanner.parseChannels('[  ]\n[News One]\n'),
      ['News One'],
    );
  });
}
