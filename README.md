# Music Card

Music Card is a KDE Plasma 6 applet that shows what your desktop is playing. It reads any player that exposes MPRIS, so Open Orpheus, Elisa, Chromium, Spotify and VLC work without extra setup. There are two card designs, and a right-click switches between them. In a panel, clicking the strip opens a larger card with its own settings. Colours follow the Plasma theme; the accent colour is sampled from the album cover. The interface follows your system language, with English and Simplified Chinese catalogs included.

[English](README.md) | [简体中文](README.zh-CN.md)

![Both designs in light and dark themes, the idle state and the responsive panel strip](screenshots/gallery.png)

## Two designs

The cover wash design puts a blurred copy of the cover behind everything and tints the whole card with the cover's dominant colour. On a dark Plasma theme the tint is darkened, on a light theme it is lightened, so text keeps enough contrast either way.

The cover split design gives the cover the full height of the left side and puts track details on the right. Its background comes from the Plasma theme, and the accent colour on the progress bar, play button, loop and shuffle icons comes from the cover.

Switch designs from the right-click menu, or from the applet's configuration dialog.

| Cover wash on the desktop | Cover split on the desktop |
|---|---|
| ![Cover wash card](screenshots/desktop-wash.png) | ![Cover split card](screenshots/desktop-split.png) |

## Controls

Play/pause, previous, next, volume (click the speaker to mute, drag the bar to set a level), loop (off, playlist, track) and shuffle. The progress bar can be clicked or dragged; while you drag, the position previews locally and commits when you release.

Clicking the cover or the app name badge raises the player's own window. Double-clicking an empty part of the card toggles playback. Scrolling over the volume icon or volume bar adjusts volume through Plasma's OSD, while scrolling anywhere else on the card switches between active media sources. The right-click menu has shortcuts for switching designs, opening the player and play/pause.

## Large card from the panel

In a panel, click the cover, title or an empty part of the strip to open a larger card below the widget. The play and previous/next buttons keep their own actions. Click outside, press Esc, or click the strip again to close it. The large card has its own page in the settings dialog, so it can use a different design, corner radius and badge visibility from the desktop card. It shows the cover, vertical source indicator, optional app name capsule, title, artist, album, progress, transport, loop/shuffle and volume. With the popup open, Space toggles playback and the arrow keys seek by five seconds.

![The large card in dark and light themes, both designs](screenshots/expanded.png)

## Multi-source switching & player following

When multiple MPRIS apps are open at once (for example a music player alongside a browser video), a newly playing app will not forcibly hijack the card away from what you were controlling:

- **Vertical source indicator**: Placed right next to the cover and aligned to the cover's height on both the expanded card and the desktop card. When only one player is open, the indicator hides in place without changing the layout width, preventing horizontal jitter when another media channel appears.
- **Dynamic accent & app icon colours**: The focused source expands into a vertical capsule in the current cover's accent colour; other sources appear as dots tinted with their normalised app icon colour (brighter when playing in the background, dimmer when paused, neutral fallback for monochrome icons).
- **Click or wheel to switch**: Click any dot along the widened vertical hit strip or scroll the mouse wheel / touchpad anywhere on the card outside the volume control. Focus stays locked on the chosen app—even after you pause it—until you switch manually or that app closes.

In a panel the card becomes a compact strip: cover, title, previous, play/pause and next, with a thin progress line. The strip adapts to the space it gets: on a narrower panel it drops the previous/next buttons, then the title, and finally shows only the cover; on a shorter panel it scales down. Everything stays clipped inside the applet, so it cannot overlap the widgets next to it.

## Requirements

- Plasma 6.x with KF6
- Qt 6.5 or newer, for QtQuick.Effects MultiEffect
- At least one player that supports MPRIS

## Install

```bash
git clone https://github.com/ADP-P-P/plasma-music-player.git
cd plasma-music-player
./install.sh
```

Then right-click the desktop, choose *Add Widgets* and search for "Music Card".

`install.sh` calls `kpackagetool6` and upgrades an existing install. To do it by hand:

```bash
kpackagetool6 --type Plasma/Applet --install package/org.meteorimpact.musiccard
kpackagetool6 --type Plasma/Applet --upgrade package/org.meteorimpact.musiccard
```

Uninstall with `./uninstall.sh`, or:

```bash
kpackagetool6 --type Plasma/Applet --remove org.meteorimpact.musiccard
```

The uninstaller removes the applet only; your desktop layout stays as it is.

## Configuration

Right-click the applet and choose *Configure*. The dialog has three pages: Panel, Expanded card and Desktop, so the strip, the large card and the desktop card are configured separately.

### Panel

