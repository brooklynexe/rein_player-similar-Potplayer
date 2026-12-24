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
| Open Remote Storage... | Alt+F12 | Adds a remote navigator for FTP/FTPS, WebDAV, HTTP(S), S3-compatible buckets, or configured rclone remotes. FTP/WebDAV and S3 credentials use the Linux keyring. |
| Open IPTV | — | Loads a local/HTTP(S) M3U/M3U8 playlist or Xtream Codes live-channel list; optional XMLTV EPG shows current and next programs. |
| Open File/URL(s) from Clipboard | Ctrl+V | Opens the first valid clipboard path/URL and queues further valid lines. |
| Default Open Action > | F12 | Selectable Files, Open URL, Open Folder, and Open File Navigator actions are persisted and invoked by F12. |
| Navigate > | — | Uses the existing Navigator dialog; see [`Navigate.md`](Navigate.md). |
| Open Screen Capture | Ctrl+S | Linux screen capture is implemented; also remains available under Tools. |
| Open Webcam/Other Device | Ctrl+J | Enumerates `/dev/video*`, displays the bound Linux driver, and opens V4L2 through mpv, VLC, or GStreamer's `v4l2src` URI handler. |
| Open Analog TV | Ctrl+W | Uses a detected V4L2 tuner; Device Settings exposes supported numeric controls and manual tuner frequency through `v4l2-ctl`. |
| Open Digital TV (DVB) | Ctrl+K | Lists DVB adapter/frontends, scans with a selected `dvbv5-scan` frequency table, and opens a discovered service through GStreamer. |
| Device Settings... | — | Shows the detected Linux driver and adjusts writable V4L2 integer/boolean controls with `v4l2-ctl`; kernel modules are not changed by the app. |
| Open DVD | Ctrl+D | Opens a selected optical drive with mpv or VLC; GStreamer also uses its DVD source when the installed plugin supports it. |
| Open DVD files (*.IFO)... | — | Selects an IFO file, finds its `VIDEO_TS` root, and opens the structure through the chosen backend. |
| Open Blu-ray | Ctrl+Alt+D | Opens a selected optical drive with mpv or VLC when their Blu-ray support is available. GStreamer Blu-ray input is not supported. |
| Open Blu-ray files (*.MPLS)... | — | Selects an MPLS file to locate the containing `BDMV` root; the backend opens its default title, not a guaranteed exact playlist. |
| Open DVD/Blu-ray folder... | — | Detects a `VIDEO_TS` or `BDMV` structure and opens it through the selected backend. |
| Open DVD ISO... / Open Blu-ray ISO... | — | VLC opens the selected `.iso` directly. Other supported backends mount it read-only through UDisks and validate its `VIDEO_TS` or `BDMV` structure. |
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
| 10–12 | Remote storage dialog: connection type, host/root path, username/password, port, SSL, FTP access mode, UTF-8/passive/save options, remote file list, Open/Add to Playlist/Delete/Close | The PDF shows FTP/port 21; Linux adds FTPS, WebDAV/HTTPS, S3-compatible, and rclone remotes. |
| Added for Linux | Open IPTV dialog: M3U/M3U8 URL or file, Xtream Codes server/user/password, optional XMLTV EPG URL/file, channel groups and current/next program | No IPTV-specific default is defined in the PotPlayer screenshot PDF; channel list starts empty until a source is loaded. |
| Added for Linux | Open DVD ISO / Open Blu-ray ISO: `.iso` picker, read-only UDisks mount, disc structure validation | User selects whether the image is DVD or Blu-ray; the selected backend must support that disc type. |
| 15–16 | Default Open Action submenu: Files (F12), Open URL, Open Folder, Open File Navigator | Files is highlighted in the captured state. |
| 17 onward | Navigate entries, capture/device/disc actions, and related settings or error screens | Windows drive letters, BDA devices, and Windows-specific device APIs are not Linux defaults. The screenshots do not define corresponding Linux defaults. |
| 84 | Open Drive -D: menu row | Windows-specific drive letter; no Linux equivalent. |

## Linux implementation notes

