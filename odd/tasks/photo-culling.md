# photo-culling: Photo Session Review (Apheresis)

- **Feature ID:** `photo-culling`
- **Document created:** 2026-09-23, before the first code change (ODD step 5).
- **Delivery branch:** `feat/photo-culling` (`single-pr` strategy). The Blood implementation is developed on `feat/blood-rewrite`.
- **Overall status:** IN PROGRESS. Open items are listed under [Open items](#open-items).
- **Current implementation:** Blood 0.0.29, in `src/`, `tests/` and `native/`.

**Reading notes**

- The product has been named **Apheresis** since 2026-12-30. Its previous name was Frame; references to `frame-core`, `frame-app` and `Frame.app` are historical.
- The Tauri 2, Vue 3, TypeScript and Rust implementation was removed on 2026-12-29. References to `crates/`, `src-tauri/`, `blood/` and to `.vue` or `.ts` files in `src/` are historical. That code and the captures in `docs/evidence/native-2026-10-27/` are available in commit `df9eba2`.
- Commit hashes in this document refer to the private history before version 0.0.1. They are not in the public repository.
- A completed status requires observed evidence. It is neither an approval nor a review receipt.
- Evidence dated before 2026-12-28 was obtained with the previous implementation.
- Task identifiers T01 to T14 are original. Identifiers T15 to T23 were assigned when this document was restructured on 2026-12-31, to cover work that was previously recorded only in the progress log.

## Context

**Objective.** Provide a desktop application to review photo sessions: import photos in place, group them by perceived similarity, compare 2 to 4 photos, record decisions with 0 to 5 stars and selection states, and persist all decisions between sessions, with optional XMP exchange.

**Problem.** Burst photography produces photos of the same subject whose background and framing are approximately 60 to 80 % alike, while pose, expression, motion and focus differ. These photos must be reviewed together. Similarity is perceptual; it is not pixel equality. Manual review must work without remote services and without destroying existing ratings.

**Rationale.** Pre-selection is the main bottleneck in the photographic workflow. Existing tools lack user-controlled grouping by framing, lack independent ratings per album, or write metadata without conflict detection.

**Out of scope.** RAW development instructions, retouching, silent synchronization of ratings between albums, mandatory remote services, and detection of eyes or pose without a visual method tested on animals. Pixel cropping and crop export were originally out of scope; S17 supersedes that exclusion.

## Specs

### S1. Platforms and technology

- S1.1 The application must be written in Blood. The only permitted exception is C code in `native/` that the operating system requires.
- S1.2 The application must build and run on Windows, macOS (Apple silicon) and Linux (Ubuntu, Debian and the family of Arch Linux).
- S1.3 The application must not require Python, ExifTool or LibRaw to be installed globally.
- S1.4 The repository must be divided by function, with dependencies in one direction only:

  | Part | Responsibility | May depend on |
  | --- | --- | --- |
  | `src/core/` | Reusable types and computation without system access | `core` |
  | `src/logic/` | Files, database and network | `core` |
  | `src/bridge/` | Messages and background workers | `core`, `logic` |
  | `src/ui/` | Texts, state, actions and views | `core`, and the messages of `bridge` |
  | `src/main.blood` | Assembly at startup | all parts |
  | `tests/` | All tests, in the same folder layout as `src/` | the code under test |

- S1.5 `tests/architecture_tests.blood` must pass. It verifies part of S1.4.

### S2. Import

- S2.1 The application must import folders in place, with optional recursion. It must not move or copy the originals.
- S2.2 It must recognize ARW, NEF, JPG, JPEG, PNG and WEBP. JPG and JPEG must be one single filter option.
- S2.3 Photo identity must be the registered root plus the relative path. Photos with the same name in different folders must remain separate.
- S2.4 Re-import must be idempotent: it must not create duplicates or lose data.
- S2.5 Photos on a disconnected disk must be marked as absent, with their history retained. Folders must be relinkable.
- S2.6 A damaged or unreadable file must produce a visible error for that file, and the remaining files must continue.
- S2.7 Apple photo libraries (`*.photoslibrary`) must be skipped, because they contain internal copies.

### S3. Albums and persistence

- S3.1 Each album must be a folder with a stable UUID and its own physically independent `album.sqlite`. A single global table with an `album_id` column must not be used.
- S3.2 The global registry must contain only locations, names and preferences.
- S3.3 Each database must support migrations, transactions and foreign keys.
- S3.4 Backups must be consistent. A `.sqlite` file with an active WAL must not be copied directly.
- S3.5 An album must be locked against concurrent use by another process. The failure of one album must not prevent other albums from opening.
- S3.6 The album logic must support open, create, rename, close, back up and restore. The menu opens, creates and lists albums (S24); it does not expose rename, back up or restore.

### S4. EXIF metadata

- S4.1 The application must read the capture date and time, including fractions of a second and the time zone when present. A missing time zone must be reported as unknown.
- S4.2 The file modification date must never be presented as the capture date. The origin of any alternative date must be declared.
- S4.3 It must read manufacturer, camera model, lens, ISO, aperture, exposure, dimensions and format, and it must retain both the original and the normalized value.
- S4.4 Absent values must be displayed as "No data" and must be filterable.

### S5. Previews and thumbnails

- S5.1 ARW, NEF and DNG previews must come from an embedded JPEG when there is one. Full RAW files must not be loaded into the view layer.
- S5.2 EXIF orientation must be applied to every displayed or analyzed image.
- S5.3 Metrics obtained at different resolutions, scales or treatments must not be compared. The provenance of each metric must be recorded.
- S5.4 Thumbnails must be invalidated when the file or the thumbnail version changes.
- S5.5 The large view must support focus inspection at 100 %, and its percentage must refer to real pixels of the displayed source.
- S5.6 Support for a camera variant must be announced only after verification with real files. RAW development is specified in S30.

### S6. Ratings, discards and history

- S6.1 Ratings must be integers from 0 to 5, where 0 means unrated. The reviewed mark must be independent of the rating.
- S6.2 The selection state must be pending, selected or discarded. It must be reversible, and it must not delete or move files.
- S6.3 A value must be shown as saved only after the write is confirmed. Persistence errors must be visible.
- S6.4 Undo, redo and multiple selection must be supported.
- S6.5 Keys 0 to 5 must set stars, X must discard, Cmd/Ctrl+Z must undo, and the arrow keys must navigate outside the active viewer. Shortcuts must not intercept typing in text fields.
- S6.6 Re-analysis must never overwrite manual ratings or discards.
- S6.7 The same photo must be able to hold different values in different albums.

### S7. Similarity grouping

- S7.1 Grouping must run locally and combine a perceptual hash, framing signals and time proximity. Photos without EXIF must not be excluded because of their date.
- S7.2 Membership must be evaluated against the whole group. Chained merging must not occur.
- S7.3 Large libraries must not require comparison of every pair of photos.
- S7.4 The similarity control must range from 0 to 100 %, start at 75 %, be stored per album, respond while it is dragged, reuse descriptors and discard outdated results.
- S7.5 The similarity value must be documented as a visual index. It must not be presented as a percentage of equal pixels, and 100 % must not replace exact-duplicate detection.
- S7.6 Exact duplicates must be detected by content hash.
- S7.7 Groups must have a persistent identity, a cover and members. Manual split, merge and move operations must survive re-analysis.
- S7.8 RAW and JPEG pairs must be identified by several signals and shown as linked. Their ratings must be independent by default, with an explicit synchronization option.

### S8. Main window and filters

- S8.1 The window must use a dark theme and follow `docs/design/ui-guide.md`. The guide prevails on visual conflicts; this document prevails on semantics.
- S8.2 The window title must be exactly "Apheresis".
- S8.3 The grid must be virtualized and must remain usable while previews and analysis are running.
- S8.4 The filters must cover camera, lens, stars, ISO, aperture, shutter speed, capture date and file format. The star filter is defined in S8.7; the other seven must be menus.
- S8.5 A click must replace the selected value; Ctrl/Cmd+click must add or remove a value and keep the menu open. Values within one field must combine with OR, and fields must combine with AND. Numeric options must be sorted numerically.
- S8.6 Quick views must cover unreviewed, reviewed, grouped, ungrouped and exact-duplicate photos, plus the source folder. Filters must not change the persisted composition of groups. A partially visible group must display its visible and total counts.
- S8.7 The star filter must offer all photos, photos with stars, photos without stars, and each rating from 1 to 5. Each option must display its photo count.
- S8.8 The grouped view must show every present photo that belongs to a group with at least two present photos. Groups with fewer than two present photos must be treated as ungrouped.
- S8.9 A change of filter must move the grid to its first photo. The header must display the visible and total counts, the active filters and a control that clears all of them.
- S8.10 A filter with zero results must keep its selection. Filters must be stored per album.

### S9. Comparison

- S9.1 The comparison must accept 2 to 4 photos of different resolutions and orientations.
- S9.2 The toolbar must contain, in this order: link views, crop preview, reset view.
- S9.3 Link must be a single icon toggle, active by default, that controls zoom and pan together. When active, zoom and drag must apply to all photos by normalized coordinates, with limits per photo.
- S9.4 When inactive, each photo must keep its own zoom and position, and the toolbar zoom must apply only to the active photo. Unlinking must not move the views. Relinking must use the active photo as the reference.
- S9.5 The zoom controls must be a slider with percentage, reduce and enlarge buttons, and reset. The label must distinguish fit-to-window from real pixels.
- S9.6 A contextual help line must describe the current mode. The mode must not be conveyed only by color or icon.
- S9.7 Dragging must pan without moving files or selecting text, and it must end correctly when the pointer is released outside the window. Pointer zoom must keep the point under the cursor fixed.

### S10. Menus and crop preview

- S10.1 The top menus must be mutually exclusive and must close on action, outside click or Escape, with focus returned.
- S10.2 The crop preview must offer: no crop; square 1:1; vertical 4:5, 3:4, 2:3, 9:16; horizontal 5:4, 4:3, 3:2, 16:9. Only one ratio may be active, and the menu must indicate it.
- S10.3 The preview must display an exact frame, a translucent mask outside it and a rule-of-thirds guide, computed on the oriented photo. It must not stretch, rotate or generate pixels, and it must not present empty areas as valid.
- S10.4 The frame must remain fixed while the photo moves behind it. Reset must return all photos to no crop without changing the link state, ratings or metadata.
- S10.5 The preview must not write image files, EXIF or XMP, and it must not create pending metadata writes.
- S10.6 The ratio preview must be available in the grid for all photos or only for marked photos.

### S11. Suggestions (DecisionProvider)

- S11.1 The `DecisionProvider` contract must be separate from visual analysis and must receive only text and structured evidence. It must not be described as having vision.
- S11.2 The signals must cover composition similarity, time difference, subject sharpness, motion and exposure, with "unknown" when a signal is not reliable. Background sharpness must not outweigh an unfocused subject.
- S11.3 Suggestions must include a reason, be separate from the user rating, and be applied only after explicit acceptance. The provider must abstain when evidence is missing.
- S11.4 Each round must respect the option limit of the provider (at most 20 options).
- S11.5 Import, grouping and rating must work without a provider. Inference errors must not block manual review.
- S11.6 Model downloads must display size and progress. The window must disclose the data sent to a remote provider. Credentials must be kept outside the catalog and the code.

### S12. Metadata editing and export

- S12.1 The editor must support stars, title, description, keywords, author, copyright and explicit capture-date correction, for one photo or a selection. Original values and user changes must be stored separately.
- S12.2 Batch editing must provide keep, replace, add and clear modes per field.
- S12.3 Destinations must be the private album metadata, an XMP sidecar next to the photo, and embedded metadata for JPG/JPEG, PNG and WEBP. ARW and NEF must use sidecars only.
- S12.4 Every write must be verified by reading it back, must preserve foreign blocks and namespaces, must not re-encode pixels, and must use a temporary file with atomic replacement.
- S12.5 A persistent queue must track pending, writing, saved, error and conflict states per photo and destination. An edit made during a write must remain pending.
- S12.6 `xmp:Rating` must round-trip, where 0 means unrated and −1 means rejected. A rejection must retain the previous rating in the catalog.
- S12.7 External changes and changes from another album must be detected as conflicts. They must never be overwritten or synchronized silently.
- S12.8 Files that share a base name, such as `foto.ARW` and `foto.JPG`, must not overwrite each other's sidecar.
- S12.9 Undo after an export must create a pending change and must not announce an external reversal before a new verified write.

### S13. Background work and distribution

- S13.1 Concurrency and memory must be bounded. Work must be cancellable and resumable, and cancellation must retain stored results.
- S13.2 Every result must carry the album identity. Results of another album must not be applied.
- S13.3 The package must find its dependencies outside the development environment, and distributed versions and licenses must be recorded.

### S14. Documentation

- S14.1 The documentation must state what works, what was tested with real photos, what is missing and where the commits are.

### S15. Fast loading and the previews file

- S15.1 Each album must store its previews in one SQLite file, `previews.sqlite`, inside the album folder (S24). A missing file must be built again without a question.
- S15.2 The key of a preview must be the path, size and date of the file. Reopening an album must load the stored previews and read only the changed photos.
- S15.3 Import must first read the first 256 KB of each photo and must read more only when the EXIF data or the embedded small image is missing.
- S15.4 Photos must appear, and grouping must progress, while the folder is still being discovered.
- S15.5 Sharp thumbnails must be generated afterwards, starting with the photos on screen.
- S15.6 Regenerating previews must not change photos, ratings, edits or group corrections.

### S16. Grid navigation and size

- S16.1 Vertical scroll bars must be visible at the right side of the content they move, both in the grid and in the side panel.
- S16.2 The horizontal scroll bar must share the bottom strip with the photo-size control.
- S16.3 The photo on screen must be retained when the size changes or new groups arrive.
- S16.4 The side panel must scroll vertically.
- S16.5 The wheel with Alt (Option on macOS) must move the grid sideways.
- S16.6 A notched wheel must move smoothly and stop softly. A trackpad must follow the fingers.

### S17. Crop export

- S17.1 Crop must create JPEG copies in one or several ratios, in a folder chosen by the user.
- S17.2 Crop must never overwrite an original or any other existing file.

### S18. Pattern-based rename

- S18.1 Batch rename must build names from pieces in braces, including album, date parts and photo number, with a preview before execution.
- S18.2 The RAW, JPEG and XMP files of one shot must be renamed together, or none of them.
- S18.3 Rename must never overwrite a file, and it must be reversible, including after a restart.

### S19. HD copies

- S19.1 The initial load must use thumbnails. HD copies must then be generated in the background, starting with the photos on screen, and must not delay the initial load.
- S19.2 The user must be able to turn HD on and off.
- S19.3 The user must be able to select the size of the copies from 40 % to 100 %, in steps of 10 %. 100 % must be the width of the biggest card of the grid, which is half the long side of the monitor: 1920 pixels on a 4K monitor and 3840 on an 8K one.
- S19.4 A copy must cover the biggest card at the selected percentage. It must never be larger than the original.
- S19.5 A photo must be decoded only at the resolution that it occupies on screen. The thumbnail must be used while it is sufficient.
- S19.6 A comparison and a crop must always show the original, and must not store copies of it.
- S19.7 Copies must be stored inside the album folder, in `hd/<percent>-<screen>/`. A change of the limit must remove the copies made for the previous limit.
- S19.8 The progress, the number of ready copies and their disk usage must be visible. The user must be able to delete the copies of an album when HD is off.

### S20. Settings

- S20.1 The top bar must provide a Settings section, also available with Ctrl+, that contains language, display and engine options.
- S20.2 The user must be able to select whether the window is drawn by the graphics card or by the processor. The dialog must name the graphics interface in use and state that the change applies at the next start.
- S20.3 The dialog must offer only engines that exist in the platform: Direct3D 12 on Windows, Vulkan on Linux and Metal on macOS. Blood 0.0.29 does not provide Vulkan on Windows.
- S20.4 The user must be able to select the processor usage for HD generation: low, normal or high. The dialog must state that photo decoding always uses the processor.
- S20.5 All settings must persist between sessions.
- S20.6 The user must be able to choose the theme (system, light or dark), the accent colour and the contrast (normal or high). The change must be seen at once.
- S20.7 Main and secondary text must keep a contrast of at least 4.5:1 in every theme, and of 7:1 in high contrast.

### S21. Language

- S21.1 The interface must be available in English and Spanish.
- S21.2 On the first run, when no application data exists, the application must ask for English, Spanish or the system language before any other dialog.
- S21.3 Installations with existing data must keep their current language and must not be asked.
- S21.4 The language must be changeable in Settings.

### S22. Data safety

- S22.1 User photos must be copied or reorganized only with explicit authorization, and they must never be deleted.
- S22.2 Tests must use copies of the photos and a temporary data folder.

### S23. Delivery process

- S23.1 Strict TDD is not required. Each task must have proportional functional checks with recorded evidence.
- S23.2 Delivery must follow the `single-pr` strategy with Conventional Commit work units.
- S23.3 A gate result that cannot be interpreted must be reported as a technical blocker and never as PASS.

### S24. New album and album folder

- S24.1 A new album must start with one card: folder of the photos, subfolders, number and size of the photos, name, and place of the album.
- S24.2 The album must be a folder, `<name>.apheresis`, with its database, previews, HD copies, cache and private metadata. Its default place must be the folder of the photos.
- S24.3 The album must be found again with its photos when the folder that holds both moves.
- S24.4 Importing a folder that has an album must ask whether to open it or to import the folder again. Importing again must create a separate album and must not change the first one.
- S24.5 The File menu must list the recent albums.
- S24.6 An album must not be created from a folder without photos.

### S25. Save button

- S25.1 A Save button must appear beside Compare only while there are changes that are not in the files of the photos, with their number. Ctrl+S must do the same.
- S25.2 Save must write the XMP sidecar of each changed photo, with the rules of S12. Any edit, not only stars, must count from the first time.

### S26. Filters on and off, and workspaces

- S26.1 An icon beside Filters must turn all of them on and off. Turned off, their values must be kept.
- S26.2 The user must be able to choose which filters the panel offers. A filter that is not offered must not hide photos.
- S26.3 View → Workspaces must open a list when the pointer goes over it, with the default view, the saved ones, save the current view, and return to the original.
- S26.4 A workspace must store which filters are offered and whether they are on. It must not store the chosen values, which belong to each album.

### S27. Language of the repository

- S27.1 Everything that is not text of the window must be in English. The README must have an English part followed by a Spanish part.

### S28. Native window on macOS

- S28.1 On macOS the window must follow the Human Interface Guidelines of Apple. `docs/design/ui-guide.md` records how.
- S28.2 Menu bar, toolbar, sidebar, lists, contextual menus and folder dialog must be those of the system, not drawings.
- S28.3 The accent colour must be the one of the user. Every action must be in the menu bar.
- S28.4 The program must be available as `Apheresis.app`, with its name and icon.
- S28.5 Windows and Linux must keep the look of the visual guide.

### S29. Window sizes

- S29.1 The window must be usable from 960 × 600 to the whole screen.
- S29.2 The buttons of a dialog must stay in sight at any size.

### S30. RAW and HEIC

- S30.1 Import must accept ARW, NEF, DNG, HEIC and HEIF.
- S30.2 Comparison and crop export must develop the sensor data of a RAW. When the data cannot be read, they must use the biggest embedded JPEG.
- S30.3 The colours must be learnt from the JPEG of the camera, or come from the matrix of the DNG. Development must not add controls.
- S30.4 HEIC must be decoded by the system. Without a decoder, the card must say what to install.
- S30.5 DNG, HEIC and HEIF must use sidecars only, as ARW and NEF do.

### S31. AI services

- S31.1 The user must be able to connect Claude, Claude Code, OpenAI, Gemini, DeepSeek, OpenRouter, LM Studio and any other server compatible with OpenAI.
- S31.2 Keys must be stored only in the keyring of the system. They must not be written to files or logs.
- S31.3 The dialog must check the connection and explain in the language of the window why it failed.
- S31.4 Claude Code must run without tools, servers or notes of the user.
- S31.5 The window must say what is sent and that a question can cost money.

### S32. Graphical installers

- S32.1 Windows, macOS, Ubuntu, Debian and the family of Arch Linux must each have a graphical installer.
- S32.2 The installers must show the licence or install it, create the menu entry and the icon, and allow uninstalling. Uninstalling must not touch albums, photos or settings.
- S32.3 A version must be published only after it was installed and used in the window of Ubuntu, Debian and CachyOS.

## Requested features

Every feature requested by the user is listed, with its specification and its user test, in
[`odd/qa/user-view.md`](../qa/user-view.md), from F1 to F35. That list also records the edge cases and the defects found.

## Tasks

The Route column identifies the current code. For T01 to T14, the original implementation is in the listed commits.

### T01 to T14: original plan

| ID | Task | Specs | Route | Status | Commit or evidence |
| --- | --- | --- | --- | --- | --- |
| T01 | Scaffolding and version verification | S1 | Historical: `src-tauri/`, `crates/frame-core` | Complete | `265d212`. 2026-09-23, macOS 27.2 arm64: `pnpm test` 7/7; `pnpm build` and `cargo test --workspace` passed; `pnpm tauri dev` compiled 351 units and ran |
| T01.1 | Executable workspace with frontend, shell and core library | S1 | Historical | Complete | See T01 |
| T01.2 | Base window with side panel and main area | S8.1 | Historical | Complete | See T01 |
| T02 | Albums with independent embedded SQLite | S3 | `src/logic/album/` | Complete | `45d8a13`. 14 `album::*` tests |
| T02.1 | Lightweight global registry | S3.2 | `src/logic/album/registry.blood` | Complete | See T02 |
| T02.2 | Album folder with UUID, `album.sqlite`, cache, `meta/`, migrations and foreign keys | S3.1, S3.3 | `src/logic/album/album.blood`, `db.blood` | Complete | See T02 |
| T02.3 | Open, create, rename, close, back up and restore | S3.4, S3.6 | `src/logic/album/album.blood` | Complete in logic; the Blood menu does not expose open, back up or restore | `VACUUM INTO` and restore tests |
| T02.4 | Lock between processes and isolation of failures | S3.5 | `src/logic/album/album.blood` | Complete | See T02 |
| T03 | Import of the five formats | S2 | `src/logic/album/importer.blood` | Complete | `f7b50ee`. 10 importer tests; real NEF from NIKON Z 8. ARW verified on 2026-10-27 (L16) |
| T03.1 | In-place indexing, relative paths and stable identity | S2.1, S2.3 | `src/logic/album/importer.blood` | Complete | See T03 |
| T03.2 | Format recognition, idempotence, absent state and relinking | S2.2, S2.4, S2.5 | `src/logic/album/importer.blood` | Complete | See T03 |
| T03.3 | Visible errors per file | S2.6 | `src/logic/album/importer.blood` | Complete | See T03 |
| T04 | EXIF metadata, original and normalized | S4 | `src/core/exif/` | Complete | `f7b50ee`. 6 EXIF tests plus 3 real NEF from NIKON Z 8 |
| T04.1 | Capture date, sub-seconds and time zone | S4.1, S4.2 | `src/core/exif/meta.blood` | Complete | Synthetic TIFF/EXIF with and without time zone |
| T04.2 | Camera, lens, ISO, aperture, exposure, dimensions and format | S4.3 | `src/core/exif/raw_values.blood` | Complete | Exposure formats `1/1000 s`, `1/2 s`, `2 s`, `1.6 s` |
| T04.3 | Absent values displayed and filterable | S4.4 | `src/core/view/filters.blood` | Complete | See T04 |
| T05 | Previews, RAW and thumbnails | S5 | `src/core/image/preview.blood`, `src/logic/photo/` | Complete; RAW development exists only in the previous implementation | 4 `preview::tests` with 3 real NEF; 34 `frame-core` tests; `2f6a940` |
| T05.1 | Embedded JPEG extraction and RAW development fallback | S5.1, S5.6 | `src/core/image/preview.blood` | Complete in the previous implementation; the fallback was not ported | `synthetic_dng_is_developed_into_an_image` (64×48 synthetic DNG, origin `raw-develop`); 4 real ARW developed |
| T05.2 | Orientation, sRGB conversion and provenance | S5.2, S5.3 | `src/core/image/pixels.blood` | Complete | Orientation 6 test; `preview_origin`, `source_width/height` |
| T05.3 | Versioned thumbnail cache and large view | S5.4, S5.5 | `src/logic/photo/previews.blood` | Complete | Cache invalidation tests; large view verified natively (L15) |
| T06 | Stars, discard and persistence | S6 | `src/logic/album/catalog.blood` | Complete | `f9d3c8d`. `catalog::tests` 8/8 |
| T06.1 | Ratings, reviewed mark and selection state | S6.1, S6.2 | `src/logic/album/catalog.blood` | Complete | See T06 |
| T06.2 | Confirmed saving, undo, redo and multiple selection | S6.3, S6.4 | `src/logic/album/catalog.blood` | Complete | See T06 |
| T06.3 | Keyboard shortcuts | S6.5 | `src/ui/view/shortcuts.blood` | Complete | `shortcuts.test.ts` 5/5 |
| T06.4 | Discarded view and selection actions | S6.2 | `src/ui/state/state.blood` | Complete | `views.test.ts` |
| T07 | Local similarity grouping | S7 | `src/core/grouping/`, `src/logic/grouping/` | Complete; quality calibration remains open | `bf62b1e`, `490d7c5`, `449ad9b`. `grouping::tests` 12/12; real evaluation in L12 |
| T07.1 | Exact duplicates, visual descriptor and time proximity | S7.1, S7.6 | `src/core/grouping/descriptor.blood` | Complete | See T07 |
| T07.2 | No chained merging and no comparison of all pairs | S7.2, S7.3 | `src/core/grouping/cluster.blood` | Complete | See T07 |
| T07.3 | Similarity control | S7.4 | `src/ui/view/side_panel.blood` | Complete | `latest.test.ts` |
| T07.4 | Persistent identity, cover and manual corrections | S7.7 | `src/logic/grouping/groups.blood` | Complete | See T07 |
| T07.5 | RAW and JPEG pairs | S7.8 | `src/logic/grouping/raw_pairs.blood` | Complete | See T07 |
| T07.6 | Documentation of the similarity measure | S7.5 | `docs/design/ui-guide.md` | Complete | See T07 |
| T08 | Grid, viewer, panel and filters | S8 | `src/ui/` | Complete | `filters.test.ts`, `Sidebar.test.ts`, `views.test.ts`, `latest.test.ts`, `LazyCell.test.ts`, `album::tests::analysis_settings_persist…` |
| T08.1 | Dark interface with album selector, virtualized grid, groups and metadata | S8.1, S8.3 | `src/ui/view/` | Complete | See T08 |
| T08.2 | Side panel order | S8.1 | `src/ui/view/side_panel.blood` | Complete | `Sidebar.test.ts` |
| T08.3 | Eight filters | S8.4, S8.5, S8.10 | `src/core/view/filters.blood` | Complete; the rating menu was replaced by the star filter (T21) | `filters.test.ts` |
| T08.4 | Complementary views | S8.6 | `src/ui/state/state.blood` | Complete | `views.test.ts` |
| T09 | Comparison of 2 to 4 photos | S9 | `src/core/view/compare.blood`, `src/ui/view/comparison.blood` | Complete | `70f68cd`, `8078ed7`, `4312a99`. `compare.test.ts` 9/9, `CompareView.test.ts` 5/5, `ComparePane.test.ts` 6/6; native verification in L15 |
| T09.1 | Toolbar order and link toggle | S9.2, S9.3 | `src/ui/view/comparison.blood` | Complete | See T09 |
| T09.2 | Linked zoom and pan | S9.3 | `src/core/view/compare.blood` | Complete | See T09 |
| T09.3 | Independent mode and active photo | S9.4 | `src/core/view/compare.blood` | Complete | See T09 |
| T09.4 | Zoom controls and percentage semantics | S9.5 | `src/ui/view/comparison.blood` | Complete | Native verification, L15 |
| T09.5 | Contextual help line | S9.6 | `src/ui/view/comparison.blood` | Complete | See T09 |
| T09.6 | Pan and zoom gestures | S9.7 | `src/ui/update/comparison.blood` | Complete | Native verification, L15 |
| T10 | Menus and crop preview | S10 | `src/ui/view/top_bar.blood`, `src/core/view/framing.blood` | Complete | `compare.test.ts`, `CompareView.test.ts`, `TopBar.test.ts` 4/4; native verification in L15 |
| T10.1 | Mutually exclusive menus | S10.1 | `src/ui/view/top_bar.blood` | Complete | Native verification, L15 |
| T10.2 | Single ratio selection | S10.2 | `src/ui/view/top_bar.blood` | Complete | Native verification, L15 |
| T10.3 | Crop button that shows only the active ratio | S10.2 | `src/ui/view/comparison.blood` | Complete | `CompareView.test.ts` |
| T10.4 | Exact frame, mask and thirds | S10.3 | `src/core/view/framing.blood` | Complete | Native verification, L15 |
| T10.5 | Combined frame, zoom, link and reset behavior | S10.4 | `src/ui/update/comparison.blood` | Complete | Native verification, L15 |
| T10.6 | Display-only operation | S10.5 | `src/ui/update/comparison.blood` | Complete | Native verification, L15 |
| T11 | DecisionProvider on structured evidence | S11 | `src/core/decision/`, `src/logic/decision/` | Complete with a local model; remote provider untested | `cbda10d`, `703a77f`, `ed08540`, `159003b`, `df9eba2`. `decision::*` 15/15, `models::tests` 4/4; L13, L14, L17 |
| T11.1 | Provider contract with local and remote providers | S11.1 | `src/logic/decision/provider.blood` | Complete; remote provider untested (no credentials) | See T11 |
| T11.2 | Measured signals | S11.2 | `src/core/image/signals.blood` | Complete | Synthetic images |
| T11.3 | Suggestions, abstention and acceptance | S11.3, S11.4 | `src/core/decision/decision.blood` | Complete | See T11 |
| T11.4 | Operation without a provider, downloads and disclosure | S11.5, S11.6 | `src/logic/decision/model_download.blood` | Complete in the previous implementation; real network use untested in Blood | L14 |
| T12 | Metadata editing and real writes | S12 | `src/core/metadata/`, `src/core/xmp/`, `src/logic/metadata/` | Complete | `5b61203`, `9c08079`, `16a1bd3`. 24 tests of `metadata_edit`, `export` and `xmp` |
| T12.1 | Individual and selection editor | S12.1 | `src/ui/view/editor.blood` | Complete | `metadataPatch.test.ts` 4/4 |
| T12.2 | Batch modes per field | S12.2 | `src/core/metadata/edit.blood` | Complete | See T12 |
| T12.3 | Save operations and destinations | S12.3 | `src/core/metadata/export.blood` | Complete | See T12 |
| T12.4 | Verified, atomic writes that preserve foreign data | S12.4 | `src/logic/metadata/export_writer.blood` | Complete; WEBP tested only without loss | `png_and_webp_embed_through_the_queue_…` |
| T12.5 | Persistent queue | S12.5 | `src/logic/metadata/export_queue.blood` | Complete | See T12 |
| T12.6 | XMP round trip, name collisions and conflicts | S12.6, S12.7, S12.8 | `src/logic/metadata/sidecar.blood` | Complete | `foto.ARW.xmp`, `foto.JPG.xmp` |
| T12.7 | Undo after export | S12.9 | `src/logic/metadata/edits.blood` | Complete | See T12 |
| T13 | Background work, packaging and distribution | S13 | `src/bridge/` | Partial | See T13.1 to T13.3 |
| T13.1 | Bounded, cancellable and resumable work | S13.1, S13.2 | `src/bridge/` | Complete | Cancellation and resume tests; events carry `albumId` |
| T13.2 | Typed commands with minimum permissions | S13.2 | Historical | Complete; not applicable to Blood | See L11 |
| T13.3 | Distributable package | S13.3 | Not implemented in Blood | **Incomplete** | Historical `Frame.app` (14 MB), signed ad hoc, without Developer ID or notarization |
| T14 | Documentation closure | S14 | `README.md`, `AGENTS.md`, this document | Complete | 2026-10-10 |
| T14.1 | README and honest status of evidence | S14.1 | `README.md` | Complete | See T14 |

### T15 to T30: Blood implementation and later requirements

| ID | Task | Specs | Route | Status | Commit or evidence |
| --- | --- | --- | --- | --- | --- |
| T15 | Rewrite in Blood 0.0.26 and removal of the previous implementation | S1.1 | `src/`, `native/` | Complete | `7cda55f` to `2ce4f01`, `d91b2ee`. `blood test --release` 81/81 (L18) |
| T16 | Repository division by function | S1.4, S1.5 | Whole repository | Complete | `a95e6f0`, `dc5f28f` |
| T17 | Work from previews and regenerate them on request | S15.6 | `src/logic/photo/` | Complete | `322dbdf` (L22) |
| T18 | Rename from Frame to Apheresis | S8.2 | Whole repository | Complete | `87de2b3`. `blood test --release` 92/92 (L23) |
| T19 | Ratio preview in the grid, crop export, pattern rename and Linux | S1.2, S10.6, S17, S18 | `src/core/image/crop.blood`, `src/logic/photo/crops.blood`, `src/core/naming/`, `src/logic/photo/rename.blood` | Complete on Windows; Linux folder selector and crop export from the window untested | `1bf1f46`, `5d334e8`, `95b6db7`. Linux (WSL) 116/116 (L24) |
| T20 | Fast load, previews file, scroll bars and photo size | S15, S16 | `src/logic/photo/ingest.blood`, `previews.blood`, `src/ui/state/scrolling.blood` | Complete | `5d334e8`, `95b6db7`. Windows 116/116 (L25) |
| T21 | Scroll bars at the right, window title, grouped view and star filter | S8.2, S8.7, S8.8, S8.9, S16.1 | `src/ui/view/scroll_bars.blood`, `star_filter.blood`, `src/ui/state/layout.blood` | Complete on Windows and macOS (L36); Linux untested | `53a2b13` (L26, L27) |
| T22 | HD copies generated in the background | S19 | `src/core/image/hd.blood`, `src/logic/photo/hd.blood`, `src/bridge/hd_worker.blood`, `src/ui/state/sharp.blood` | Complete on Windows and macOS (L36); Linux untested | `53a2b13` (L26, L28) |
| T23 | Settings, engine selection and first-run language | S20, S21 | `src/ui/view/settings.blood`, `src/ui/state/prefs.blood`, `native/windows/machine.c` | Complete on Windows and macOS (L36); Linux untested | `53a2b13` (L26, L29) |
| T24 | Code legibility rules, simplification of the code and `AGENTS.md` in English | S1.4 | `docs/human-legibility.md`, `AGENTS.md`, `src/`, `tests/architecture_tests.blood` | Complete on Windows and macOS (L36); Linux untested | `3890b88` (L30) |
| T25 | Side-panel scroll, Alt + wheel, filters on and off, album folder, new-album card, recent albums, Save button and workspaces | S16, S24, S25, S26 | `src/logic/album/container.blood`, `src/core/view/workspace.blood`, `src/ui/view/place.blood`, `workspaces.blood` | Complete on Windows and macOS (L36); Linux untested | `main` (L33) |
| T26 | Blood 0.0.29 and its new functions | S1.1, S16.6 | `package.blood`, `src/ui/state/gliding.blood`, `src/core/image/crop.blood` | Complete on Windows and macOS (L36); Linux untested | `main` (L34) |
| T27 | User tests of every feature and edge case, and correction of 12 defects | All | `odd/qa/user-view.md`, `src/ui/`, `src/logic/metadata/edits.blood` | Complete on Windows, with the open points listed there | `main` (L35) |
| T28 | Documents in English and bilingual README | S14, S27 | `README.md`, `docs/`, `fixtures/README.md` | Complete | `main` (L35) |
| T29 | Native window and `.app` on macOS | S28 | `native/macos/`, `src/mac.blood`, `src/ui/native/`, `src/ui/view/controls.blood`, `mac_settings.blood` | Complete on macOS with Apple silicon | `main` (L37) |
| T30 | Themes, accent colour, contrast and window sizes | S20.6, S20.7, S29 | `src/ui/state/palette.blood`, `src/ui/view/`, `native/` | Complete on Windows and macOS; Linux untested | `main` (L38) |

| T31 | HD copies of the size of the cards, and comparison with the original | S19 | `src/core/image/hd.blood`, `src/ui/state/sharp.blood` | Complete on Windows, macOS and Linux | `main` (L41) |
| T32 | RAW development and HEIC | S30 | `src/core/raw/`, `src/core/image/heic.blood`, `native/*/heic.*` | Complete on macOS and Linux. On Windows, HEIC pixels untested | `main` (L41) |
| T33 | Connection with AI services | S31 | `src/core/decision/services.blood`, `src/logic/decision/`, `src/ui/view/link.blood`, `native/*/keys.*` | Complete, with the limits of L41 | `main` (L41) |
| T34 | Graphical installers | S32 | `native/windows/installer/`, `native/macos/installer/`, `native/linux/` | Complete, without signatures | `main` (L41) |

### Open items

1. **Windows package (T13.3):** remove or include the `VCRUNTIME140.dll` dependency, and sign the program and its installer.
2. **Unverified in Blood:** model download, and suggestions of the services that need a key, which were only asked with a false key.
3. **Schema v2:** store the export hash and modification time as columns of `pending_writes`. They are currently stored in `album_info`.
4. **macOS:** sign and notarize the `.app` with an Apple developer account, and test Intel processors, full screen, VoiceOver and the folder dialog by hand.
5. **Linux:** test a real graphics card; the virtual machines draw with the processor.
6. **Grouping quality (T07):** calibrate the 0.5/0.30 weights with the reference of L12. The origin of that reference must be confirmed by the user.
7. **Camera variants:** ARW is verified only for ILCE-1, ILCE-7M3 and ILCE-7M4, and NEF only for two older cameras; the files of the NIKON Z 8 are High Efficiency and use their JPEG. Lossless files of a NIKON Z 8 are not tested. HEIC needs real files of a phone.

## Decisions

| Decision | Result | Source or evidence |
| --- | --- | --- |
| TDD mode | OFF. Proportional functional checks per task | User decision, 2026-09-23 |
| Delivery strategy | `single-pr` with Conventional Commit work units; one delivery slice, T01 to T13 | User decision, 2026-09-23 (`ask-on-risk`, forecast above 400 lines) |
| RAW fixtures | Synthetic fixtures labeled as such until real samples were available. Real NEF were added on 2026-09-23 and real ARW on 2026-10-27 | User decision, 2026-09-23; `fixtures/README.md` |
| Photographic fixtures | `fixtures/nef/nikon-z8/`: 3 real NIKON Z 8 copies with SHA-256. Image bytes are not versioned. | 2026-09-23 |
| Visual guide | `docs/design/ui-guide.md` is the visual specification | Mockup supplied by the user, 2026-09-23 |
| Agent instructions | `AGENTS.md` is the only source; `.claude/CLAUDE.md` is a symbolic link | 2026-09-23; link relocated in `1bf1f46` |
| XMP | Event-level XML editing that preserves foreign blocks and namespaces; `xmp:Rating` 0 = unrated, −1 = rejected | Adobe XMP specification |
| DecisionProvider | `Choice`, `Bool` and `Score` types over state and typed questions, with probabilities, confidence and explicit abstention. Local provider through an OpenAI-compatible endpoint (`top_logprobs`). Model format `[State]/[Question]/[Options]`, maximum 26/20 options. The Hugging Face model is an independent Jev-style reproduction; it is not Jev and has no vision | Read 2026-09-23: `https://typesafe.ai/blog/introducing-system-one-models-and-jev`, `https://docs.typesafe.ai/introduction`, `https://huggingface.co/chaoliangUNSW/Jev-Style-Qwen3.5-2B-Decision-GGUF` |
| Implementation language | Blood replaces Tauri, Vue and Rust | User decision; removal on 2026-12-29 |
| Size of the HD copies | 100 % is the biggest card of the grid, half the width of the monitor, and is the default. It replaces the percentage of the original (L28) | User requirement, 2026-12-31 |
| Colours of a RAW | Learnt from the JPEG of the camera, so that no table of cameras is needed | Decision during implementation, 2026-12-31 |
| Rendering engines | Only the engines provided by Blood 0.0.29 are offered (S20.3) | 2026-12-31 |
| Place of the album | A `.apheresis` folder inside the folder of the photos, by default | User requirement, 2026-12-31 |
| Content of a workspace | Filters offered and on or off, without values | Decision during implementation, 2026-12-31 |
| Save button | It writes sidecars, never inside the photo; embedding remains in the metadata editor | Decision during implementation, 2026-12-31 |

**Historical technology decisions (previous implementation, 2026-09-23)**

| Area | Selection | Evidence |
| --- | --- | --- |
| Nikon High Efficiency | Not developed: the embedded JPEG is the photo, and the README says it as a limit of its own. The compression is based on JPEG XS, which has a patent pool | User decision, 2027-01-01; jpegxspool.com |
| RAW decoder | `rawler` 0.8.0 (updated 2026-08-30). `libraw-rs` 0.0.4 (2021) was rejected as obsolete | crates.io API |
| EXIF | `kamadak-exif` 0.6.1 | crates.io API |
| SQLite | `rusqlite` 0.40.2 with the `bundled` feature | crates.io API |
| Images and hashes | `image` 0.25.10; BLAKE3 1.8.7; own perceptual dHash. `img_hash` 3.2.0 (2021) was rejected as inactive | crates.io API |
| XMP | `quick-xml` | Preservation requirement |
| Frontend | Vue 3.5.43, Vite 8.3.0, TypeScript ~6.0.2, `vue-tsc` 3.3.11, shadcn-vue 2.8.2, reka-ui 2.10.5, Tailwind 4.3.3 with `@tailwindcss/vite`, `@lucide/vue`/`lucide-vue-next`. TypeScript 7.0.2 was rejected because of ecosystem risk; an earlier estimate of 5.9.3 was replaced after the scaffold was observed | npm, `https://www.shadcn-vue.com/docs/installation/vite`, `https://v2.tauri.app/start/create-project/` |
| Node and undici | pnpm override `undici → 6.28.1`. `undici@8.11.0` caused the native `fetch` of Node 22 to return `br` bodies without decompression; the shadcn-vue CLI imports `ProxyAgent` from `undici` (`dist/registry-hxzbzXMt.js:23`) | Reproduced 2026-09-23 |
| Tauri | `tauri` 2.11.6, `@tauri-apps/api` 2.11.1, `@tauri-apps/cli` 2.11.5. Version 3.0.0-alpha was rejected | crates.io and npm |

**Tool limitations (2026-09-23)**

- `gentle-ai` was not installed. `gentle-ai review assess` could not run, so every task is recorded as `review_due: unavailable`. A low risk must not be inferred from this state.
- Engram was not available. The mirror at topic `odd/photo-culling/tasks` is pending, and this file is the source of truth. When Engram is available, the complete document must be mirrored and both writes read back, because they are not atomic.
- The `work-unit-commits` and `chained-pr` skills were not available.

**Delivery forecast (previous implementation)**

- Initial forecast of authored lines: approximately 9,800 (T01 600, T02 900, T03 700, T04 800, T05 900, T06 700, T07 1,100, T08 1,600, T09 900, T10 500, T11 700, T12 900, T13 400). It was revised on 2026-09-23 to approximately 10,900, because T01 required 1,430 lines.
- Last recorded counter: 4,160 lines (T01 `265d212` 1,430; T02 `45d8a13` approximately 700; T03 and T04 `f7b50ee` 1,273; previews 1,090; fast load and progress bar 367), excluding `src/components/ui/**`, lockfiles and icons. An earlier entry recorded 3,793 lines.

## Log

### L1. 2026-09-23: document and version research

The document was created before the first code change. Versions and JEV sources were researched, and the TDD, delivery and fixture decisions were resolved.

### L2. 2026-09-23: T01 closed (`265d212`)

- The workspace contained `src-tauri` (`frame-app`) and `crates/frame-core`, with shadcn-vue 2.8.2 and 30 components.
- Resolved issues: the `undici@8` and Node 22 defect, `baseUrl` deprecated in TypeScript 6, the Geist web font replaced by system fonts, and the `number[]` value of the shadcn-vue `Slider`.

### L3. 2026-09-23: T02 closed (`45d8a13`)

Schema v1 used `user_version` migrations, foreign keys and CHECK constraints, `VACUUM INTO` backups, atomic restore with `-wal`/`-shm` cleanup, and a process lock (`File::try_lock`). 14 tests passed.

### L4. 2026-09-23: T03 and T04 closed (`f7b50ee`)

- The import reads EXIF in the same pass. 30 `frame-core` tests passed, including real NIKON Z 8 NEF (`NIKON CORPORATION`/`NIKON Z 8`).
- Corrected defects: an empty `capture_origin` violated a CHECK constraint; the TIFF builder stored short ASCII values as offsets; the layout cursor did not account for inline blobs; NEF dimensions are located in the SubIFD.

### L5. 2026-09-23: T05 partially closed

- The largest embedded JPEG was extracted from real NEF. The sensor dimensions are 8280×5520 and the camera output is 8256×5504. The 160 px thumbnail is discarded.
- Thumbnails were cached as `$APPCACHE/thumbs/<signature>-v1.jpg`, and the grid displayed real previews through `scan_session`.
- Corrected defect: Tauri requires the `protocol-asset` feature for the asset protocol.

### L6. 2026-09-24: large folders appeared to be blocked

- **Cause:** `scan_session` processed all files in one thread without reporting progress (291 to 1014 NEF of 30 MB).
- **Correction:** at most 6 threads (`SCAN_WORKERS_MAX`), a `scan-progress` event per file, a grid filled progressively, and log entries per file.
- **Evidence:** approximately 6 s per NEF sequentially in the preview test; the first card appeared within the first second with 6 threads. `cargo test --workspace` 35/35.

### L7. 2026-09-24: faster loading

- Measured with 3 real Z 8 NEF on macOS 27.2 arm64: approximately 1.1 s per NEF, compared with 6 s in tests and approximately 20 s reported in real use. The `frame-core` suite decreased from 59.7 s to 3.6 s (approximately 16×).
- **Measures:** use the smallest embedded JPEG whose long side reaches 1280 px (1620×1080 on Z 8) instead of the full preview (8280×5520, approximately 46 MP); read 256 KB of header plus 64 KB probes, with a full read when TIFF traversal is truncated (`PHT_2046.NEF`); store a `<signature>-v1.json` sidecar; limit concurrency to 6 threads; display a progress bar.
- `cargo test --workspace` 35/35 and `vitest` 7/7.

### L8. 2026-10-10: technical debt and remaining tasks

- Two clippy warnings were corrected and `HelloWorld.vue` was removed (`732e7d9`). T06 (`f9d3c8d`), T07 (`bf62b1e`), T09 and T10 (`70f68cd`, `8078ed7`), T11 (`cbda10d`) and T12 (`5b61203`) were integrated.
- `rawler` 0.8.0 does not support the *High Efficiency★* compression of the Z 8 fixtures (`NEF compression Some(HighEfficencyStar) is not supported`). The failure is controlled, and the embedded JPEG is used.
- `rawler` uses the LGPL-2.1 license. It became optional (`--features raw-develop`, off by default), and the default package does not contain it.

### L9. 2026-10-10: grouping measurements on synthetic images

500 synthetic 1600×1067 JPEG on M3 Max, release build: import 0.16 s, first analysis 10.4 s, regrouping at another threshold 0.05 s, peak memory 32.7 MB.

### L10. 2026-10-10: correction of completed items

T09.4, T09.6, T10.1, T10.2, T10.4, T10.5 and T13.3 were unmarked, because their evidence consisted only of jsdom tests, geometric calculations or ad hoc signing. All except T13.3 were verified later (L15).

### L11. 2026-10-10: package verification

- `pnpm tauri build --bundles app` produced `Frame.app` (14 MB), linked only to system frameworks (`otool -L`). It remained running after 6 s, including from a clean directory with an empty environment (`env -i`).
- The signature was ad hoc and valid (`codesign --verify --deep --strict`), without Developer ID or notarization.
- The view layer received only cached JPEG images, and no command accepted arbitrary paths.
- Analysis of 3 real Z 8 NEF: 0.18 s with descriptors.
- Licenses were recorded in `docs/THIRD_PARTY.md`, which belongs to the previous implementation.

### L12. 2026-10-27: grouping evaluation with real photos (`449ad9b`)

One session of 1014 real NIKON Z 8 NEF, indexed in place. 3043 files had the same date and size before and after. Reference: an earlier review of the same session (261 groups, 884 photos, 1327 pairs). The origin of the reference is not confirmed as fully manual. Complete output: `docs/evidence/grouping-eval-007-2026-10-27.txt`.

| Threshold | Groups | Pair precision | Pair recall | Incorrect merges | Unnecessary splits |
| --- | --- | --- | --- | --- | --- |
| 50 % | 186 | 0.359 | 0.886 | 79 | 51 |
| 60 % | 201 | 0.452 | 0.824 | 76 | 76 |
| 75 % (default) | 223 | 0.587 | 0.680 | 78 | 132 |
| 90 % | 194 | 0.770 | 0.341 | 49 | 220 |

Descriptors for 1014 NEF required 40.8 s (release, M3 Max), and regrouping required less than 0.1 s. Precision is a lower bound, because the reference marks only discarded duplicates. At 75 %, 132 reference groups were split.

### L13. 2026-10-27: real local inference (`ed08540`)

- `Qwen3.6-35B-A3B-UD-Q4_K_M.gguf`, served by `llama-server` 0.7.0 at `127.0.0.1:8089`. The output for each photo is not published.
- **Defect corrected:** the model emitted `</think>` first and the provider abstained in 12/12 cases. The request now sets `chat_template_kwargs.enable_thinking=false` and reads the first useful token.
- **Result on 20 real bursts (5 to 10 photos each):** 20 valid answers, 0 abstentions, 0 errors; 4/20 matched the photo retained by the reviewer (chance approximately 15 %). Confidence was high (p ≈ 0.92 to 1.00) even in disagreement. Four retained photos received a 4-star suggestion with p ≈ 0.47 to 0.56. Only numeric evidence was sent, and no data left the computer.

### L14. 2026-10-27: real Jev-style model (`159003b`)

- `chaoliangUNSW/Jev-Style-Qwen3.5-2B-Decision-GGUF` (Apache-2.0), `Q4_K_M`, was downloaded with the application downloader: 1,312,156,768 bytes, 195 s, SHA-256 equal to the published value (`f3c14cd9…6cf6`).
- The prompt format was aligned with `jev_style_client.py`.
- **Result on the same 20 bursts:** 20 answers, 0 abstentions, 5/20 matches (chance approximately 15 %), p ≈ 0.19 to 0.46. The output for each photo is not published.
- **Limitation:** the model suggested 1 star (p ≈ 0.45) for retained photos, so its star suggestion is not useful. The remote provider was not tested, because credentials were not available.

### L15. 2026-10-27: native window verification on macOS (`4312a99`)

- **Material:** 3 real Z 8 NEF and one synthetic vertical 900×1600 PNG. Captures: `docs/evidence/native-2026-10-27/`.
- **Verified:** T09.4, T09.6, T10.1, T10.2, T10.4, T10.5 and T10.6 with 2 and 4 photos. NEF files remained identical by SHA-256.
- **Corrected defects:** (1) switching between open menus closed the menu bar; (2) the percentage label divided by `devicePixelRatio` instead of multiplying, and the maximum zoom did not reach 100 % on 8256 px photos; (3) the label ignored the zoom forced by the crop frame; (4) dragging outside the window selected text; (5) demonstration data remained in real sessions; (6) fit-to-window and 100 % commands were disabled; (7) crop group labels were missing.
- Node was updated to 26.12.1, and `pnpm install`, build and test passed.

### L16. 2026-10-27: real ARW verified (`5342936`)

- 4 public CC0 files from raw.pixls.us in `fixtures/arw/`: ILCE-1 compressed, ILCE-7M3, and ILCE-7M4 compressed and lossless. EXIF, thumbnail and large view were verified. RAW development with `--features raw-develop` succeeded in all 4 (long side 2560 px).
- Embedded JPEG dimensions: ILCE-1 8640×5760, ILCE-7M4 7008×4672, ILCE-7M3 only 1616×1080. The 100 % view of ILCE-7M3 therefore displays preview pixels and not sensor pixels.

### L17. 2026-10-27: local selector without a model (`df9eba2`)

The selector uses subject sharpness, with penalties for motion blur and for clipped shadows and highlights. On 261 real bursts it matched 83/261 (32 %), compared with 34 % expected by chance; within ±1 frame, 205/261. On the 20 large bursts it matched 5/20. Technical signals do not explain the choice of the reviewer in this session. The selector exists in `src/core/image/signals.blood`, but the window does not use it. Evidence: `docs/evidence/decision-local-261-2026-10-27.txt`.

### L18. 2026-12-28: rewrite in Blood 0.0.26 (`feat/blood-rewrite`, Windows 11)

- `blood test --release` 81/81. The native window was tested with the 7 RAW files of `fixtures/` and 20 JPG: import, group, filter, compare, rate, discard, edit and save XMP to the album. RAW files remained identical by SHA-256. Captures: `docs/evidence/blood-2026-12-28/`.
- **Corrected defects:** the editor displayed an error after successful saves and did not offer to overwrite conflicts; values read from files replaced recently entered values; fitted photos were reduced without averaging.
- **Untested:** real network inference and download, macOS, and one album opened by both implementations.
- **Finding by code reading only:** `preview.rs::apply_orientation` appears to exchange EXIF orientations 5 and 7.

### L19. 2026-12-28: large folder in Blood (`2ce4f01`)

1000 synthetic JPG and 280 links to 7 real RAW (Windows, 12 cores, files in the system cache): complete grid and grouping in approximately 32 s, peak memory 371 MB, maximum window response 10 ms. Corrected defect: the grid remained empty until the whole folder was indexed.

### L20. 2026-12-29: previous implementation removed (`d91b2ee`)

The photos in `fixtures/`, this plan, the visual guide, and the Blood and evaluation evidence were retained.

### L21. 2026-12-30: repository structure (`a95e6f0`, `dc5f28f`)

The package moved from `blood/` to the root. The code was divided into `core`, `logic`, `bridge`, `ui` and `tests`, and repeated helpers were unified.

### L22. 2026-12-30: previews (`322dbdf`)

- **Cause of slow import:** each original was read completely five times (hash, stars, EXIF, thumbnail and grouping).
- **Correction:** the first 2 MB of each RAW are read once, and all other work uses the stored thumbnail. T20 later reduced this amount to 256 KB.
- **Evidence:** 140 RAW (5.1 GB, copies of 7 files, in the system cache). Time to complete grouping: 9.2 s to 2.4 s, and 25.4 GB to 0.29 GB read. Second opening: 2.0 s to 0.8 s, and 5.08 GB to 0.00 GB read. Regeneration rewrote 140 of 140 thumbnails.

### L23. 2026-12-30: rename to Apheresis (`87de2b3`)

The package, namespaces, texts, environment variables and data folder were renamed. The data folder is moved automatically at startup. `blood test --release` 92/92. `album.sqlite` remained identical by SHA-256 in a copy of a real album.

### L24. 2026-12-31: ratios, crop, rename and Linux (`5d334e8`)

- Verified in the Windows window with copies: the 4:5 ratio in all photos, the crop screen, and the rename of two photos with undo after a restart.
- Linux (WSL): `blood test --release` 116/116 and a window with 40 photos.
- Untested: macOS, crop export from the window, and the Linux folder selector.

### L25. 2026-12-31: fast load, previews file, bars and size (`5d334e8`)

- Real folder on a hard disk, read-only: 151 s for 2039 photos before, and 27.5 s for 1882 photos after. 157 photos of an Apple library are skipped. The files were not in system memory.
- First photos at 1.0 s and first group at 1.3 s. Reopening: 1.8 s. With files in memory, the first load decreased to 1.6 s; the remaining time is disk wait.
- Windows 116/116. Bars, size control, new album and reopening were verified in the window.

### L26. 2026-12-31: verification of T21 to T23 (`53a2b13`)

- `blood check` passed and `blood test --release` passed 125/125 on Windows.
- The native window was verified on a 2560×1440 monitor with temporary data and copies of the 7 RAW files of `fixtures/`: title, scroll bars at the right, star filter, grouped view, Settings, comparison and HD.
- macOS and Linux were not tested after these changes.

### L27. 2026-12-31: grouped view

- **Cause:** in a copy of the user catalog, 1756 of 1882 present photos belonged to groups, and groups are listed first. The filter removed only 126 photos at the end of the list, so the visible area did not change. In addition, 4 group members were absent photos.
- **Correction:** S8.8 and S8.9.
- **Evidence:** in a new import of the real folder, the grouped view displayed 1752 of 1882 photos. The combination with the star filter displayed 435 of 1882 photos.

### L28. 2026-12-31: HD copies

- **Fixtures:** 7 copies at the 80 % limit occupied 9.2 MB. Large cards were sharp. Changing the limit from 50 % to 80 % replaced the copies. At 400 % zoom, the comparison displayed the detail of the original.
- **Real folder on a hard disk, read-only, normal processor usage and 50 % limit:** 338 copies occupied 340 MB at 60 s, at a rate of approximately 7 photos per second. The complete generation for 1882 photos was not measured.
- The first HD copies were present at 15 s, after the initial load. This load is not comparable with the 27.5 s of L25, because the state of the system file cache was not controlled.

### L29. 2026-12-31: settings and language

- The first run detected the system language and requested a choice. The selected language, HD state, quality limit and engine were retained after a restart.
- With the processor engine selected, the restarted process loaded `d3d10warp.dll` (the Windows software renderer) and displayed the album correctly.

### L30. 2026-12-31: code legibility (`3890b88`)

- **Change:** long functions were divided into named steps, without a change of behaviour. Outside flat lists, no function exceeds 60 lines; before, `update` had 265, `State.receive` 128, `review_folder` 104 and `regroup` 89. Outside the text table, no line exceeds 140 columns. The total number of lines increased, because long lines were divided.
- **Rules:** `docs/human-legibility.md`. `tests/architecture_tests.blood` checks the line and function limits.
- **Evidence:** `blood check` passed and `blood test --release` passed 126/126 on Windows.
- **Window, with temporary data and copies of the 7 RAW files of `fixtures/`:** first-run language, new album, HD copies (7 of 7), Settings, star rating, comparison of two photos, ratio menu, grouping after a change of similarity, and stars and language retained after a restart.
- Not repeated in the window: crop export, renaming, metadata saving and suggestions. The automated tests cover the first three; suggestions over a real network remain unverified.

### L31. 2026-12-31: one responsibility for each database step

- **Change:** `write_state`, `apheresis.edit.apply`, `apheresis.grouping.detach` and `apheresis.export.finish` now coordinate named steps. The selection values are constants, and the rule that a discard is a rejection is only in `PhotoState.is_rejected`. No change of behaviour.
- **Reviewed:** `write_state` always runs inside the transaction of its caller. A revision that is out of date in `pending_writes` has no effect, because `begin` reads the current one before a write.
- **Evidence:** `blood check` passed and `blood test --release` passed 127/127 on Windows, with a new test for unresolved conflicts. The window was not checked again.

### L32. 2026-12-31: preparation of the public version 0.0.1 (pre-alpha)

- **Terminal window:** the Windows program was linked as a console program, so Windows opened a terminal with it. It is now linked with `/SUBSYSTEM:WINDOWS`.
- **Data folder:** its name is now `apheresis`. An earlier folder is recognised by its ending (`.apheresis` or `.frame`) and its albums, and `adopt` moves it.
- **Privacy:** personal folders, inventories and per-photo results were removed from the documents.
- **Evidence:** `blood check` passed and `blood test --release` passed 128/128 on Windows, with a new test for the earlier data folder. The program header reports the window subsystem.

### L33. 2026-12-31: album folder, Save button, filters and workspaces

- **Change:** S16.4, S16.5, S24, S25 and S26. An album was a folder in the data of the application plus a previews file where the user chose; now it is one folder beside the photos.
- **Compatibility:** albums of earlier versions stay in place and open.
- **Evidence:** `blood test --release` passed 140/140 on Windows with Blood 0.0.26, with new tests for the container, the workspaces and the pointer.

### L34. 2026-12-31: Blood 0.0.29

- **Used:** `image.crop` instead of our own function; `motion.WheelEase` for the wheel; the hand cursor; `export_bytes` for backups; `sorted_by_key` and `sort`; `assert_close` and `assert_contains`; native links per system in `package.blood`; and TLS with AWS-LC.
- **Not used:** `@sealed` (there is one package), the log simulator (the application writes no logs), the range slider (no filter is a range) and the new packages for other kinds of file.
- **Windows:** the first build must run in PowerShell, because GNU `tar` of Git Bash cannot read the AWS-LC zip.
- **Evidence:** `blood check` passed and `blood test --release` passed 143/143.

### L35. 2026-12-31: user tests and documents

- **Tests:** 28 features and 23 edge cases in `odd/qa/user-view.md`, on the real window with copies of photos. The 14 originals kept their SHA-256.
- **Result:** 12 defects found and corrected. The most serious: keys acted on a hidden photo after a discard, and a title in a photo never saved did not count as pending.
- **Documents:** the visual guide and the fixtures were translated to English, and the README has both languages.
- **Evidence:** `blood check` passed and `blood test --release` passed 149/149 on Windows. All the corrections were seen in the window.

### L36. 2026-12-31: macOS

- **System:** macOS 27.3 arm64, Blood 0.0.29. `blood check` passed; `blood test --release` passed 149/149 on macOS and on Windows.
- **Window:** the list is in the macOS section of `odd/qa/user-view.md`. The 8 originals kept their SHA-256.
- **Corrected:** the top bar leaves room for the buttons of the window (`bar_start` in `top_bar.blood`), and the size of a RAW is the one of the photo, not of the padded sensor data (`photo_size` in `preview.blood`). The second one affected every system.
- **Limit:** previews kept before this change keep the wrong size until they are regenerated.

### L37. 2026-12-31: native window on macOS

- **Change:** S28. AppKit draws the menus, toolbar, sidebar, lists, settings window frame and folder dialog; the program draws the photos and the remaining controls with the measures of Apple. `osascript` is no longer used.
- **Title:** S8.2 (only "Apheresis") stays on Windows and Linux. On macOS the title is the name of the album, as the guide of Apple asks.
- **Background work:** the program tells macOS while it imports or makes copies, so that App Nap does not slow it down.
- **Evidence:** `blood test --release` passed 157/157 on macOS 27.3 and on Windows 11. Window tests in the macOS section of `odd/qa/user-view.md`. The 7 originals kept their SHA-256. The start screen and the settings of Windows were seen without changes.

### L38. 2026-12-31: themes, contrast and window sizes

- **Change:** S20.6, S20.7 and S29. Settings has a light and a dark theme, nine colours and a high contrast. Greys and secondary text of the dark theme are lighter than before. The smallest window is now 960 × 600; it was 1100 × 700.
- **Defects corrected:** D15 to D21 of `odd/qa/user-view.md`.
- **Evidence:** `blood test --release` passed 162/162 on macOS 27.3 and on Windows 11. Window tests in the sizes section of `odd/qa/user-view.md`.

### L39. 2026-12-31: demo recordings

- **Change:** the README shows ten GIF files in `docs/media/`: five steps, each on Windows 11 and on macOS. The sentence about Spanish names in the patterns was removed, because the window shows them in its own language.
- **Photos:** 16 public photos of Wikimedia Commons, listed in `docs/media/README.md`. No photo of the user appears, and the paths of folders are blurred.
- **Evidence:** the recordings were seen step by step on both systems. The code did not change.

### L40. 2026-12-31: version 0.1.0-alpha

- **Change:** the version is 0.1.0-alpha, and the README links to the downloads for Windows and for a Mac with Apple silicon.
- **Evidence:** `blood test --release` passed 162/162 on macOS 27.3 and on Windows 11. The programs of the release opened and imported public photos on both systems.
- **Limit:** the programs are not signed with a paid certificate, so both systems show a warning the first time.

### L41. 2026-12-31: version 0.1.1-alpha

- **Change:** S19.3, S19.4, S19.6 and S30 to S32. RAW development of ARW, NEF and DNG, HEIC, eight AI services, HD copies of the size of the cards, and graphical installers for Windows, macOS, Ubuntu, Debian and the family of Arch Linux. The version of the album database is 2; earlier versions of the program do not open it.
- **Tests:** `blood test --release` passed 176/176 on Windows 11, macOS 27.3 and Linux (WSL).
- **Linux, seen in virtual machines with a desktop:** Ubuntu, Debian and CachyOS, from a clean snapshot. Installed from App Center, from Software and with the installer of Arch; opened; folder dialog; album of 7 photos (ARW, DNG, NEF and HEIC); comparison of RAW and of HEIC; settings; AI dialog with the keyring. Removed with the package manager, and the album stayed.
- **AI services:** Anthropic, OpenAI, Gemini, DeepSeek and OpenRouter answered to a false key, and the dialog said that the key was not accepted. Claude Code suggested stars for two photos. LM Studio was off, and the dialog said so. No real key was used.
- **Defect corrected:** Claude Code loaded the servers and notes of the user, and one question used 908,438 tokens. Without them, it uses a few hundred.
- **Installers:** the one of Windows was seen in English on a hidden desktop, with the silent mode and uninstalling. The one of macOS was installed from the terminal; its window was not seen.
- **Limits:** the installers are not signed. HEIC pixels were not seen on Windows, which needs two extensions of Microsoft Store.