| Option | Values | Default |
|---|---|---|
| Show cover | on / off | on |
| Show track title | on / off | on |
| Show previous/next | on / off | on |
| Show progress line | on / off | on |
| Show rounded background | on / off | on |
| Click to open large card | on / off | on |
| Widget width | 120–400 px | 240 px |
| Font size | follow panel height / 10–24 px | follow panel height |
| Auto layout | on / off | on |
| Cover size | 16–40 px | 28 px |
| Button size | 16–36 px | 27 px |
| Padding | 2–12 px | 6 px |
| Cover–title gap | 0–16 px | 7 px |
| Title–controls gap | 0–16 px | 7 px |
| Button gap | 0–12 px | 7 px |

With *Auto layout* on, the strip keeps following the panel height. Turn it off to use the pixel values above for the cover, buttons, padding and the three gaps. The font size has its own *Follow panel height* switch. Every size is still capped by the panel height, and when the panel is too narrow the track title and previous/next buttons hide automatically; at the narrowest the strip shows only the cover.

### Expanded card

| Option | Values | Default |
|---|---|---|
| Design | cover wash / cover split | cover wash |
| Corner radius | 0–36 px | 18 px |
| Show app name badge | on / off | on |
| Show album | on / off | on |
| Show volume | on / off | on |
| Title font size | 16–22 px | 20 px |
| Card width | 360–520 px | 420 px |
| Card height | 220–340 px | 240 px |

These settings only affect the card opened from the panel. The panel strip and the desktop card keep their own settings. The large card defaults to 420 × 240 with a 20 px title and 18 px corner radius.

### Desktop

| Option | Values | Default |
|---|---|---|
| Design | cover wash / cover split | cover wash |
| Corner radius | 0–36 px | 18 px |
| Show app name badge | on / off | on |
| Show album | on / off | on |
| Show volume | on / off | on |
| Title font size | 12–20 px | 16 px |
| Card width | 300–600 px | 360 px |
| Card height | 150–360 px | 180 px |

The title font size also adjusts the artist, album and time text. Card width and height set the default size; you can still resize the card by dragging.

## Translations

The QML files carry English source text and call `i18n()` for the lookup; `i18nc()`, `i18nd()` and `xi18n()` are supported too where a context, domain or rich text is needed. Catalogs live in `package/org.meteorimpact.musiccard/contents/locale/<lang>/LC_MESSAGES/`, and Plasma selects one from the system locale, so the applet has no language setting of its own.

English is the source language and needs no catalog. Simplified Chinese is in `po/zh_CN.po`.

To add a language:

1. Copy `po/plasma_applet_org.meteorimpact.musiccard.pot` to `po/<lang>.po` and fill in the `msgstr` lines.
2. Run `./dev/build-locale.sh` to compile the catalog into the package.
3. Reinstall with `./install.sh` and restart plasmashell so the applet reloads both the QML and the catalog.

`./install.sh` rebuilds the catalogs from `po/*.po` before installing, so the packaged `.mo` cannot lag behind the translations. `./dev/check-translations.sh` checks that every QML string is present in each `.po` and reports untranslated or fuzzy entries; `./dev/update-translations.sh` re-extracts the strings, merges them with `msgmerge`, runs that check and rebuilds the catalogs. If a string is missing a translation the update stops instead of silently shipping English. These scripts need gettext.

## Preview without installing

`dev/gallery` renders both designs in dark and light themes, plus the idle state and the panel strip at several widths and heights. `dev/preview.py` loads it in PySide6 and saves a PNG at the real size:

```bash
python3 -m pip install -r dev/requirements.txt
python3 dev/preview.py dev/gallery/contents/ui/main.qml /tmp/gallery.png 2800
```

The gallery imports the components through `dev/gallery/contents/ui/cards`, a symlink to `package/org.meteorimpact.musiccard/contents/ui`, so it previews the same files that get installed. The previewer also loads the packaged catalogs for your system language.

The expanded card has its own preview set, with both designs in dark and light themes plus the idle state and the smallest allowed size:

```bash
python3 dev/preview.py dev/gallery/contents/ui/expanded-preview.qml /tmp/expanded.png 2800
```

The click-to-expand interaction is prototyped in `prototype/expand.html`. Open it in a browser, click the panel strip, and use the toolbar to switch theme, design and player state; the settings panel on the page edits the expanded card independently.

To debug one applet inside a running Plasma session:

```bash
plasmawindowed org.meteorimpact.musiccard
```

## Repository layout

