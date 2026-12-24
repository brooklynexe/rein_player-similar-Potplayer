# PotPlayer feature gap — Debian/Ubuntu `.deb`

## Scope and evidence

This comparison is limited to the Linux `.deb` product. Windows-only,
macOS, Snap, Flatpak, Arch/AUR, and portable packaging are excluded. The PDF
set is actually in `PotPlayer/` (17 PDFs), not the user-mentioned
`docs/potplayer/` path. [`PotPlayer/Main.pdf`](../PotPlayer/Main.pdf) contains
81 screenshot pages; companion PDFs cover the menu families. See
[`inventory/Main.md`](inventory/Main.md) for the main-menu inventory.

Status means code-level support, not that a screenshot/menu entry exists:

- **Ada**: implemented in the tracked Linux-capable application code.
- **Sebagian**: part of the feature exists; the PotPlayer behavior set is not
  complete or relevant paths are not wired.
- **Belum**: no corresponding implementation found.
- **Tidak bisa di Linux**: exact Windows-specific behavior/API has no Linux
  counterpart; a functional alternative may still be possible.

Evidence below comes from Dart sources, `pubspec.yaml`, the Debian package
control file and `dist/build.sh`—not README claims. The baseline source files
required by current Linux playback, tools, and playlist integrations have
since been restored and wired into the Flutter application. Flutter/Dart are
available in the implementation environment. The Navigate group and the
English (US)/Indonesian language restriction are now implemented; validation
and packaging are still in progress.

## Feature comparison

