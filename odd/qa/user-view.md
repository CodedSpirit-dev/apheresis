# User tests: every requested feature, from the point of view of the user

- **Date:** 2026-12-31. **System:** Windows 11, window of 1440 × 900. **Build:** `blood build --release`, Blood 0.0.29.
- **Data:** temporary data folder and 13 copies of photos: 3 ARW, 2 NEF, JPG, JPEG and PNG, with accents in the names, a
  subfolder, two equal files, a damaged JPG, an empty JPG and a text file. No folder of the user was opened.
- **Method:** the real window received clicks, keys and wheel, and each result was read on a screenshot. The files
  were checked on disk.

**Results:** **Window** = seen in the real window. **Test** = checked only by an automatic test, with the reason.
**Not tested** = open.

## Features the user asked for

| # | Feature | Specs | Result |
| --- | --- | --- | --- |
| F1 | Written only in Blood, in parts with one function each, tests apart | S1 | Test |
| F2 | Import a folder and group it by similarity while it loads | S2, S7, S15 | Window |
| F3 | Thumbnails first, sharp pictures later; regenerate previews | S15 | Window |
| F4 | New-album card: folder, subfolders, count, name, place | S24 | Window |
| F5 | Album in a `.apheresis` folder beside the photos | S3, S24 | Window |
| F6 | Ask when the folder was imported before | S24 | Window |
| F7 | Recent albums in *File* | S24 | Window |
| F8 | Stars, discards, undo and redo, mouse and keyboard | S6 | Window |
| F9 | Compare 2 to 4 photos, linked or not, up to 100 % | S9 | Window |
| F10 | See ratios on the photos, all or only the marked ones | S10 | Window |
| F11 | Crop in several ratios to JPEG copies | S17 | Screen in the window; writing by test, because the folder dialog belongs to the system |
| F12 | Rename in groups with patterns, preview and undo | S18 | Window and disk |
| F13 | Metadata of one photo or many | S12 | Window and disk |
| F14 | *Save* button beside *Compare* | S25 | Window and disk |
| F15 | Star filter: with, without, exact number | S8.7 | Window |
| F16 | Quick views, such as the photos in a group | S8.6, S8.8 | Window |
| F17 | Eye that turns the filters on and off, `+` to choose them | S26 | Window |
| F18 | Workspaces: list, default, save, revert, delete | S26 | Window; opening with the pointer by test |
| F19 | Scroll bars in sight; the side panel scrolls | S16 | Window |
| F20 | Smooth wheel; `Alt` + wheel moves sideways | S16 | Window |
| F21 | Slider for the size of the photos | S16 | Window |
| F22 | HD copies in the background, size from 40 to 100 % | S19 | Window |
| F23 | Settings: language, HD, engine, processor | S20 | Window; drawing with the processor not repeated |
| F24 | Language asked the first time; English and Spanish | S21 | Window |
| F25 | Title only "Apheresis"; no terminal opens | S8.2 | Window |
| F26 | Data folder of Frame adopted | S3 | Test |
| F27 | Star suggestions | S11 | Window without a provider; with one, by test |
| F28 | macOS 27.3, Apple silicon | S1.2 | Window, see [macOS](#macos) |
| F30 | macOS looks and works as a Mac application | S28 | Window, see [macOS](#macos) |
| F31 | Light, dark and system theme, accent colour and high contrast | S20.6, S20.7 | Window on Windows and macOS, and test |
| F29 | Linux | S1.2 | Window, see [Linux](#linux) |
| F32 | RAW (ARW, NEF, DNG) and HEIC | S30 | Window on macOS and Linux; on Windows, all except the pixels of HEIC |
| F33 | AI services: Claude, Claude Code, OpenAI, Gemini, DeepSeek, OpenRouter, LM Studio and others | S31 | Window, with false keys; real suggestions only with Claude Code |
| F34 | HD copies no larger than the cards; comparison with the original | S19 | Window |
| F35 | Graphical installers | S32 | Window on Linux and Windows; macOS from the terminal |

## Edge cases

| # | Case | Expected and seen |
| --- | --- | --- |
| E1 | Folder without photos, or that does not exist | It says so, and the album cannot be created (defect D10) |
| E2 | Empty name | `Crear álbum` is disabled |
| E3 | Name with `:` and `?` | The folder gets a valid name; the album keeps the one written |
| E4 | Subfolders off | The count goes from 13 to 10 |
| E5 | Damaged and empty photos | Each card says it cannot be read; the rest load |
| E6 | Two equal files | One group, and the quick view of duplicates |
| E7 | Import again | `Sesión 1 2.apheresis`, without stars; the first album keeps its own |
| E8 | Move the folder of the photos | The album opens with its stars and discards |
| E9 | Album that is no longer there | It says it is not in that folder, and *File* does not list it |
| E10 | Same album in two windows | The second one says it is open; the first keeps working |
| E11 | A photo disappears from the disk | It is not shown; the rest stay |
| E12 | Discard with the keyboard several times | The next photo becomes active each time (defect D6) |
| E13 | Compare 1 or 5 photos | The button is disabled |
| E14 | Rename a photo without a date | It says why and leaves it as it is; RAW and JPG of a shot share the name |
| E15 | Undo a rename after closing the dialog | The names come back |
| E16 | Title for 4 photos never saved | 4 changes wait, and 4 XMP files are written (defect D9) |
| E17 | Filters turned off | All the photos come back; the values chosen stay |
| E18 | Similarity at 4 % and at 100 % | The groups change; the exact copies stay together at 100 % |
| E19 | Empty view | It says so; it offers to clear the filters only if there are any |
| E20 | Smallest window | Everything can be reached with the bars |
| E21 | Language changed with an album open | All the window changes at once |
| E22 | `Ctrl+N`, `Ctrl+S`, `Ctrl+Z`, `Ctrl+,`, `Ctrl+0`, `Ctrl+Q`, `Esc`, `C`, `X` and the keys of the stars | Each one does its work |
| E23 | Originals at the end | The 14 original files have the same SHA-256 as at the start |

## Defects found and corrected

| # | Defect | Correction |
| --- | --- | --- |
| D1 | The header showed the folder in capitals, with accents in lower case: "SESIóN 1" | It shows the name of the album as written |
| D2 | "1 grupos", "1 fotos" | The texts that count have a form for one |
| D3 | A damaged photo showed an English message with its full path | Short message in the language of the window |
| D4 | An empty view blamed filters that did not exist | Its own message |
| D5 | The button for the next group stayed at the end | It is hidden when there is nothing below |
| D6 | After a discard, the keys acted on the hidden photo | The next photo in sight becomes active |
| D7 | The button to save a workspace said "Guardar metadatos" | "Guardar" |
| D8 | The tick of each ratio to export was not visible, because the system has no such icon | Same box as the photos |
| D9 | A title, author or date in a photo never saved did not count as pending | It waits for its file from the first edit |
| D10 | An album could be created from an empty or missing folder | The button is disabled |
| D11 | An album in use was explained in English, and the text was cut | Short message in the language of the window |
| D12 | An open list stayed open when another album loaded | It closes |
| D13 | macOS: the buttons of the window covered the logo | The top bar starts after them |
| D14 | "100 % of real pixels" showed 110 % with lossless ARW files of the ILCE-7M4, and the photo looked narrower: the size of the padded sensor data was taken as the size of the photo | The size in the EXIF data goes first. Albums made before need "Regenerate previews" |
| D15 | In a small window the buttons of a dialog were out of sight, without a sign of it | They stay under what scrolls |
| D16 | macOS: in a small window the toolbar covered the top of a dialog | The dialog leaves room for it |
| D17 | macOS: the sidebar, the title and the tools stayed dark in the light theme | The window follows the program, with a background of the system under the sidebar |
| D18 | The name of a photo in Compare was cut in the middle of a letter | It ends in "…" |
| D19 | macOS: "Guardar pendientes del álbum" did not fit in its button | Wider dialog |
| D20 | The name of a workspace was marked as wrong before anything was written | Only the button waits for a name |
| D21 | "1 archivos" in the rename dialog | Singular and plural |
| D22 | A question to Claude Code loaded the servers and notes of the user, and took 19 s | It runs without them, in about 1.5 s |
| D23 | Linux: with a locked keyring that did not ask, the dialog waited for ever | It waits 60 s, keeps the key until the program closes, and says so |
| D24 | A HEIC without a decoder only said that it could not be read | The card says what to install |
| D25 | Gemini: a false key showed a general error | It says that the key is not accepted |

## Window sizes and themes

- **Windows 11:** 960 × 600, 1100 × 700, 1440 × 900, 1920 × 1080, 2560 × 1400 and maximized. **macOS:** 960 × 600,
  1440 × 900 and 2000 × 1230.
- **Seen in them, not all in every size:** grid, groups, filters, empty view, lists and menus, Compare with 2 and 4
  photos and zoomed, Crop, rename, metadata, suggestions, new album, workspace name and Settings.
- **Themes:** light, dark and high contrast, with the own colour, blue, purple and green. Changed by clicking
  in Settings; they were still there after starting again.
- **Not seen:** the full-screen mode of macOS, the system changing its theme while the window is open, and the title bar
  of Windows.

## macOS

- **System:** macOS 27.3, arm64, window of 1440 × 900 at scale 2. 8 copies of photos: 3 ARW, 2 NEF and 3 JPG.
- **Method:** a test library sent the events to the window of the application only, and took its pictures. The
  application was the one of `blood build --release`, without changes.
- **Seen:** language of the first run; new album and folder already imported; groups; wheel, trackpad and
  `Option` + wheel; menus with `⌘` and the workspaces; `⌘N`, `⌘O`, `⌘S`, `⌘Z`, `⌘0`, `Esc` and `C`; `⌘` + click on the
  stars; stars written to XMP and read again; discard and undo; rename and undo; comparison at 100 %; crop screen;
  settings with Metal; window of 900 × 600.
- **Native window (S28), seen afterwards with 7 copies (4 ARW and 3 NEF):** menu bar in both languages, with its
  dimmed entries; toolbar of the grid, Compare and Crop; sidebar shown and hidden; lists and contextual menu of the system;
  rename, metadata and suggestions dialogs; settings in their own window, and the language changed there; window of
  1440 × 900 and 1100 × 700; `Apheresis.app` started and worked. Its
  icon was seen as a picture, not in the Dock.
- **Folder dialog:** the one of the system opens. Cancel changes nothing, and accepting a folder fills
  the new-album dialog. Its buttons were pressed by the test library, not by hand.
- **Originals:** the 8 files have the same SHA-256 as at the start.
- **Not tested:** a real mouse and trackpad, `⌘` + choosing a second value in a list, full screen, VoiceOver, export of
  crops, Intel processors, and the `.app` on another Mac.

## Linux

- **Systems:** virtual machines with Ubuntu 26.04.1 and Debian 13 (GNOME) and CachyOS (KDE Plasma), all with Wayland, 1280 pixels wide.
- **Photos:** 7 public samples: 1 ARW, 2 DNG, 2 NEF and 2 HEIC, one of them turned.
- **Seen in the three:** installer, first run, opening from the menu or from the installer, folder dialog of the system, import,
  cards, comparison, settings, and AI dialog with the keyring (GNOME Keyring or KWallet).
- **Crop:** the ratio over the photos in Compare was seen on Ubuntu and CachyOS. Writing the copies is covered by the tests.
- **Uninstalling:** the album and the photos stayed.
- **Not tested:** a real graphics card, X11, and other distributions of the family of Arch Linux.

## Open

- A click outside the new-album card closes it, and the name typed is lost.
- With a filter, the header counts against the whole album ("2 de 13") and the section against the view ("2 de 10").
- Export of crops with the real folder dialog, drawing with the processor, and a remote provider with a real key.
