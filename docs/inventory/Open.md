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
| Open File(s)... | Ctrl+O | Opens multiple audio/video and M3U/M3U8/PLS files. |
| Open URL... | Ctrl+U | Opens a validated URL in a dialog. URL-history list/options from the PDF are not implemented. |
| Open Folder... | F2 | Opens a selected local folder and its first media item. |
| Open FTP/WebDAV/HTTP... | Alt+F12 | Adds and opens a saved remote navigator for FTP, WebDAV, or HTTP(S); credentials are stored in the Linux keyring. |
| Open File/URL(s) from Clipboard | Ctrl+V | Opens the first valid clipboard path/URL and queues further valid lines. |
| Default Open Action > | — | PDF shows Files (F12), Open URL, Open Folder, and Open File Navigator (pp. 15–16). A selectable default-action setting is not implemented. |
| Navigate > | — | Uses the existing Navigator dialog; see [`Navigate.md`](Navigate.md). |
| Open Screen Capture | Ctrl+S | Linux screen capture is implemented; also remains available under Tools. |
| Open Webcam/Other Device | Ctrl+J | No corresponding device-source UI is implemented. |
| Open Analog TV | Ctrl+W | No corresponding Linux TV-tuner UI is implemented. |
| Open Digital TV (BDA device) | Ctrl+K | BDA is Windows-specific; no direct Linux equivalent is implemented. |
| Device Settings... | Alt+D | The PDF's device configuration UI has no matching Linux source configuration. |
| Open DVD | Ctrl+D | Direct optical-disc opening is not implemented. A mounted disc may be browsed as files if its media is supported by the selected backend. |
| Open DVD files (*.IFO)... | — | No dedicated IFO navigator. |
| Open Blu-ray | Ctrl+Alt+D | Direct optical-disc opening is not implemented. |
| Open Blu-ray files (*.MPLS)... | — | No dedicated MPLS navigator. |
| Load Subtitle... | Alt+O | Loads SRT/VTT/ASS/SSA subtitles with the mpv backend. |
| Add Subtitle... | — | Existing subtitle-load action is available in the Subtitles menu. |
| Combine Subtitle... | — | Combining multiple subtitle files is not implemented. |
| Reload Subtitle | Ctrl+Alt+Y | Reloads the last subtitle file loaded in the current app session (mpv backend). |
| Reopen Current/Last Item | Ctrl+Y | Reopens the current media item. |
| Load External Audio... | — | Existing action; available with the mpv backend. |
| Open Drive -D: | — | Windows drive-letter action; not applicable to Linux. |

## Dialogs and visible values

| PDF page(s) | Screen and visible controls | Default/state shown |
|---|---|---|
| 1–2, 4, 7, 9 | Open submenu and its highlighted rows | Shortcuts are displayed beside menu actions. |
| 3 | File picker with locations and file-type filter: All supported files, Video files, Audio files, Playlist files, All files | `All files (*.*)` is highlighted in the captured filter list; this is not treated as a universal default. |
| 5–6 | Open URL dialog: URL entry, Store only entered URLs, Auto paste URL from clipboard, Process subtitles; File URL List and Recent URL List tabs; Open file location | URL field is empty; File URL List tab is selected. The checkbox states shown are screenshot state only. |
| 8 | Folder picker with Include subfolders, Select Folder, and Cancel | Include subfolders is checked in the screenshot. |
| 10–12 | FTP/WebDAV/HTTP dialog: connection type, host/root path, username/password, port, SSL, FTP access mode, UTF-8/passive/save options, remote file list, Open/Add to Playlist/Delete/Close | FTP and port 21 are shown; the access selector shows Auto. Other checkbox states are not claimed as general defaults. |
| 15–16 | Default Open Action submenu: Files (F12), Open URL, Open Folder, Open File Navigator | Files is highlighted in the captured state. |
| 17 onward | Navigate entries, capture/device/disc actions, and related settings or error screens | Windows drive letters, BDA devices, and Windows-specific device APIs are not Linux defaults. The screenshots do not define corresponding Linux defaults. |
| 84 | Open Drive -D: menu row | Windows-specific drive letter; no Linux equivalent. |

## Linux implementation notes

- The file picker accepts multiple known audio/video files and M3U/M3U8/PLS
  playlists. It currently does not offer the PDF's full set of selectable
  file-type filters or an unrestricted “All files” option.
- Remote Open creates a persistent remote navigator entry so credentials can
  be managed through the existing album/keyring path. It is not a disposable
  one-shot session.
- URL recents, automatic clipboard prefill, URL persistence options, and a
  configurable Default Open Action remain gaps.
- Screen capture reuses the Linux-native capture implementation. No additional
  dependency is introduced for this Open group.
- Webcam/TV input and direct DVD/Blu-ray device browsing are not represented as
  implemented. Linux equivalents would require separate backend/device
  capability work and must not be presented as identical to Windows BDA or
  drive-letter actions.