| Fitur | PDF dan halaman | Status (Linux) | Bukti di kode | Cara implementasi (proposal) | Kesulitan | Prioritas |
|---|---|---|---|---|---|---|
| Main menu, playback/window basics | `Main.pdf` p. 1–2; `Playback.pdf` p. 1; `Window Size.pdf` p. 1 | Sebagian | [`menu_items.dart`](../lib/features/settings/views/menu/menu_items.dart): open, playback, subtitles, audio, window size, preferences, playlist, bookmarks and A-B loop. [`window_actions_controller.dart`](../lib/features/player_frame/controller/window_actions_controller.dart): minimize/maximize/fullscreen. | Preserve existing menu/actions; add only missing items when their feature group is approved. | Rendah | P1 |
| Keyboard shortcut configuration | `Main.pdf` p. 2; `Preferences.pdf` p. 1 | Ada | [`keyboard_preferences_controller.dart`](../lib/features/settings/controller/keyboard_preferences_controller.dart) persists remappable bindings and shortcut enablement; [`keyboard_bindings_modal.dart`](../lib/features/settings/views/keyboard_bindings_modal.dart) provides the UI. Current shortcuts are not identical to PotPlayer's. | Keep current bindings and remapping; add only individual missing actions in the feature group that owns them. | Rendah | P2 |
| Navigate: File/Album/URL/Menu Navigator; chapters, bookmarks, seek navigation | `Main.pdf` p. 2; `Navigate.pdf` p. 1; `Playback.pdf` p. 1 | Sebagian | [`navigator_dialog.dart`](../lib/features/player_frame/views/navigator_dialog.dart) implements File, Album, URL, and Menu Navigator sections; F3 opens it from [`keyboard_shortcut_controller.dart`](../lib/features/player_frame/controller/keyboard_shortcut_controller.dart). Existing bookmarks, A-B loops, and configurable seek settings remain. Chapter browsing is not implemented. | Preserve the new navigator and existing bookmark/loop behavior; add chapter navigation only after verifying metadata support across Linux backends. | Sedang | P1 |
| Open sources and external media | `Main.pdf` p. 2; `Open.pdf` pp. 1–16 | Sebagian | [`controls_controller.dart`](../lib/features/playback/controller/controls_controller.dart) handles file filters, recursive folders, URL history, clipboard entries, webcams/V4L2, and optical devices. [`menu_items.dart`](../lib/features/settings/views/menu/menu_items.dart) exposes default Open actions, remote FTP/WebDAV/HTTP(S), capture, and subtitles. See [`inventory/Open.md`](inventory/Open.md). | Preserve the supported Linux paths. Remaining gaps: URL Process subtitles option, integrated analog channel/device settings, DVB channel setup, dedicated IFO/MPLS navigation, and GStreamer-specific capture/disc source support. Windows BDA/drive-letter features have no direct Linux equivalent. | Sedang | P1 |
| Album and favorites | `Main.pdf` p. 2; `Album or Favorite.pdf` p. 1 | Sebagian | [`album_controller.dart`](../lib/features/playlist/controller/album_controller.dart) adds current item/folder to favorites and persists albums. Menu contains add/edit actions. | Compare the PDF's favorite operations with the existing album/favorites UI and implement only missing operations. | Sedang | P2 |
| Playback, repeat, speed and playlist navigation | `Main.pdf` p. 2; `Playback.pdf` p. 1; `Playlist.pdf` p. 1 | Sebagian | [`controls_controller.dart`](../lib/features/playback/controller/controls_controller.dart), [`playback_speed_controller.dart`](../lib/features/playback/controller/playback_speed_controller.dart), [`album_content_controller.dart`](../lib/features/playlist/controller/album_content_controller.dart), keyboard bindings. | Add missing repeat/loop modes or playback policies as separate menu-group work; do not replace implemented seek/speed/shuffle/bookmark/A-B actions. | Sedang | P1 |
| Playlist sorting and controls | `Main.pdf` p. 30–81; `Playlist.pdf` p. 1 | Sebagian | Playlist and album controllers and playlist UI exist; menu exposes playlist type, load behavior, shuffle and control panel. | Implement missing sort modes and playlist operations using existing playlist state/UI. | Sedang | P2 |
| Subtitles: loading, display and styling | `Main.pdf` p. 3–14; `Subtitles.pdf` p. 1; `Open.pdf` p. 1 | Sebagian | [`subtitle_controller.dart`](../lib/features/playback/controller/subtitle_controller.dart) loads/reloads SRT/VTT/ASS/SSA and combines multiple SRT/WebVTT files on mpv; [`subtitle_settings_modal.dart`](../lib/features/settings/views/subtitle_settings_modal.dart) and `subtitle_styling_controller.dart` provide style/position controls. | Preserve current behavior; remaining subtitle track selection, timing/encoding, translation and ASS/SSA combination need separate backend validation. | Sedang–tinggi | P1 |
| Audio tracks and external audio | `Main.pdf` p. 2, 22–29; `Audio.pdf` p. 1 | Sebagian | [`audio_track_controller.dart`](../lib/features/playback/controller/audio_track_controller.dart) selects tracks and loads external audio on mpv; `media_kit` is already a dependency. | Add the missing supported audio controls through existing backend APIs; gate backend-specific capabilities clearly. | Sedang | P2 |
| Audio equalizer, presets, output/channel and effects | `Main.pdf` p. 22–29; `Audio.pdf` p. 1 | Belum | No equalizer/effects controller or working UI exists in tracked `lib/`; current audio code only covers track selection/loading. | First confirm mpv/libmpv filter and channel capabilities on target Debian packages; implement supported controls without promising Windows device/driver options. | Tinggi | P2 |
| Video processing and display controls | `Main.pdf` p. 10–14, 22–29; `Video.pdf` p. 1 | Sebagian | [`video_processing_controller.dart`](../lib/features/playback/controller/video_processing_controller.dart) applies brightness/contrast/saturation/hue through the selected native backend; [`video_and_controls_controller.dart`](../lib/features/playback/controller/video_and_controls_controller.dart) wires settings into backend switching. | Verify each property on GStreamer/VLC and retain explicit backend limits; add controls only for confirmed supported processing. | Tinggi | P1 |
| Aspect ratio, frame size and window sizing | `Main.pdf` p. 2; `Aspect Ratio.pdf` p. 1; `Frame Size.pdf` p. 1; `Window Size.pdf` p. 1 | Sebagian | Window minimize/maximize/fullscreen exists. No aspect-ratio/frame-size menu implementation found in tracked Dart sources. | Add mpv-backed aspect/scale modes and window sizing separately; preserve current fullscreen/window actions. | Sedang | P2 |
| Filters and decoder selection | `Main.pdf` p. 2; `Filters.pdf` p. 1; `Video.pdf` p. 1 | Sebagian | `VideoPlayer` has a `setProperty` wrapper, but startup forces `hwdec=no`; no filter/decoder selection UI exists. | Expose only properties supported by the selected backend; provide safe defaults and make unsupported filters explicit. Exact DirectShow/Windows filter components are **tidak bisa di Linux**. | Tinggi | P2 |
| Skins, UI behavior and miscellaneous playback options | `Main.pdf` p. 2; `Skins.pdf` p. 1; `Misc.pdf` p. 1 | Sebagian | Flutter theme and custom menu exist, but no PotPlayer skin import/selector or broad misc-options dialog was found. | Map portable visual/player preferences to Flutter settings; do not reproduce Windows skin binaries or OS-specific hooks. | Sedang–tinggi | P3 |
| Tools and screen capture | `Main.pdf` p. 2; `Tools.pdf` p. 1 | Sebagian | [`tools_controller.dart`](../lib/features/tools/controller/tools_controller.dart), control-panel, system-info, and screen-capture dialogs are present. Capture settings remain persisted in `Settings`; Linux portal behavior still needs runtime verification. | Test the restored Linux dialogs and capture workflow; document portal permissions and implement only confirmed gaps. | Sedang | P2 |
| Preferences, shortcuts and dialogs | `Main.pdf` p. 2; `Preferences.pdf` p. 1 | Sebagian | [`keyboard_preferences_controller.dart`](../lib/features/settings/controller/keyboard_preferences_controller.dart) persists configurable bindings; settings cover language, click action, seek, backend and playlist behavior. English (US) and Indonesian are the only supported app languages. The broad PotPlayer preferences dialog is not present. | Add preference pages incrementally, reusing current settings/storage; preserve existing keyboard preferences and the two-language allowlist. | Tinggi | P2 |
| Playback/system information | `Main.pdf` p. 2; `System Info.pdf` p. 1 | Sebagian | [`playback_system_info_dialog.dart`](../lib/features/settings/views/playback_system_info_dialog.dart) is wired to the menu; it reports available Linux playback/system metadata. | Compare displayed fields with the PDF and add only available Linux-relevant diagnostics, excluding Windows-only drivers/APIs. | Sedang | P3 |
| PotPlayer-specific Windows decoders and graphics APIs | `Video.pdf`, `Filters.pdf`, `System Info.pdf` (family screenshots; verify the exact page in the relevant PDF before implementation) | Tidak bisa di Linux (exact Windows APIs) | The Linux target is Flutter desktop with mpv/GStreamer/VLC package dependencies, not DirectShow/Direct3D. | Where feasible, offer an mpv/libav equivalent; do not add a Windows-only dependency or represent it as identical functionality. | Tinggi | P3 |

