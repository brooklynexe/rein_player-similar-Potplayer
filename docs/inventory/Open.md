# PotPlayer `Open.pdf` inventory

## Source and scope

The source is [`PotPlayer/Open.pdf`](../../PotPlayer/Open.pdf), an 84-page
screenshot PDF without a searchable text layer. This inventory records visible
Open actions, controls, shortcuts, and screenshot states. A selected item or
checked box is only the state shown in that screenshot, not proof of a
factory-wide default.

## Open menu

The Open submenu is visible on p. 1 and repeated in later screenshots. `>`
indicates a submenu.

| Menu item | Shortcut shown | Linux `.deb` implementation |
|---|---:|---|
| Open File(s)... | Ctrl+O | Opens multiple audio/video and M3U/M3U8/PLS files. Filter submenu provides All supported, Video, Audio, Playlist, and All files. |
| Open URL... | Ctrl+U | Opens a validated URL; recent and file-URL lists, history persistence, clear history, and optional clipboard prefill are implemented. The PDF's subtitle-processing option is not implemented. |
| Open Folder... | F2 | Opens a selected local folder and its first media item; a follow-up option includes subfolders (checked by default). |
| Open FTP/WebDAV/HTTP... | Alt+F12 | Adds and opens a saved remote navigator for FTP, WebDAV, or HTTP(S); credentials are stored in the Linux keyring. |
| Open File/URL(s) from Clipboard | Ctrl+V | Opens the first valid clipboard path/URL and queues further valid lines. |
| Default Open Action > | F12 | Selectable Files, Open URL, Open Folder, and Open File Navigator actions are persisted and invoked by F12. |
| Navigate > | — | Uses the existing Navigator dialog; see [`Navigate.md`](Navigate.md). |
| Open Screen Capture | Ctrl+S | Linux screen capture is implemented; also remains available under Tools. |
| Open Webcam/Other Device | Ctrl+J | Enumerates `/dev/video*`; mpv (V4L2) and VLC (V4L2) URI paths are used. GStreamer does not expose a compatible device URI in this app. |
| Open Analog TV | Ctrl+W | Reuses the Linux V4L2 device picker. Tuner/channel configuration remains external and depends on the tuner driver. |
| Open Digital TV (BDA device) | Ctrl+K | BDA is Windows-specific. There is no DVB channel/adapter UI or verified DVB input in the Linux app. |
| Device Settings... | Alt+D | Linux camera/tuner controls remain with the device driver and system tools; no in-app device configuration UI. |
| Open DVD | Ctrl+D | Opens a selected optical drive with the mpv or VLC backend. Requires the backend's DVD support and system libraries. |
| Open DVD files (*.IFO)... | — | No dedicated IFO navigator; use Open Folder for mounted/extracted media files. |
| Open Blu-ray | Ctrl+Alt+D | Opens a selected optical drive with mpv or VLC when its Blu-ray modules/libraries support the disc. |
| Open Blu-ray files (*.MPLS)... | — | No dedicated MPLS navigator; use Open Folder for mounted/extracted media files. |
| Load Subtitle... | Alt+O | Loads SRT/VTT/ASS/SSA subtitles with the mpv backend. |
| Add Subtitle... | — | Existing subtitle-load action is available in the Subtitles menu. |
| Combine Subtitle... | — | Combines multiple SRT/WebVTT files into one time-sorted SRT track with mpv. ASS/SSA combination is not implemented. |
| Reload Subtitle | Ctrl+Alt+Y | Reloads the last subtitle file loaded in the current app session (mpv backend). |
| Reopen Current/Last Item | Ctrl+Y | Reopens the current media item. |
| Load External Audio... | — | Existing action; available with the mpv backend. |
| Open Drive -D: | — | Windows drive-letter action; not applicable to Linux. |

## Dialogs and visible values

| PDF page(s) | Screen and visible controls | Default/state shown |
|---|---|---|
| 1–2, 4, 7, 9 | Open submenu and its highlighted rows | Shortcuts are displayed beside menu actions. |
| 3 | File picker with locations and file-type filter: All supported files, Video files, Audio files, Playlist files, All files | All five filter choices are available from the Open submenu; All supported files is the initial filter. |
| 5–6 | Open URL dialog: URL entry, Store only entered URLs, Auto paste URL from clipboard, Process subtitles; File URL List and Recent URL List tabs; Open file location | Recent/file URL lists, history toggle, clipboard prefill, clear history, and open-local-file-location action are implemented. Process subtitles remains unsupported. |
| 8 | Folder picker with Include subfolders, Select Folder, and Cancel | A follow-up option offers Include subfolders, checked by default. |
| 10–12 | FTP/WebDAV/HTTP dialog: connection type, host/root path, username/password, port, SSL, FTP access mode, UTF-8/passive/save options, remote file list, Open/Add to Playlist/Delete/Close | FTP and port 21 are shown; the access selector shows Auto. Other checkbox states are not claimed as general defaults. |
| 15–16 | Default Open Action submenu: Files (F12), Open URL, Open Folder, Open File Navigator | Files is highlighted in the captured state. |
| 17 onward | Navigate entries, capture/device/disc actions, and related settings or error screens | Windows drive letters, BDA devices, and Windows-specific device APIs are not Linux defaults. The screenshots do not define corresponding Linux defaults. |
| 84 | Open Drive -D: menu row | Windows-specific drive letter; no Linux equivalent. |

## Linux implementation notes

- The file picker accepts multiple known audio/video files and M3U/M3U8/PLS
  playlists. All five PDF filter categories are selectable.
- Remote Open creates a persistent remote navigator entry so credentials can
  be managed through the existing album/keyring path. It is not a disposable
  one-shot session.
- URL history is stored in app settings only when enabled; URLs containing
  user-info credentials or common query/fragment credential parameters are not
  saved.
  URLs opened directly from clipboard are not added to history. Automatic
  clipboard prefill is optional. A configurable Default Open Action is
  persisted and bound to F12.
- Subtitle combination currently supports SRT and WebVTT only, and is limited
  to the mpv backend.
- V4L2 cameras and tuners use mpv or VLC. Analog channel tuning is external;
  digital DVB channel setup and the PDF's Process subtitles option remain gaps.
- DVD/Blu-ray device URIs use mpv or VLC. GStreamer device/disc URI support is
  not exposed by this app. Extracted IFO/MPLS navigation is not implemented.
- Screen capture reuses the Linux-native capture implementation. No additional
  dependency is introduced for this Open group.
- The `.deb` now depends on `libdvdnav4` (DVD navigation; it pulls the
  distribution's matching `libdvdread` ABI) and `libbluray2` (Blu-ray
  navigation). These are apt packages; no Dart dependency was added. `v4l-utils`
  is suggested for optional analog tuner channel configuration.
- Linux device nodes still require suitable user permissions (commonly the
  `video` group). Disc playback availability depends on the drive, selected
  backend build, and system library support; Windows BDA and drive-letter
  actions have no Linux equivalents.
