import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/features/playback/models/video_audio_item.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/helpers/iptv_service.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

enum _IptvSourceMode { playlistUrl, playlistFile, xtream }

class IptvDialog extends StatefulWidget {
  const IptvDialog({super.key});

  static Future<void> show(BuildContext context) => showDialog<void>(
        context: context,
        builder: (_) => const IptvDialog(),
      );

  @override
  State<IptvDialog> createState() => _IptvDialogState();
}

class _IptvDialogState extends State<IptvDialog> {
  final _sourceController = TextEditingController();
  final _serverController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _epgController = TextEditingController();
  _IptvSourceMode _mode = _IptvSourceMode.playlistUrl;
  List<IptvChannel> _channels = [];
  Map<String, List<IptvProgram>> _guide = {};
  bool _loading = false;
  String _group = '';

  @override
  void dispose() {
    _sourceController.dispose();
    _serverController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _epgController.dispose();
    super.dispose();
  }

  Future<void> _pickPlaylist() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['m3u', 'm3u8'],
    );
    final filePath = result?.files.single.path;
    if (filePath != null) _sourceController.text = filePath;
  }

  Future<void> _pickEpg() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xml', 'xmltv'],
    );
    final filePath = result?.files.single.path;
    if (filePath != null) _epgController.text = filePath;
  }

  Future<void> _loadChannels() async {
    if ((_mode == _IptvSourceMode.xtream &&
            (_serverController.text.trim().isEmpty ||
                _usernameController.text.trim().isEmpty ||
                _passwordController.text.isEmpty)) ||
        (_mode != _IptvSourceMode.xtream &&
            _sourceController.text.trim().isEmpty)) {
      RpSnackbar.warning(message: LocaleKeys.iptvSourceRequired.tr);
      return;
    }
    setState(() {
      _loading = true;
      _channels = [];
      _guide = {};
      _group = '';
    });
    try {
      final channels = switch (_mode) {
        _IptvSourceMode.playlistUrl ||
        _IptvSourceMode.playlistFile =>
          await IptvService.loadM3u(_sourceController.text.trim()),
        _IptvSourceMode.xtream => await IptvService.loadXtream(
            server: _serverController.text.trim(),
            username: _usernameController.text.trim(),
            password: _passwordController.text,
          ),
      };
      Map<String, List<IptvProgram>> guide = {};
      if (_epgController.text.trim().isNotEmpty) {
        try {
          guide = await IptvService.loadXmlTv(_epgController.text.trim());
        } catch (error) {
          RpSnackbar.warning(
            message: LocaleKeys.iptvLoadFailed.tr,
          );
        }
      }
      if (!mounted) return;
      setState(() {
        _channels = channels;
        _guide = guide;
      });
      if (channels.isEmpty) {
        RpSnackbar.warning(message: LocaleKeys.iptvNoChannels.tr);
      }
    } catch (error) {
      if (mounted) {
        RpSnackbar.error(
          message: LocaleKeys.iptvLoadFailed.tr,
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _playChannel(IptvChannel channel) async {
    try {
      final streamSegments =
          Uri.tryParse(channel.url)?.pathSegments ?? const <String>[];
      final extension = streamSegments.isEmpty ? null : streamSegments.last;
      final safeLocation =
          'iptv://channel/${Uri.encodeComponent(channel.id)}.${_safeExtension(extension)}';
      await VideoAndControlController.to.loadVideoFromUrl(
        VideoOrAudioItem(
          channel.name,
          safeLocation,
          playbackLocation: channel.url,
        ),
      );
      if (mounted) Navigator.pop(context);
    } catch (_) {
      RpSnackbar.error(
        message: LocaleKeys.iptvPlaybackFailed.tr,
      );
    }
  }

  String _safeExtension(String? value) {
    if (value == null) return 'ts';
    final extension = value.split('.').last.toLowerCase();
    return RegExp(r'^[a-z0-9]{1,8}$').hasMatch(extension) ? extension : 'ts';
  }

  List<IptvChannel> get _visibleChannels => _channels
      .where((channel) => _group.isEmpty || channel.group == _group)
      .toList();

  @override
  Widget build(BuildContext context) => AlertDialog(
        backgroundColor: RpColors.gray_900,
        title: Text(
          LocaleKeys.iptvTitle.tr,
          style: const TextStyle(color: RpColors.white),
        ),
        content: SizedBox(
          width: 720,
          height: 560,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RadioGroup<_IptvSourceMode>(
                groupValue: _mode,
                onChanged: (mode) {
                  if (mode != null) setState(() => _mode = mode);
                },
                child: Row(
                  children: [
                    Expanded(
                      child: RadioListTile<_IptvSourceMode>(
                        dense: true,
                        value: _IptvSourceMode.playlistUrl,
                        title: Text(LocaleKeys.iptvM3uUrl.tr),
                      ),
                    ),
                    Expanded(
                      child: RadioListTile<_IptvSourceMode>(
                        dense: true,
                        value: _IptvSourceMode.playlistFile,
                        title: Text(LocaleKeys.iptvPlaylistFile.tr),
                      ),
                    ),
                    Expanded(
                      child: RadioListTile<_IptvSourceMode>(
                        dense: true,
                        value: _IptvSourceMode.xtream,
                        title: Text(LocaleKeys.iptvXtream.tr),
                      ),
                    ),
                  ],
                ),
              ),
              if (_mode == _IptvSourceMode.xtream) ...[
                TextField(
                  controller: _serverController,
                  decoration: InputDecoration(
                    labelText: LocaleKeys.iptvServer.tr,
                    hintText: 'https://provider.example',
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _usernameController,
                        decoration: InputDecoration(
                          labelText: LocaleKeys.iptvUsername.tr,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: LocaleKeys.iptvPassword.tr,
                        ),
                      ),
                    ),
                  ],
                ),
              ] else
                TextField(
                  controller: _sourceController,
                  decoration: InputDecoration(
                    labelText: _mode == _IptvSourceMode.playlistFile
                        ? LocaleKeys.iptvPlaylistFile.tr
                        : LocaleKeys.iptvM3uUrl.tr,
                    suffixIcon: _mode == _IptvSourceMode.playlistFile
                        ? IconButton(
                            onPressed: _pickPlaylist,
                            icon: const Icon(Icons.folder_open),
                          )
                        : null,
                  ),
                ),
              TextField(
                controller: _epgController,
                decoration: InputDecoration(
                  labelText: LocaleKeys.iptvEpg.tr,
                  suffixIcon: IconButton(
                    onPressed: _pickEpg,
                    icon: const Icon(Icons.folder_open),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: _loading ? null : _loadChannels,
                  child: Text(LocaleKeys.iptvLoad.tr),
                ),
              ),
              if (_loading) ...[
                const LinearProgressIndicator(),
                const SizedBox(height: 8),
                Text(
                  LocaleKeys.iptvLoading.tr,
                  style: const TextStyle(color: RpColors.white_300),
                ),
              ],
              if (_channels.isNotEmpty) ...[
                DropdownButton<String>(
                  value: _group.isEmpty ||
                          _channels.any((channel) => channel.group == _group)
                      ? _group
                      : '',
                  isExpanded: true,
                  dropdownColor: RpColors.gray_800,
                  items: [
                    DropdownMenuItem(
                      value: '',
                      child: Text(LocaleKeys.iptvTitle.tr),
                    ),
                    for (final group
                        in _channels
                            .map((channel) => channel.group)
                            .where((group) => group.isNotEmpty)
                            .toSet()
                            .toList()
                          ..sort())
                      DropdownMenuItem(value: group, child: Text(group)),
                  ],
                  onChanged: (group) => setState(() => _group = group ?? ''),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: _visibleChannels.length,
                    itemBuilder: (context, index) {
                      final channel = _visibleChannels[index];
                      final programs = IptvService.currentAndNext(
                        _guide[channel.epgId] ?? _guide[channel.id] ?? const [],
                        DateTime.now().toUtc(),
                      );
                      return ListTile(
                        leading: const Icon(Icons.live_tv),
                        title: Text(channel.name),
                        subtitle: Text([
                          if (channel.group.isNotEmpty) channel.group,
                          if (programs.isNotEmpty)
                            LocaleKeys.iptvNow.trParams({
                              'title': programs.first.title,
                            }),
                          if (programs.length > 1)
                            LocaleKeys.iptvNext.trParams({
                              'title': programs[1].title,
                            }),
                        ].join(' • ')),
                        onTap: () => _playChannel(channel),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(LocaleKeys.cancel.tr),
          ),
        ],
      );
}