## Debian package and dependencies

The `.deb` build is implemented by `dist/build.sh deb`: it expects a completed
Flutter Linux release bundle under `build/linux/x64/release/bundle`, stages it,
and invokes `dpkg-deb --build`. CI's Linux job runs `flutter build linux
--release` before that script. The Flutter/Dart SDK, `dpkg-deb`, and `strip`
are available in the implementation environment.

`dist/deb/DEBIAN/control` currently declares these apt runtime packages:
`libgtk-3-0`, `libmpv2`, `libgstreamer1.0-0`,
`libgstreamer-plugins-base1.0-0`, `gstreamer1.0-plugins-base`,
`gstreamer1.0-plugins-good`, `gstreamer1.0-plugins-bad`,
`gstreamer1.0-plugins-ugly`, `gstreamer1.0-libav`, `libvlc5`, `vlc`,
`xdg-user-dirs`, `xdg-desktop-portal`, `xdg-desktop-portal-gtk`, `curl`, and
`libsecret-tools`.

The restored remote playlist/WebDAV implementation uses the `curl` executable
and `secret-tool`; these are supplied by the apt packages `curl` and
`libsecret-tools`, respectively. The Dart `xml` package (`xml: ^6.5.0`) parses
WebDAV responses; it is fetched by `flutter pub get` and has no separate apt
package. `curl` and `libsecret-tools` are available in the configured
Debian/Ubuntu apt repositories.

## Validation and packaging notes

1. The Open-stage focused tests pass, including the Open-key defaults, remote
   protocol/port defaults, playlist parser, native backend, language, and
   Navigator tests. Targeted analysis found no errors or warnings; it reports
   existing non-fatal lint infos in the playlist and keyboard-binding widgets.
   The full suite still fails on the repository's
   stale template `test/widget_test.dart`, which expects a counter app and
   constructs the player before the app's normal player initialization.
   Full-repository analysis also reports existing warnings/info in unrelated
   files.
2. The Open follow-up focused tests pass for settings serialization, subtitle
   cue merging, Linux media URI selection, shortcuts, playlist parsing, native
   backends, remote connections, and language coverage. Targeted analysis
   reports no errors or warnings; the existing keyboard modal deprecation info
   was fixed as part of the touched UI.
3. `flutter build linux --release` and `dist/build.sh deb` succeeded after the
   Open follow-up. Package metadata includes `libdvdnav4` and `libbluray2`;
   `libdvdread` is installed transitively by `libdvdnav4`. `v4l-utils` is an
   optional apt suggestion for analog tuner channel setup.
4. `dist/build.sh deb` removes `build/deb_package`, strips libraries in the
   release bundle, and edits the source control file's version in place.
   Preserve and restore `dist/deb/DEBIAN/control` when validating a package,
   and do not overwrite unrelated user changes.

## Current staged plan

Implementation proceeds directly on `main` as requested, one menu group at a
time. The Navigate and Open groups and English (US)/Indonesian allowlist are
implemented and tested. Preserve existing backends and
behavior. For each group, run focused tests, static checks, Linux release
build, inspect `.deb` contents/dependencies, update this gap table, and provide
manual test steps.

1. **Playback:** add missing repeat/playback policies and controls; keep current
   speed, transport, playlist navigation and shuffle semantics.
2. **Open — implemented for supported Linux backends:** multiple media and
   playlist selection, URL history/options, file filters, default action,
   recursive folders, subtitle combination, V4L2 sources, and direct DVD/
   Blu-ray URIs. Remaining DVB setup, subtitle processing option, analog tuner
   controls, and dedicated IFO/MPLS navigation are listed in
   [`inventory/Open.md`](inventory/Open.md).
3. **Album/Favorites and Playlist:** implement missing favorite management,
   sort and playlist actions without rewriting albums or playlist storage.
4. **Subtitles:** incrementally cover missing track/timing/encoding/translation
   actions after verifying their Linux/backend support; preserve loading and
   styling.
5. **Audio:** add supported equalizer/output/effect controls only after
   confirming the selected backend and apt runtime capabilities.
6. **Video:** expose only supported mpv-side processing controls.
7. **Filters:** add supported filters; replace exact Windows-only filters with
   clearly labeled Linux alternatives where feasible.
8. **Frame Size:** add supported scaling/margin controls.
9. **Aspect Ratio:** add supported aspect-ratio modes.
10. **Tools:** verify the restored portable browser/capture actions and add
    missing functionality.
11. **Skins:** map portable visual preferences to Flutter theming; exclude
    Windows-only skin formats.
12. **Misc:** add portable player behavior options.
13. **Preferences:** add preference pages without replacing current settings.
14. **Playback/System Info:** add Linux-relevant diagnostics, excluding
    Windows-only driver/API fields.

No new branch has been created. This Open follow-up is still uncommitted; the
requested destination remains the main branch.

## Manual verification — Navigate, Open, and languages

1. On a Debian/Ubuntu desktop, launch Rein Player and switch between English
   (US) and Bahasa Indonesia in Preferences. Confirm that these are the only
   offered language choices and that Navigator/Open labels follow the selection.
2. Press **F3** or choose **Navigate** from the main menu. Confirm that File,
   Album, URL, and Menu Navigator sections are available.
3. In File Navigator, browse into a folder, return to its parent, search for a
   media filename, and confirm unsupported files are filtered. Open a file and
   use the playlist-add action.
4. In Album Navigator, select a configured album and verify its items appear.
   In URL Navigator, enter a valid media URL or select a saved remote/playlist
   entry. In Menu Navigator, expand a submenu and verify actions still invoke
   the corresponding player menu behavior.
5. From Open, use **Open File(s)** to select an audio file and a supported M3U,
   M3U8, or PLS playlist. Confirm the first media item starts and the remaining
   selected/playlist entries are queued. Verify **Ctrl+O**, **Ctrl+U**, **F2**,
   **Ctrl+V**, and **Ctrl+Y**; when a text field is focused, Ctrl+V must paste
   instead of opening the global clipboard action.
6. Use **Open FTP/WebDAV/HTTP** or **Alt+F12** to configure a test server.
   Verify protocol/SSL port defaults, credentials handling, the remote folder
   listing, and that the connection appears in Album Navigator. Do not enter
   production credentials for a test.
7. With the mpv backend selected, load a subtitle with **Alt+O**, change its
   file contents, and invoke **Reload Subtitle**/**Ctrl+Alt+Y**. Confirm that a
   non-mpv backend reports that external subtitle loading is unsupported.
8. Use **Open Screen Capture**/**Ctrl+S** and verify a screenshot is written
   to the configured output folder. Ctrl+S should not shuffle the playlist;
   the unmodified shuffle shortcut should continue to work.
9. In Open, change File Type Filter through All supported, Video, Audio,
   Playlist, and All files. Press F12 after selecting each Default Open Action
   and confirm the corresponding UI opens. Verify folder selection offers
   Include subfolders and queues supported nested media when checked.
10. Open the URL dialog, verify recent/file URL lists, history persistence,
    clipboard prefill, clear history, and local file location. Confirm URLs with
    embedded credentials are not retained in history.
11. With mpv selected, combine at least two SRT/WebVTT files and reload them.
    Confirm ASS/SSA files are not offered by the combine picker.
12. With a Linux webcam, test Open Webcam/Video Device with mpv and VLC and
    check device permissions. If an analog tuner is present, configure its
    channel with system tooling before opening it. Try DVD/Blu-ray only on a
    drive with supported backend modules/libraries; no hardware is available
    in CI to validate these inputs.
9. To build/install the package locally, use `flutter build linux --release`
   and `./dist/build.sh deb`; package installation automatically pulls in
   declared dependencies. Additional apt dependencies are `curl`,
   `libsecret-tools`, `libdvdnav4`, and `libbluray2`; apt installs the matching
   `libdvdread` ABI transitively. `v4l-utils` is suggested (optional) for
   analog tuner controls. The Dart dependency `xml` is resolved through
   `flutter pub get`; it has no apt package.