- The file picker accepts multiple known audio/video files and M3U/M3U8/PLS
  playlists. All five PDF filter categories are selectable.
- Remote Open creates a persistent remote navigator entry. FTP/FTPS,
  WebDAV, and HTTP(S) use `curl`; passwords are managed through the Linux
  keyring. S3-compatible buckets can be configured directly with an access
  key, secret key, region, and optional endpoint; the secret stays in the
  keyring, while `rclone` performs authenticated listing/download operations.
  Existing `rclone` remotes can also be browsed by configured remote name.
- IPTV supports M3U/M3U8 files and HTTP(S) playlist URLs, Xtream Codes live
  channels, grouping, and optional XMLTV current/next program information.
  Xtream credentials and stream URLs are kept out of URL history and the
  persisted media location; stream playback requires a compatible selected
  backend. Provider-specific catch-up, VOD, and Xtream EPG APIs are not
  included.
- URL history is stored in app settings only when enabled; URLs containing
  user-info credentials or common query/fragment credential parameters are not
  saved.
  URLs opened directly from clipboard are not added to history. Automatic
  clipboard prefill is optional. A configurable Default Open Action is
  persisted and bound to F12.
- Subtitle combination currently supports SRT and WebVTT only, and is limited
  to the mpv backend.
- V4L2 cameras use mpv, VLC, or GStreamer. Linux chooses the kernel driver;
  the app only reports it and adjusts controls exposed by the device through
  `v4l2-ctl`. Analog frequency support depends on tuner/driver capability.
- DVB scanning uses `dvbv5-scan` with a selected installed or user-provided
  frequency table. Supported standards and available services depend on the
  tuner, table, region, permissions, and GStreamer DVB plugin. The app does not
  install or switch kernel modules.
- DVD input can use mpv, VLC, or GStreamer when its DVD source plugin exists.
  Blu-ray uses mpv or VLC; GStreamer has no Blu-ray source in this app.
  Selecting an MPLS file locates the BDMV root, but exact playlist selection
  depends on the backend and is not guaranteed.
- VLC receives DVD/Blu-ray ISO images directly using its `dvd://` or
  `bluray://` source URI; it does not mount them first. Other supported
  backends mount the image read-only through `udisksctl` (from the `udisks2`
  apt package), validate `VIDEO_TS` or `BDMV`, and remove the loop-device
  mapping on Stop, source change, or shutdown. UDisks/polkit authorization and
  the selected backend must permit access; Blu-ray remains unsupported with
  the GStreamer backend.
- Manual ISO check: with VLC selected, open DVD and Blu-ray `.iso` files and
  verify direct playback without a new loop mount. With mpv or GStreamer,
  verify read-only mounting and that Stop releases the loop device. These ISO
  images should contain `VIDEO_TS` or `BDMV` respectively. Polkit may request
  permission to attach/mount a loop device for the latter backends.
- Screen capture reuses the Linux-native capture implementation. No additional
  dependency is introduced for this Open group.
- The `.deb` depends on `libdvdnav4` (DVD navigation; it pulls the
  distribution's matching `libdvdread` ABI), `libbluray2` (Blu-ray support),
  `v4l-utils` (`v4l2-ctl` for V4L2 controls), `dvb-tools` (`dvbv5-scan`
  and DVB frequency tables), `rclone` (S3-compatible and configured
  rclone remote listing/downloads), and `udisks2` (`udisksctl` for ISO loop
  setup and mounting). These are apt packages. The Flutter
  `path_provider` package stores DVB scan results in the application support
  directory; it is resolved by `flutter pub get` and has no separate apt
  package.
- Linux device nodes still require suitable user permissions (commonly the
  `video` group). Disc playback availability depends on the drive, selected
  backend build, and system library support; Windows BDA and drive-letter
  actions have no Linux equivalents.

## Resolution support

The app and playback backend do not impose a fixed 720p, 1080p, 2K, 4K, or 8K
resolution ceiling. Actual playback depends on the file's codec/profile, the
selected backend, decoder support, available memory, and CPU/GPU performance.
The mpv setup currently disables hardware decoding, so 4K/8K playback is not
guaranteed to be smooth; no 8K hardware validation has been performed.
