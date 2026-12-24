# PotPlayer `Navigate.pdf` inventory

## Source

The source is [`PotPlayer/Navigate.pdf`](../../PotPlayer/Navigate.pdf), a
five-page screenshot document. It has no searchable text layer; the visible
labels below were read from the rendered pages.

## Main-menu entry

| Menu | Shortcut | Destination |
|---|---|---|
| Navigate | F3 | Opens the Navigator window shown on pp. 2–5 |

## Navigator sections

| PDF page | Section | Visible content and controls | Values/defaults shown |
|---|---|---|---|
| 2 | File Navigator | Left navigation: Last played folder, Desktop, Downloads, Videos, Music, local drives, Network, plus Album Navigator, URL Navigator and Menu Navigator. The right pane shows parent navigation, supported media and folders. A search box, options menu, settings/pin/close controls are visible. | The screenshot is rooted at `C:\Program Files\DAUM\PotPlayer`; this is Windows-specific and not a Linux default. No sort/filter default is established. |
| 3 | Album Navigator | Album list includes `Default` and `This PC`; the content pane displays `File not found.` in this captured state. The same search/options and window controls remain visible. | `Default` is selected in the screenshot; it is not evidence of a universal default. |
| 4 | URL Navigator | Visible entries: `Radio.asx`, `TV.asx`, and a truncated `YouTube Most...`; content pane displays `File not found.` | No source URLs, playback defaults, or selected entry are legible. |
| 5 | Menu Navigator | Displays the main menu hierarchy, including Navigate (F3), Open, Tools, Album/Favorites, Close Playback (F4), Playback, Subtitles, Video, Audio, Filters, Skins, and Misc. The view is scrollable. | This is a menu listing, not a separate set of playback defaults. |

## Linux interpretation

- Replace Windows drive letters and shell locations with Linux home folders,
  mounted filesystems, and the existing remote/network album support.
- Reuse the current album/playlist state for Album Navigator.
- Keep URL entries user-configured; the screenshot does not provide usable
  URLs for its radio/TV examples.
- Reuse the existing menu model for Menu Navigator rather than maintaining a
  second, divergent set of menu actions.
- The PDF establishes F3 as the Navigate shortcut. It does not show a dialog
  that configures F3 or any other default.
