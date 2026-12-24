class RpSubtitleCombiner {
  RpSubtitleCombiner._();

  static String combine(List<String> subtitleFiles) {
    final cues = <_SubtitleCue>[];
    for (final contents in subtitleFiles) {
      for (final block in contents.replaceAll('\r\n', '\n').split(
            RegExp(r'\n\s*\n'),
          )) {
        final lines =
            block.split('\n').map((line) => line.trimRight()).toList();
        final timingIndex = lines.indexWhere((line) => line.contains('-->'));
        if (timingIndex < 0 || timingIndex + 1 >= lines.length) continue;

        final timing = lines[timingIndex].split('-->');
        if (timing.length != 2) continue;
        final start = _parseTimestamp(timing[0].trim());
        final end =
            _parseTimestamp(timing[1].trim().split(RegExp(r'\s+')).first);
        final text = lines.skip(timingIndex + 1).join('\n').trim();
        if (start == null || end == null || end < start || text.isEmpty) {
          continue;
        }
        cues.add(_SubtitleCue(start, end, text));
      }
    }

    if (cues.isEmpty) {
      throw const FormatException(
          'No valid SRT or WebVTT subtitle cues found.');
    }
    cues.sort((left, right) {
      final byStart = left.start.compareTo(right.start);
      return byStart == 0 ? left.end.compareTo(right.end) : byStart;
    });

    return cues.indexed.map((entry) {
      final (index, cue) = entry;
      return '${index + 1}\n'
          '${_formatTimestamp(cue.start)} --> ${_formatTimestamp(cue.end)}\n'
          '${cue.text}';
    }).join('\n\n');
  }

  static int? _parseTimestamp(String value) {
    final match = RegExp(
      r'^(?:(\d+):)?(\d{2}):(\d{2})[,.](\d{1,3})$',
    ).firstMatch(value);
    if (match == null) return null;
    final hours = int.tryParse(match[1] ?? '0');
    final minutes = int.tryParse(match[2]!);
    final seconds = int.tryParse(match[3]!);
    final milliseconds = int.tryParse(match[4]!.padRight(3, '0'));
    if (hours == null ||
        minutes == null ||
        seconds == null ||
        milliseconds == null ||
        minutes > 59 ||
        seconds > 59) {
      return null;
    }
    return (((hours * 60) + minutes) * 60 + seconds) * 1000 + milliseconds;
  }

  static String _formatTimestamp(int milliseconds) {
    final hours = milliseconds ~/ 3600000;
    final minutes = (milliseconds ~/ 60000) % 60;
    final seconds = (milliseconds ~/ 1000) % 60;
    final fraction = milliseconds % 1000;
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return '${twoDigits(hours)}:${twoDigits(minutes)}:'
        '${twoDigits(seconds)},${fraction.toString().padLeft(3, '0')}';
  }
}

class _SubtitleCue {
  const _SubtitleCue(this.start, this.end, this.text);

  final int start;
  final int end;
  final String text;
}
