# AGENTS.md: Apheresis (photo review)

This file is the only source of work instructions for this project. OpenCode and Cursor read it directly.
`.claude/CLAUDE.md` is a symbolic link to it. Do not put that link at the root of the repository, because there it stops
the build of Blood on Linux and macOS. Edit only this file, and do not copy its contents to other files.

| Document | Contents |
| --- | --- |
| [`docs/language.md`](docs/language.md) | **The rule for all text. Read it before you write any text.** |
| [`docs/human-legibility.md`](docs/human-legibility.md) | **The rules for the code. Read it before you change code.** |
| [`odd/tasks/photo-culling.md`](odd/tasks/photo-culling.md) | Product requirements, tasks and log of evidence |
| [`docs/design/ui-guide.md`](docs/design/ui-guide.md) | Visual guide |
| [`odd/qa/user-view.md`](odd/qa/user-view.md) | Each requested feature and each edge case, with a test as a user |
| [`.agents/skills/`](.agents/skills/) | Skills that all the agents share. `.claude/skills/` only points to them |

## Rules that are never relaxed

These rules have priority over all the other text in this file.

- When the program analyzes photos again, never overwrite manual stars or manual discards.
- Never write metadata without conflict detection.
- Never use the modification date as the capture date.
- Never load RAW files (ARW, NEF, DNG) in a webview.
- Announce support for a camera variant only after a test of that variant with real files.
- Preserve the photos of the user. Copy or organize them only with express authorization, and never delete them.
- A gate verdict that you cannot interpret is a technical blocker. Never report it as PASS.

## How to work

- **Act.** When the goal, the next step and the authorization are clear, do the work. Ask only in one of these cases:
  - A missing fact blocks the progress.
  - Evidence cannot decide between options that are materially different.
  - An irreversible action does not have authorization.

  While you wait for the answer, continue with the independent work.
- **Keep the work simple.** Make the smallest change that solves the problem and obeys the acceptance criteria. Increase
  the scope only when a concrete requirement makes it necessary. Record independent findings separately.
- **Do not overengineer.** Do not add a layer, a framework, a migration or a process that is not necessary for the
  problem. Do not repeat an accepted check, unless the change makes that check invalid.
- **Reuse.** Use the functions, contracts and tools that exist. Avoid two solutions to one problem.
- **Make it work first,** with the minimum tests that prove the change. This rule never lets you omit security, data
  integrity or a mandatory check.
- **Finish.** Make sure that the observable result is correct. Do not examine only the diff. If something external
  blocks you, report the exact error, the completed work and the next executable step.
- **Respect the work of others.** Examine the index and the working tree before a commit. Include only the authorized
  scope.

Tests and delivery:

- TDD is not mandatory. This is an explicit decision of the user.
- Each task must have proportional functional checks, with the evidence in `odd/tasks/photo-culling.md`. Mark a task as
  complete only with observed evidence.
- Delivery is `single-pr`, on the current feature branch. Each commit is one unit of work with a Conventional Commits
  message.
- Before you write a commit message, a pull request title, a changelog or a release, follow
  [`compose-commit`](.agents/skills/compose-commit/SKILL.md). Never add co-authors or mentions of an AI.

```sh
blood check                              # types and rules of the language
blood lint
blood test --release --timeout 120       # all the tests
blood build --release -o out/apheresis   # add .exe on Windows
```

## Architecture: the repository is divided by function

Each file is in one part, and dependencies go in one direction.

| Folder | Function | Can use |
| --- | --- | --- |
| `src/core/` | Reusable calculations and types that never touch the system | only `core` |
| `src/logic/` | Files, database and network | `core` |
| `src/bridge/` | Messages and workers that connect `logic` and `ui` | `core`, `logic` |
| `src/ui/` | The visible part: texts, state, actions and views | `core` and the messages of `bridge` |
| `src/main.blood`, `src/mac.blood` | Connects the parts at startup. On macOS, connects the window with the menus and bars of the system | everything |
| `native/` | C and Objective-C code that is necessary for the operating system | nothing |
| `tests/` | All the tests, in the same folders as `src/` | the code under test |

- **`core` asks nothing of the system.** It receives data and returns data. Thus its functions have no `needs`.
- **The window does not do the work.** `ui` sends a message to `bridge` and draws the answer. `logic` does not know the
  messages or the window.
- **Write it once.** Put shared code in `core` if it is a calculation, and in `logic` if it touches the system. Paths,
  text, bytes and errors are in `src/core/base/`. Files are in `src/logic/system/`.
- **One file, one responsibility.** If the name does not describe all the contents of the file, divide the file.
- **Tests stay out of the code.** Put the tests of `src/x/y/z.blood` in `tests/x/`, in a file with a name that ends in
  `_tests.blood`. That file declares the same `namespace`. Put shared helpers in `tests/support/`.
- `tests/architecture_tests.blood` does a check of some of these rules. If it fails, change the code, not the test.

## Albums

- An album is a folder, `<name>.apheresis`. It is adjacent to the photos, unless the user selected a different place.
- The album folder contains `album.sqlite`, `previews.sqlite`, `hd/`, `cache/` and `meta/`.
- `src/logic/album/container.blood` decides the name of the album folder. It also finds the photos again when the album
  and the photos move together.
- The program never looks for photos in an album folder.
- If the user imported a folder before, the program opens its album or makes another album. The user makes that
  decision.
- Albums of earlier versions stay in the data folder, and the program can open them.
- Edits wait in `pending_writes` from the first change. *Save* writes them in `<photo>.<extension>.xmp`.

## Previews

