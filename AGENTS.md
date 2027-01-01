# AGENTS.md: Apheresis (photo review)

The only source of working instructions for this project. OpenCode and Cursor read it directly, and
`.claude/CLAUDE.md` is a symbolic link to it (at the repository root, that link stops Blood from building
on Linux and macOS). Edit only this file, and do not copy its contents to others.

| Document | Contents |
| --- | --- |
| [`docs/human-legibility.md`](docs/human-legibility.md) | **How code is written here. Read it before changing code.** |
| [`odd/tasks/photo-culling.md`](odd/tasks/photo-culling.md) | Product requirements, tasks and log of evidence |
| [`docs/design/ui-guide.md`](docs/design/ui-guide.md) | Visual guide |
| [`odd/qa/user-view.md`](odd/qa/user-view.md) | Every requested feature and edge case, tested as a user |
| [`.agents/skills/`](.agents/skills/) | Skills shared by all the agents. `.claude/skills/` only points to them |

## Rules that are never relaxed

These win over everything else in this file.

- Never overwrite manual stars or discards when photos are analysed again.
- Never write metadata without conflict detection.
- Never use the modification date as the capture date.
- Never load RAW files (ARW, NEF, DNG) in a webview. Announce support for a camera variant only after checking
  it with real files.
- Preserve the user's photos: copy or organise them only with express authorization, and never delete them.
- An uninterpretable gate verdict is a technical blocker. Never report it as PASS.

## How to work

- **Act.** When the goal, the next step and the authorization are clear, do it. Ask only if a missing fact
  blocks progress, if evidence cannot decide between materially different options, or if an irreversible
  action lacks authorization. Meanwhile, continue with the independent work.
- **Keep it simple.** Make the smallest change that solves the problem and meets the acceptance criteria.
  Widen the scope only when a concrete requirement forces it. Record independent findings separately.
- **Do not overengineer.** Add no layer, framework, migration or process the problem does not need. Do not
  repeat checks already accepted unless the change invalidates them.
- **Reuse.** Use the existing functions, contracts and tools. Avoid two solutions to one problem.
- **Make it work first,** with the minimum tests that prove the change. This never justifies skipping
  security, data integrity or a mandatory check.
- **Finish.** Verify the observable result, not only the diff. If something external blocks you, report the
  exact error, what is done and the next executable step.
- **Respect the work of others.** Review the index and the working tree before a commit, and include only
  the authorized scope.

Tests and delivery:

- TDD is not mandatory, by explicit choice of the user. Each task needs proportional functional checks,
  with the evidence in `odd/tasks/photo-culling.md`. A task is checked off only with observed evidence.
- Delivery is `single-pr`, on the current feature branch. Each commit is one unit of work with a
  Conventional Commits message. Before you write a commit message, a pull request title, a changelog or a release, follow
  [`compose-commit`](.agents/skills/compose-commit/SKILL.md). Never add co-authors or mentions of an AI.

```sh
blood check                              # types and rules of the language
blood lint
blood test --release --timeout 120       # all the tests
blood build --release -o out/apheresis   # add .exe on Windows
```

## Architecture: the repository is divided by function

Each file belongs to one part, and dependencies go in one direction.

| Folder | Function | May use |
| --- | --- | --- |
| `src/core/` | Reusable calculations and types that never touch the system | only `core` |
| `src/logic/` | Files, database and network | `core` |
| `src/bridge/` | Messages and workers that connect `logic` and `ui` | `core`, `logic` |
| `src/ui/` | What is seen: texts, state, actions and views | `core` and the messages of `bridge` |
| `src/main.blood`, `src/mac.blood` | Joins the parts at startup; on macOS, joins the window with the menus and bars of the system | everything |
| `native/` | C and Objective-C code the operating system requires | nothing |
| `tests/` | All the tests, in the same folders as `src/` | what they test |

- **`core` asks nothing of the system.** It receives data and returns data, so its functions have no `needs`.
- **The window does not do the work.** `ui` sends a message to `bridge` and draws the answer. `logic` knows
  neither the messages nor the window.
- **Write it once.** Shared code goes in `core` if it is a calculation, and in `logic` if it touches the
  system. Paths, text, bytes and errors are in `src/core/base/`; files, in `src/logic/system/`.
- **One file, one responsibility.** If the name no longer describes all its contents, split the file.
- **Tests stay out of the code.** Those of `src/x/y/z.blood` go in `tests/x/`, in a file that ends in
  `_tests.blood` and declares the same `namespace`. Shared helpers go in `tests/support/`.
- `tests/architecture_tests.blood` checks part of these rules. If it fails, change the code, not the test.

## Albums

- An album is a folder, `<name>.apheresis`, beside the photos unless the user chose another place. It holds
  `album.sqlite`, `previews.sqlite`, `hd/`, `cache/` and `meta/`. `src/logic/album/container.blood` decides its
  name and finds the photos again when both move together.
- The program never looks for photos inside an album folder.
- A folder imported before opens its album or makes another one; that is the decision of the user.
- Albums of earlier versions stay in the data folder and still open.
- Edits wait in `pending_writes` from the first change. *Save* writes them in `<photo>.<extension>.xmp`.

## Previews

