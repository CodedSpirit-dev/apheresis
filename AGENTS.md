# AGENTS.md: Apheresis (photo review)

The only source of working instructions for this project. OpenCode and Cursor read it directly, and
`.claude/CLAUDE.md` is a symbolic link to it (at the repository root, that link stops Blood from building
on Linux and macOS). Edit only this file, and do not copy its contents to others.

| Document | Contents |
| --- | --- |
| [`docs/human-legibility.md`](docs/human-legibility.md) | **How code is written here. Read it before changing code.** |
| [`odd/tasks/photo-culling.md`](odd/tasks/photo-culling.md) | Product requirements, tasks and log of evidence |
| [`docs/design/ui-guide.md`](docs/design/ui-guide.md) | Visual guide |
| [`.agents/skills/`](.agents/skills/) | Skills shared by all the agents. `.claude/skills/` only points to them |

## Rules that are never relaxed

These win over everything else in this file.

- Never overwrite manual stars or discards when photos are analysed again.
- Never write metadata without conflict detection.
- Never use the modification date as the capture date.
- Never load RAW files (ARW, NEF) in a webview. Announce support for a camera variant only after checking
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
| `src/main.blood` | Joins the parts at startup | everything |
| `native/` | C code the operating system requires | nothing |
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

## Previews

- Each album has a file `<album>.apheresis` (SQLite) where the user chose. For each photo it keeps the
  visible metadata, a small picture and the thumbnail. The key is the path, size and date of the file, so
  only a changed photo is read again.
- Importing reads **the first 256 KB** of each photo (`src/logic/photo/source.blood`), which contain the EXIF
  and the small picture of the camera. It reads more only when they are missing. Groups use that picture.
- Good thumbnails are built later: first the ones on screen, then the rest.
- Each file has one open connection, shared by the workers (`PreviewFile` in a `std.sync.Mutex`), because on
  Windows whoever writes locks the file.
- Only these read the whole original: cropping, saving metadata inside the file, the HD copies and
  comparison described below, and the search for exact copies, when size and capture date match.
- The file and the `cache/` folder of the album can be deleted and are built again. Regenerating previews
  keeps photos, stars, edits and group corrections.

## HD copies and settings

- The first load uses thumbnails. Then, with HD on, `src/bridge/hd_worker.blood` creates JPEG copies in
  `<album>.apheresis-hd/<percent>-<screen>/`, next to the previews file, starting with the photos on screen.
  The folder can be deleted and is built again.
- The percentage (40 to 100, in steps of 10) is a limit. A copy is never larger than the long side of the
  monitor, and each photo is decoded only with the pixels it occupies. Comparison reads the original only
  when the zoom exceeds the copy or HD is off.
- Settings are kept as preferences (`src/ui/state/prefs.blood`). The language is asked only when there is no
  data yet.
- Settings offers only engines that exist: Direct3D 12 on Windows (card or processor), Vulkan on Linux and
  Metal on macOS. Photos are always decoded by the processor.

## Crop and rename

- Cropping creates JPEG copies in the folder the user chooses. It never writes over an original or any other
  file.
- Renaming moves the RAW, the JPEG and the XMP files of a shot together, or none of them. It never
  overwrites a file and can be undone. Test it only with copies.
