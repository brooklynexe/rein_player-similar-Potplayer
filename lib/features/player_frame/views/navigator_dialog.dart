import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as path;
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/playback/controller/controls_controller.dart';
import 'package:rein_player/features/playlist/controller/album_content_controller.dart';
import 'package:rein_player/features/playlist/controller/album_controller.dart';
import 'package:rein_player/features/playlist/models/album.dart';
import 'package:rein_player/features/playlist/models/playlist_item.dart';
import 'package:rein_player/features/settings/views/menu/menu_item.dart';
import 'package:rein_player/features/settings/views/menu/menu_items.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/helpers/media_helper.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

enum _NavigatorSection {
  file(LocaleKeys.navigatorFile, Icons.folder_open),
  album(LocaleKeys.navigatorAlbum, Icons.video_library),
  url(LocaleKeys.navigatorUrl, Icons.language),
  menu(LocaleKeys.navigatorMenu, Icons.menu_book);

  const _NavigatorSection(this.localeKey, this.icon);

  final String localeKey;
  final IconData icon;
}

class NavigatorDialog extends StatefulWidget {
  const NavigatorDialog({
    super.key,
    this.initialDirectory,
    this.directoryLoader,
  });

  final String? initialDirectory;
  final Future<List<FileSystemEntity>> Function(String path)? directoryLoader;

  @override
  State<NavigatorDialog> createState() => _NavigatorDialogState();
}

class _NavigatorDialogState extends State<NavigatorDialog> {
  final _searchController = TextEditingController();
  final _pathController = TextEditingController();
  final _urlController = TextEditingController();
  late String _directoryPath;
  late Future<List<FileSystemEntity>> _directoryContents;
  _NavigatorSection _section = _NavigatorSection.file;

  @override
  void initState() {
    super.initState();
    _directoryPath = widget.initialDirectory ??
        (Platform.environment['HOME']?.trim().isNotEmpty == true
            ? Platform.environment['HOME']!
            : Directory.current.path);
    _pathController.text = _directoryPath;
    _directoryContents = _loadDirectory(_directoryPath);
  }

  Future<List<FileSystemEntity>> _loadDirectory(String directoryPath) async {
    final loadedEntities = widget.directoryLoader == null
        ? await Directory(directoryPath).list(followLinks: false).toList()
        : await widget.directoryLoader!(directoryPath);
    final entities = loadedEntities
        .where((entity) =>
            entity is Directory ||
            (entity is File && RpMediaHelper.isMediaFile(entity.path)))
        .toList();
    entities.sort((first, second) {
      if ((first is Directory) != (second is Directory)) {
        return first is Directory ? -1 : 1;
      }
      return path
          .basename(first.path)
          .toLowerCase()
          .compareTo(path.basename(second.path).toLowerCase());
    });
    return entities;
  }

  void _navigateTo(String directoryPath) {
    final trimmedPath = directoryPath.trim();
    if (trimmedPath.isEmpty) return;
    setState(() {
      _directoryPath = path.normalize(trimmedPath);
      _pathController.text = _directoryPath;
      _directoryContents = _loadDirectory(_directoryPath);
    });
  }