- `previews.sqlite` keeps, for each photo, the visible metadata, a small picture and the thumbnail. The key is the
  path, size and date of the file, so only a changed photo is read again.
- Importing reads **the first 256 KB** of each photo (`src/logic/photo/source.blood`), which contain the EXIF
  and the small picture of the camera. It reads more only when they are missing. Groups use that picture.
- Good thumbnails are built later: first the ones on screen, then the rest.
- Each file has one open connection, shared by the workers (`PreviewFile` in a `std.sync.Mutex`), because on
  Windows whoever writes locks the file.
- Only these read the whole original: comparing, cropping, making the HD copies, saving metadata inside the file,
  reading a HEIC, and the search for exact copies, when size and capture date match.
- `previews.sqlite` and the `cache/` folder can be deleted and are built again. Regenerating previews
  keeps photos, stars, edits and group corrections.

## Formats

- `.jpg`, `.jpeg`, `.png`, `.webp`, `.heic`, `.heif`, `.arw`, `.nef` and `.dng`. Only `src/logic/photo/source.blood` reads an
  original to import it.
- **RAW:** the cards show the JPEG that the camera left inside. Comparing and cropping develop the sensor data
  (`src/core/raw/`, all in Blood). The colours are learnt from the JPEG of the camera, or come from the matrix of a DNG. When the
  data cannot be read, as with the High Efficiency files of Nikon, the biggest JPEG is the photo.
- **HEIC:** the system decodes it (`native/*/heic.*`): ImageIO on macOS, WIC on Windows with the HEIF and HEVC extensions, and
  `libheif` on Linux, loaded only when it is needed. Without a decoder, the card says what to install.

## HD copies and settings

- The first load uses thumbnails. Then, with HD on, `src/bridge/hd_worker.blood` creates JPEG copies in
  `hd/<percent>-<screen>/`, inside the album, starting with the photos on screen. The folder can be deleted and is built again.
- The copies are only for the cards. The grid has two columns or more, so 100 % is half the width of the monitor: 1920
  pixels on a 4K one and 3840 on an 8K one. The user can go down to 40 %, in steps of 10.
- Comparing always shows the original, and makes no copy of it.
- Settings are kept as preferences (`src/ui/state/prefs.blood`). The language is asked only when there is no
  data yet.
- Settings offers only engines that exist: Direct3D 12 on Windows (card or processor), Vulkan on Linux and
  Metal on macOS. Photos are always decoded by the processor.

## AI services

- `src/core/decision/services.blood` lists them: Claude, Claude Code, OpenAI, Gemini, DeepSeek, OpenRouter, LM Studio and any
  other server that answers as OpenAI does. They receive measured signals as text, never the photos.
- **A key lives only in the keyring of the system** (`native/*/keys.*`): Credential Manager, Keychain or Secret Service. Never
  write one in a file, a log, a test or a message of an error.
- Claude Code runs the program of the user without tools, servers or notes (`src/logic/decision/claude_code.blood`). Keep it so:
  with them, one question cost three thousand times more.
- Do not test with the key or the account of the user without asking first. A question can cost money.

## Window

- Anything that can be clicked uses `clickable`, which also gives it the hand cursor. Icons must exist in the table of
  the `ui` package for each system: a missing one is drawn as a dot, without an error.
- The active photo is always one in sight. `State.refresh` keeps that true.
- A text that counts is written `one|many` in `src/ui/texts.blood`. Errors reach the user in the language of the window.
- Documents, comments and names are in English. Only the texts of the window are in both languages, and the README,
  which has an English part and then a Spanish one.
- Colours come from `s.look`, which `src/ui/state/palette.blood` builds from the theme, the accent colour and the contrast.
  Write no colour in a view, except `WHITE` over a photo. `tests/ui/look_tests.blood` measures the contrast.
- Put the buttons of a dialog in the foot of `modal_with`, so that they stay in sight in a small window.

## macOS

- The Mac window follows the guide of Apple; `docs/design/ui-guide.md` says how. Views ask `s.look.mac`, so a test can
  draw both looks on any system. Do not add a control of our own where macOS has one.
- `src/ui/native/` writes the menus, the toolbar and the lists as text, `src/mac.blood` sends them when they change,
  and `native/macos/` builds the real ones. The answer is the number of an entry, which is again a message of `ui`.
- A new action of the program also needs its entry in `src/ui/native/menu_bar.blood`.
- `native/macos/bundle/make_app.sh` makes `Apheresis.app` on a Mac, with its icon.

## Installers

| System | Script | Result |
| --- | --- | --- |
| Windows | `native/windows/installer/make_installer.sh` | `Apheresis-windows-setup.exe`, for one user, without administrator |
| macOS | `native/macos/installer/make_pkg.sh` | `Apheresis-macos-arm64.pkg` |
| Ubuntu, Debian, Arch | `native/linux/make_packages.sh` | a `.deb`, a `.pkg.tar.zst`, and the last one with a graphical installer |

- They take the version from `package.blood`. Uninstalling never touches albums, photos or settings.
- Publish a version only after it was installed and used in the window of each system.

## Crop and rename

- Cropping creates JPEG copies in the folder the user chooses. It never writes over an original or any other
  file.
- Renaming moves the RAW, the JPEG and the XMP files of a shot together, or none of them. It never
  overwrites a file and can be undone. Test it only with copies.