- `previews.sqlite` holds the visible metadata, a small picture and the thumbnail of each photo. The key is the path,
  size and date of the file. Thus the program reads again only a changed photo.
- The import reads **the first 256 KB** of each photo (`src/logic/photo/source.blood`). They contain the EXIF and the
  small picture of the camera. It reads more only when these data are missing. Groups use that picture.
- The program makes good thumbnails later: first the thumbnails on the screen, then the others.
- Each file has one open connection, and the workers share it (`PreviewFile` in a `std.sync.Mutex`). The reason is that
  on Windows the writer locks the file.
- Only these operations read the full original:
  - to compare photos
  - to crop a photo
  - to make the HD copies
  - to save metadata in the file
  - to read a HEIC
  - to find exact copies, when the size and the capture date are the same.
- You can delete `previews.sqlite` and the `cache/` folder. The program makes them again. When the program makes the
  previews again, it preserves photos, stars, edits and group corrections.

## Formats

- The formats are `.jpg`, `.jpeg`, `.png`, `.webp`, `.heic`, `.heif`, `.arw`, `.nef` and `.dng`. Only
  `src/logic/photo/source.blood` reads an original to import it.
- **RAW:** the cards show the JPEG that the camera put in the file. To compare and to crop, the program develops the
  data of the sensor (`src/core/raw/`, all in Blood). The program learns the colors from the JPEG of the camera, or gets
  them from the matrix of a DNG. When the program cannot read the data, the biggest JPEG is the photo. The High
  Efficiency files of Nikon are an example.
- **HEIC:** the system decodes it (`native/*/heic.*`). macOS uses ImageIO. Windows uses WIC with the HEIF and HEVC
  extensions. Linux uses `libheif`, and the program loads it only when it is necessary. Without a decoder, the card
  tells the user what to install.

## HD copies and settings

- The first load uses thumbnails. Then, if HD is on, `src/bridge/hd_worker.blood` makes JPEG copies. It starts with the
  photos on the screen.
- The copies are in `hd/<percent>-<screen>/`, in the album. You can delete that folder, and the program makes it again.
- The copies are only for the cards. The grid has two columns or more. Thus 100 % is half the width of the monitor: 1920
  pixels on a 4K monitor and 3840 on an 8K monitor. The user can decrease the value to 40 %, in steps of 10.
- The comparison always shows the original, and makes no copy of it.
- The program holds the settings as preferences (`src/ui/state/prefs.blood`). It asks for the language only when there
  is no data.
- Settings offers only engines that exist: Direct3D 12 on Windows (card or processor), Vulkan on Linux and Metal on
  macOS. The processor always decodes the photos.

## AI services

- `src/core/decision/services.blood` lists the services: Claude, Claude Code, OpenAI, Gemini, DeepSeek, OpenRouter, LM
  Studio and all other servers that answer as OpenAI does. They receive measured signals as text, never the photos.
- **A key is only in the keyring of the system** (`native/*/keys.*`): Credential Manager, Keychain or Secret Service.
  Never write a key in a file, a log, a test or an error message.
- Claude Code starts the program of the user without tools, servers or notes (`src/logic/decision/claude_code.blood`).
  Do not change this. With them, one question cost three thousand times more.
- Do not do a test with the key or the account of the user before you ask the user. A question can cost money.

## Window

- All the items that the user can click use `clickable`, which also gives them the hand cursor.
- Icons must exist in the table of the `ui` package for each system. If an icon is missing, the program draws a dot and
  gives no error.
- The active photo is always a visible photo. `State.refresh` keeps this condition true.
- Write a text that counts as `one|many` in `src/ui/texts.blood`. Errors go to the user in the language of the window.
- Documents, comments and names are in English (STE). Only the texts of the window, the installers and the README have
  the two languages, and the Spanish is ETS. The rules are in [`docs/language.md`](docs/language.md).
- Colors come from `s.look`. `src/ui/state/palette.blood` makes it from the theme, the accent color and the contrast. Do
  not write a color in a view, except `WHITE` on a photo. `tests/ui/look_tests.blood` measures the contrast.
- Put the buttons of a dialog in the foot of `modal_with`. Thus they stay visible in a small window.

## macOS

- The Mac window follows the guide of Apple, and `docs/design/ui-guide.md` tells how. Views ask `s.look.mac`. Thus a
  test can draw the two looks on all systems. Do not add a control of our own where macOS has one.
- `src/ui/native/` writes the menus, the toolbar and the lists as text. `src/mac.blood` sends them when they change, and
  `native/macos/` makes the real ones. The answer is the number of an entry, which is again a message of `ui`.
- A new action of the program must also have an entry in `src/ui/native/menu_bar.blood`.
- `native/macos/bundle/make_app.sh` makes `Apheresis.app` on a Mac, with its icon.

## Installers

| System | Script | Result |
| --- | --- | --- |
| Windows | `native/windows/installer/make_installer.sh` | `Apheresis-windows-setup.exe`, for one user, without administrator |
| macOS | `native/macos/installer/make_pkg.sh` | `Apheresis-macos-arm64.pkg` |
| Ubuntu, Debian, Arch | `native/linux/make_packages.sh` | a `.deb`, a `.pkg.tar.zst`, and the last one with a graphical installer |

- The installers get the version from `package.blood`. The uninstall operation never touches albums, photos or settings.
- Publish a version only after you installed it and used it in the window of each system.

## Crop and rename

- The crop operation makes JPEG copies in the folder that the user selects. It never writes over an original or any
  other file.
- The rename operation moves the RAW, the JPEG and the XMP files of a shot together, or none of them. It never
  overwrites a file, and the user can undo it. Test it only with copies.
