# Visual guide: Apheresis

Source: the mockup the user sent on 2026-09-23, and the changes the user asked for later. This guide is the visual
specification of the window. If it and `odd/tasks/photo-culling.md` differ in a visual detail, this guide wins;
that document decides what things mean. Texts in quotes are the Spanish ones of the window, which also exists in
English.

## Composition

- **Sober, centred on the photos.** Panels one step apart from the background, thin grey borders,
  corners of 10 to 12 px on cards and 8 px on controls.
- **Theme:** dark by default, light, or the one of the system. The title bar follows it.
- **Dark palette:** page `#0A0A0B`, panel `#111114`, card `#18181C`, border `#34343A`, text `#F2F2F4`, muted text
  `#A8A8B2`, amber `#E3B341`.
- **Light palette:** page `#F4F4F6`, panel and card `#FFFFFF`, border `#CFCFD6`, text `#1B1B1F`, muted text `#5A5A64`.
- **Colour:** "A" is the one of Apheresis: amber for what is chosen and red for the main action. Any of the other eight
  colours takes both places. Stars are always amber.
- **Contrast:** high contrast darkens lines and secondary text, or lightens them in the dark theme. It is also used when
  the system asks for it. Main and secondary text have at least 4.5:1 and, in high
  contrast, 7:1; a test measures every combination. Text in the chosen colour and on buttons may have less.
- Text over a photo is white in every theme.
- **Sizes:** the window goes from 960 × 600 to the whole screen. The buttons of a dialog stay in sight and what is above
  them scrolls.
- Sans-serif type of the system. Title 28 px semibold; body 12 to 14 px.
- Everything that can be clicked shows the hand cursor.

## Top bar

- Left: round icon, **APHERESIS**, and the menus **Archivo · Edición · Ver** and **Ajustes** (`Ctrl+,`). The title
  of the window is only `Apheresis`.
- Right: folder of the photos and how many it has.
- **Archivo**: `Álbum nuevo…`, `Importar carpeta…`, recent albums, `Regenerar vistas previas`, `Salir`.
- **Ver**: `Workspaces`, which opens its list beside the menu when the pointer goes over it; ratios; fit and 100 %.

## Side panel, from top to bottom

It scrolls with the wheel and with its bar.

1. **Album**: list to change the open album.
2. **Álbumes**: how many there are.
3. **Sesión**: `Selección`, `Favoritas`, `Descartadas`, each with its count.
4. **Vista rápida** and **Carpeta de origen**.
5. **Estrellas**, always in sight: `Todas`, `Con ★`, `Sin ★`, and `1★` to `5★`, each with its count.
6. **Similitud**: slider from 0 to 100 %, its value in amber, and the number of groups.
7. **Filtros**: an eye that turns them on and off, `+` to choose which ones are offered, and `Limpiar`. Seven lists,
   in this order: camera, lens, ISO, aperture, shutter speed, capture date, file format. `Ctrl / ⌘ + clic` chooses
   several values. Turned off, the filters keep their values and hide no photo.
8. **Metadatos** of the active photo.

## Main area

- Name of the album as the user wrote it, and title `Revisar sesión`.
- Right: `Guardar (n)`, only while there are changes that are not in the files, and the red button `Comparar (n)`.
- Under the title: `8 fotos visibles`. With filters: `2 de 8 fotos`, the active filters in amber and
  `Limpiar filtros`. While HD copies are made, their progress. A new filter shows the first photo.
- **Groups**: `01 · Tomas similares` and, on the right, how many of its photos are shown.
- **Cards**: picture, tick box to mark the photo at its top left, file name, an amber dot while its changes are not
  saved, five stars and the bin. The **active photo** has an amber border of 2 px. It is always a photo in sight: if
  it is discarded or filtered out, the next one takes its place.
- A photo that cannot be read says so on its card, in the language of the window.
- **Bars**: the vertical one at the right of what it moves. The horizontal one shares the bottom strip with the
  slider for the size of the photos. The photo on screen stays when the size changes or groups arrive.
- **Wheel**: it moves smoothly and stops softly. With `Alt` (`Option` on a Mac) it moves sideways.
- A round button with `↓` goes to the next group. It is there only when there is one below.
- An empty view says `No hay fotos en esta vista.` If filters empty it, it offers to clear them.

## New album

A card with the folder of the photos, whether to include subfolders, how many photos and how much they take, the name
of the album and where to keep it. `Crear álbum` waits until there is a name and photos. For a folder that has an
album, the card offers to open it or to import the folder again.

## Settings and first use

- **Ajustes** has these parts: language, look, display (HD, the size of its copies from 40 to 100 % and the space they take),
  AI service, and engine (what draws the window and how much processor to use). The chosen option has an amber border.
- **AI service** opens its own dialog: the service, its key, its model and *Comprobar conexión*. It says what is sent and
  that each photo is a question that can cost money. It shows only the fields that the service needs.
- **First use:** before any other dialog, the user chooses the language: system, Spanish or English.

## Meaning

- Similarity starts at **75 %** and is kept with each album. It is an index of visual similarity, **not** a percentage
  of equal pixels.
- A photo without some metadata shows `Sin datos`, which can be used as a filter.
- Order of the controls in Compare: link views, show a ratio, reset the view.

## macOS

On a Mac the window follows the [Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines)
of Apple, and this section wins over the previous ones. The content is the same; what changes is who draws it.

- **Drawn by the system:** menu bar, toolbar, sidebar material, window buttons, lists (pop-up menus), contextual menu
  of a photo and folder dialog. They change with the version of macOS: on macOS 26 and later they are Liquid Glass.
- **Menu bar:** Apheresis, File, Edit, View, Photo, Window and Help. It has everything the program does. What cannot be
  done now is dimmed, never hidden. `…` only where more data is asked for.
- **Title:** what the window shows (album, `Comparar`, `Recortar`), with the count or the file name under it.
- **Toolbar:** sidebar button, back button in Compare and Crop, and few tools. The main action is last and has the
  accent colour.
- **Colours:** the accent colour the user chose in System Settings replaces red and amber. Stars and the dot of
  pending changes stay amber. In the dark theme the page is `#1E1E1E`, the panel `#282828` and the
  card `#323232`; in the light one the system and the program share white and its greys. The theme and the colour of
  Settings also reach the menus, the sidebar and the toolbar.
- **Controls:** buttons of 24 px, sliders, switches and lists with the shape of the system. The pointer stays an arrow.
- **Dialogs** have no cross: their last row has the button to leave and the main one.
- **Settings** is a window (`⌘,`) with boxes of rows: name on the left and control on the right.
- **English titles and buttons** use the capitals of Apple: `Show the Photos in a Ratio`.
- **Icon:** an aperture with an amber centre, drawn by `native/macos/bundle/icon.m` on the grid of Apple. It uses no SF
  Symbols, because their licence does not allow it. Windows and Linux use the same drawing, from `native/icon/`.