```
package/org.meteorimpact.musiccard/   the installable applet
  metadata.json
  contents/config/main.xml            configuration keys
  contents/config/config.qml          registers the three configuration pages
  contents/ui/main.qml                PlasmoidItem, context actions, both representations
  contents/ui/PlayerBridge.qml        MPRIS bridge: player selection, position, controls
  contents/ui/WashCard.qml            cover wash design
  contents/ui/SplitCard.qml           cover split design
  contents/ui/ExpandedCard.qml        large card loaded in the panel popup
  contents/ui/SourceIndicator.qml     vertical multi-source indicator with app icon colour sampling
  contents/ui/PlayerKicker.qml        compact app name capsule badge
  contents/ui/CompactCard.qml         responsive panel strip
  contents/ui/configPanel.qml         panel settings page
  contents/ui/configExpanded.qml      large-card settings page
  contents/ui/configDesktop.qml       desktop settings page
  contents/ui/*.qml                   shared pieces (cover, seek bar, volume, buttons)
  contents/ui/ColorUtils.js           HSL normalisation, dominant colour, light/dark test
  contents/ui/Format.js               time formatting
  contents/ui/assets/*.svg            monochrome icons
  contents/locale/<lang>/LC_MESSAGES/ compiled translation catalogs
po/
  plasma_applet_org.meteorimpact.musiccard.pot   translation template
  zh_CN.po                            Simplified Chinese translations
dev/
  preview.py                          PySide6 offscreen renderer
  gallery/                            light/dark gallery with idle, expanded and panel states
  build-locale.sh                     compile po files into the package
  extract-strings.py                  rebuild the template from i18n-family calls
  check-translations.sh               check for missing, untranslated or fuzzy entries
  update-translations.sh              extract, merge, check and rebuild
prototype/                            HTML mock-ups of the three directions and the panel expand interaction
  assets/                             sample covers used by the mock-ups
screenshots/                          images used in this README
```

## Notes from building it

- Theme colours come from `Kirigami.Theme`. `PlasmaCore.Theme` no longer exists in Plasma 6.8.
- MPRIS goes through Plasma's private `org.kde.plasma.private.mpris` module, so the applet is pure QML with no C++ part. `length` and `position` are in microseconds; divide by 1e6 before showing them.
- The enum values are `Mpris.PlaybackStatus.Playing = 2`, `LoopStatus.None/Playlist/Track = 1/2/3` and `ShuffleStatus.Off/On = 1/2`.
- Row 0 of `Mpris2Model` is `MultiplexerModel` (`isMultiplexer === true`), which automatically jumps whenever another source starts playing. `PlayerBridge` filters out the multiplexer row and binds directly to individual `PlayerContainer` instances so background media never steals focus from the selected player.
- Unfocused source dots sample XDG theme icon colours through `Kirigami.ImageColors` and normalise lightness/saturation via `ColorUtils.accentFrom()`, caching results per icon name.
- Under KWin Wayland, Qt 6.8's `WheelHandler` defaults to `PointerDevice.Mouse` only and drops scroll events delivered as `TouchPad` or `Unknown` devices; `MouseArea` with `acceptedButtons: Qt.NoButton` and `onWheel` handles all pointer devices reliably without intercepting clicks.
- Qt 6 Canvas cannot `drawImage()` a QML `Image` item; the draw is silently empty. Pass the URL string and let Canvas load it, then sample colours in `onImageLoaded`.
- `Item` has had a `palette` property since Qt 6.6, so the custom palette passed to the cards is called `uiPalette`.
- MPRIS position updates are coarse, so the bridge advances the position locally on a 250 ms timer and resynchronises on player events. Without that the progress bar jumps.
- Since Qt 6.9, MultiEffect's colour adjustments are deltas: `saturation` 0 means unchanged and -1 is fully grey. The old `saturation: 1.0` (unchanged under the previous semantics) oversaturates covers on newer Qt, so `MaskedImage` now only rounds and blurs the cover and leaves its colours alone. `MultiEffect` also defaults `maskThresholdMin` and `maskSpreadAtMin` to `0.0`, which turns every non-zero anti-aliased mask pixel fully opaque and leaves jagged bright fringes on rounded corners; setting `maskThresholdMin: 0.5` and `maskSpreadAtMin: 1.0` (and compositing `WashCard`'s blurred cover with its tint gradient before masking) keeps the corners clean.
- A panel applet's compact representation only gets a useful size from the `Layout.*` attached properties on its root item. Without them the panel treats the applet as an icon-sized square, which squeezed the strip to 43 px in a 51 px panel and let its controls draw over the neighbouring widget. `CompactCard` now declares `Layout.minimumWidth`, `Layout.preferredWidth` and friends.
- In a panel, `Plasmoid.expanded = true` makes the shell show `fullRepresentation` in its popup; on the desktop the same property is unused and `fullRepresentation` is the desktop card. `Plasmoid.formFactor !== PlasmaCore.Types.Planar` distinguishes the two cases. The shell handles the popup background, outside clicks and Esc, so the applet only has to size the card and set `expanded`.

## Known limitations

- The applet only shows what MPRIS provides: no lyrics, no spectrum, no playlist. Those need the player's own API.
- Cover colour extraction is a weighted hue-bucket heuristic. Covers that are mostly grey fall back to the theme highlight colour.
- The split design gets cramped below 300×150; the default 360×180 is the size it was designed for.
- Only English and Simplified Chinese have catalogs. Other locales fall back to the English source text.
- The compact strip is tuned for horizontal panels. In a vertical panel the width is limited to the panel thickness, so it collapses to just the cover.

## License

MIT. See [LICENSE](LICENSE).