  Future<void> _openFile(FileSystemEntity entity) async {
    if (entity is Directory) {
      _navigateTo(entity.path);
      return;
    }
    if (entity is! File) return;

    try {
      await ControlsController.to.openFilePath(entity.path);
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.navigatorCouldNotOpenFile.trParams({
          'file': path.basename(entity.path),
          'error': error.toString(),
        }),
      );
    }
  }

  Future<void> _addDirectoryFiles(List<FileSystemEntity> entities) async {
    final files = entities.whereType<File>().toList();
    if (files.isEmpty) {
      RpSnackbar.info(message: LocaleKeys.navigatorNoMediaInFolder.tr);
      return;
    }
    AlbumContentController.to.addItemsToPlaylistContent(
      files
          .map(
            (file) => PlaylistItem(
              name: path.basename(file.path),
              location: file.path,
              isDirectory: false,
              type: RpMediaHelper.getPlaylistItemType(file.path),
            ),
          )
          .toList(),
    );
    RpSnackbar.success(
      message: LocaleKeys.navigatorAddedFilesToPlaylist
          .trParams({'count': files.length.toString()}),
    );
  }

  Future<void> _openUrlNavigatorEntry(Album album) async {
    final albums = AlbumController.to.albums;
    final index = albums.indexWhere((candidate) => candidate.id == album.id);
    if (index < 0) return;
    await AlbumController.to.updateSelectedAlbumIndex(index);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _openEnteredUrl() async {
    try {
      await ControlsController.to.openUrl(_urlController.text.trim());
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.navigatorCouldNotOpenUrl
            .trParams({'error': error.toString()}),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _pathController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    return Dialog(
      backgroundColor: RpColors.gray_900,
      child: SizedBox(
        width: (screenSize.width - 40).clamp(280.0, 1100.0),
        height: (screenSize.height - 60).clamp(300.0, 720.0),
        child: Column(
          children: [
            _buildTitleBar(),
            Expanded(
              child: Row(
                children: [
                  SizedBox(width: 235, child: _buildSectionList()),
                  const VerticalDivider(width: 1, color: RpColors.black_600),
                  Expanded(child: _buildSelectedSection()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitleBar() {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: const BoxDecoration(
        color: RpColors.gray_800,
        border: Border(bottom: BorderSide(color: RpColors.black_600)),
      ),
      child: Row(
        children: [
          Text(
            _section.localeKey.tr,
            style: const TextStyle(
              color: RpColors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          IconButton(
            tooltip: 'Close',
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close, color: RpColors.white_300, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionList() {
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      children: [
        for (final section in _NavigatorSection.values)
          ListTile(
            selected: _section == section,
            selectedTileColor: RpColors.black_600,
            leading: Icon(section.icon, color: RpColors.white_300),
            title: Text(
              section.localeKey.tr,
              style: const TextStyle(color: RpColors.white),
            ),
            onTap: () => setState(() => _section = section),
          ),
      ],
    );
  }

  Widget _buildSelectedSection() {
    return switch (_section) {
      _NavigatorSection.file => _buildFileNavigator(),
      _NavigatorSection.album => _buildAlbumNavigator(),
      _NavigatorSection.url => _buildUrlNavigator(),
      _NavigatorSection.menu => _buildMenuNavigator(),
    };
  }

  Widget _buildFileNavigator() {
    final home = Platform.environment['HOME']?.trim().isNotEmpty == true
        ? Platform.environment['HOME']!
        : Directory.current.path;
    final quickLocations = <String, String>{
      LocaleKeys.navigatorHome.tr: home,
      LocaleKeys.navigatorDesktop.tr: path.join(home, 'Desktop'),
      LocaleKeys.navigatorDownloads.tr: path.join(home, 'Downloads'),
      LocaleKeys.navigatorVideos.tr: path.join(home, 'Videos'),
      LocaleKeys.navigatorMusic.tr: path.join(home, 'Music'),
    };

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: Wrap(
            spacing: 4,
            children: [
              for (final entry in quickLocations.entries)
                if (Directory(entry.value).existsSync())
                  TextButton(
                    onPressed: () => _navigateTo(entry.value),
                    child: Text(entry.key),
                  ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Row(
            children: [
              IconButton(
                tooltip: LocaleKeys.navigatorParentFolder.tr,
                onPressed: () {
                  final parent = path.dirname(_directoryPath);
                  if (parent != _directoryPath) _navigateTo(parent);
                },
                icon: const Icon(Icons.arrow_upward),
              ),
              Expanded(
                child: TextField(
                  controller: _pathController,
                  style: const TextStyle(color: RpColors.white),
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: LocaleKeys.navigatorLocation.tr,
                    border: const OutlineInputBorder(),
                  ),
                  onSubmitted: _navigateTo,
                ),
              ),
              IconButton(
                tooltip: LocaleKeys.navigatorGoToLocation.tr,
                onPressed: () => _navigateTo(_pathController.text),
                icon: const Icon(Icons.arrow_forward),
              ),
              IconButton(
                tooltip: LocaleKeys.navigatorAddSupportedFiles.tr,
                onPressed: () async {
                  final entities = await _directoryContents;
                  if (mounted) await _addDirectoryFiles(entities);
                },
                icon: const Icon(Icons.playlist_add),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
          child: TextField(
            controller: _searchController,
            style: const TextStyle(color: RpColors.white),
            decoration: InputDecoration(
              isDense: true,
              hintText: LocaleKeys.navigatorSearchFilesFolders.tr,
              prefixIcon: const Icon(Icons.search),
              border: const OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        Expanded(
          child: FutureBuilder<List<FileSystemEntity>>(
            future: _directoryContents,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      LocaleKeys.navigatorCouldNotList.trParams({
                        'path': _directoryPath,
                        'error': snapshot.error.toString(),
                      }),
                      style: const TextStyle(color: RpColors.white_300),
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }
              final query = _searchController.text.trim().toLowerCase();
              final entities = (snapshot.data ?? const <FileSystemEntity>[])
                  .where((entity) =>
                      path.basename(entity.path).toLowerCase().contains(query))
                  .toList();
              if (entities.isEmpty) {
                return Center(
                  child: Text(
                    LocaleKeys.navigatorNoSupportedItems.tr,
                    style: const TextStyle(color: RpColors.white_300),
                  ),
                );
              }
              return ListView.builder(
                itemCount: entities.length,
                itemBuilder: (context, index) {
                  final entity = entities[index];
                  final isDirectory = entity is Directory;
                  return ListTile(
                    dense: true,
                    leading: Icon(
                      isDirectory ? Icons.folder : Icons.play_circle_outline,
                      color: isDirectory ? Colors.amber : RpColors.white_300,
                    ),
                    title: Text(
                      path.basename(entity.path),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: RpColors.white),
                    ),
                    subtitle: isDirectory
                        ? null
                        : Text(
                            path.extension(entity.path).toUpperCase(),
                            style: const TextStyle(color: RpColors.white_300),
                          ),
                    onTap: () => _openFile(entity),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAlbumNavigator() {
    return Obx(() {
      final albums = AlbumController.to.albums;
      final content = AlbumContentController.to.currentContent;
      return Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: albums.length,
              itemBuilder: (context, index) {
                final album = albums[index];
                return ListTile(
                  dense: true,
                  selected:
                      AlbumController.to.selectedAlbumIndex.value == index,
                  leading: const Icon(Icons.folder, color: Colors.amber),
                  title: Text(
                    album.name,
                    style: const TextStyle(color: RpColors.white),
                  ),
                  subtitle: Text(
                    album.location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: RpColors.white_300),
                  ),
                  onTap: () =>
                      AlbumController.to.updateSelectedAlbumIndex(index),
                );
              },
            ),
          ),
          const Divider(height: 1, color: RpColors.black_600),
          Expanded(
            child: content.isEmpty
                ? Center(
                    child: Text(
                      LocaleKeys.navigatorNoAlbumItems.tr,
                      style: const TextStyle(color: RpColors.white_300),
                    ),
                  )
                : ListView.builder(
                    itemCount: content.length,
                    itemBuilder: (context, index) {
                      final item = content[index];
                      return ListTile(
                        dense: true,
                        leading: Icon(
                          item.isDirectory
                              ? Icons.folder
                              : Icons.play_circle_outline,
                          color: item.isDirectory
                              ? Colors.amber
                              : RpColors.white_300,
                        ),
                        title: Text(
                          item.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: RpColors.white),
                        ),
                        onTap: () =>
                            AlbumContentController.to.handleItemOnTap(item),
                      );
                    },
                  ),
          ),
        ],
      );
    });
  }

  Widget _buildUrlNavigator() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _urlController,
                  keyboardType: TextInputType.url,
                  style: const TextStyle(color: RpColors.white),
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: LocaleKeys.navigatorMediaUrl.tr,
                    hintText: 'https://example.com/video.mp4',
                    border: const OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => _openEnteredUrl(),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _openEnteredUrl,
                child: Text(LocaleKeys.navigatorOpen.tr),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: RpColors.black_600),
        Expanded(
          child: Obx(() {
            final albums = AlbumController.to.albums
                .where((album) =>
                    album.type == AlbumType.remoteFileNavigator ||
                    album.type == AlbumType.externalPlaylist)
                .toList();
            if (albums.isEmpty) {
              return Center(
                child: Text(
                  LocaleKeys.navigatorNoSavedNavigators.tr,
                  style: const TextStyle(color: RpColors.white_300),
                ),
              );
            }
            return ListView.builder(
              itemCount: albums.length,
              itemBuilder: (context, index) {
                final album = albums[index];
                return ListTile(
                  leading:
                      const Icon(Icons.language, color: RpColors.white_300),
                  title: Text(
                    album.name,
                    style: const TextStyle(color: RpColors.white),
                  ),
                  subtitle: Text(
                    album.remoteHost.isNotEmpty
                        ? '${album.remoteProtocol}://${album.remoteHost}'
                        : album.externalSource,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: RpColors.white_300),
                  ),
                  onTap: () => _openUrlNavigatorEntry(album),
                );
              },
            );
          }),
        ),
      ],
    );
  }

  Widget _buildMenuNavigator() {
    final menuItems = defaultMenuData
        .where((item) => item.text != LocaleKeys.menuNavigate.tr)
        .toList();
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        for (final item in menuItems) _buildMenuEntry(item),
      ],
    );
  }

  Widget _buildMenuEntry(RpMenuItem item) {
    if (item.hasSubMenu) {
      return ExpansionTile(
        leading: item.icon == null ? null : Icon(item.icon),
        title: Text(item.text, style: const TextStyle(color: RpColors.white)),
        children: [
          for (final child in item.subMenuItems!) _buildMenuEntry(child),
        ],
      );
    }
    return ListTile(
      dense: true,
      leading: item.icon == null ? null : Icon(item.icon),
      title: Text(item.text, style: const TextStyle(color: RpColors.white)),
      enabled: item.enabled,
      onTap: item.enabled
          ? () {
              final action = item.onTap;
              Navigator.of(context).pop();
              action?.call();
            }
          : null,
    );
  }
}
