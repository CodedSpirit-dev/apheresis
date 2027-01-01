# Visual guide: Apheresis

The sources are the mockup that the user sent on 2026-09-23, and the changes that the user asked for later. This guide
is the visual specification of the window. If this guide and `odd/tasks/photo-culling.md` are different in a visual
detail, this guide has priority. That document decides the meaning of things. Texts in quotes are the Spanish texts of
the window. The window also exists in English.

## Composition

- **Sober, with the photos at the center.** Panels one step apart from the background, thin gray borders, corners of 10
  to 12 px on cards and 8 px on controls.
- **Theme:** dark by default, light, or the theme of the system. The title bar follows it.
- **Dark palette:** page `#0A0A0B`, panel `#111114`, card `#18181C`, border `#34343A`, text `#F2F2F4`, muted text
  `#A8A8B2`, amber `#E3B341`.
- **Light palette:** page `#F4F4F6`, panel and card `#FFFFFF`, border `#CFCFD6`, text `#1B1B1F`, muted text `#5A5A64`.
- **Color:** "A" is the color of Apheresis: amber for the selected item and red for the main action. Each of the other
  eight colors replaces the two. Stars are always amber.
- **Contrast:** high contrast makes lines and secondary text darker, or lighter in the dark theme. The window also uses
  it when the system asks for it. Main and secondary text have a minimum of 4.5:1 and, in high contrast, 7:1. A test
  measures each combination. Text in the selected color and on buttons can have less.
- Text on a photo is white in all themes.
- **Sizes:** the window goes from 960 × 600 to the full screen. The buttons of a dialog stay visible, and the content
  above them scrolls.
- The font is the sans-serif font of the system. Title 28 px semibold, body 12 to 14 px.
- All the items that the user can click show the hand cursor.

## Top bar

- Left: round icon, **APHERESIS**, and the menus **Archivo · Edición · Ver** and **Ajustes** (`Ctrl+,`). The title of
  the window is only `Apheresis`.
- Right: the folder of the photos and its number of photos.
- **Archivo**: `Álbum nuevo…`, `Importar carpeta…`, recent albums, `Regenerar vistas previas`, `Salir`.
- **Ver**: `Workspaces`, ratios, fit and 100 %. `Workspaces` opens its list adjacent to the menu when the pointer moves
  on it.

## Side panel, from top to bottom

The wheel and the bar of the panel scroll it.

1. **Album**: list to change the open album.
2. **Álbumes**: the number of albums.
3. **Sesión**: `Selección`, `Favoritas`, `Descartadas`, each with its count.
4. **Vista rápida** and **Carpeta de origen**.
5. **Estrellas**, always visible: `Todas`, `Con ★`, `Sin ★`, and `1★` to `5★`, each with its count.
6. **Similitud**: slider from 0 to 100 %, its value in amber, and the number of groups.
7. **Filtros**: an eye that sets them to on and off, `+` to select the filters that the panel offers, and `Retirar`.
   - There are seven lists, in this order: camera, lens, ISO, aperture, shutter speed, capture date, file format.
   - `Ctrl / ⌘ + clic` selects more than one value.
   - When the filters are off, they hold their values and hide no photo.
8. **Metadatos** of the active photo.

## Main area

- Name of the album as the user wrote it, and title `Revisar sesión`.
- Right: `Guardar (n)`, only while there are changes that are not in the files, and the red button `Comparar (n)`.
- Below the title: `8 fotos visibles`. With filters: `2 de 8 fotos`, the active filters in amber and `Retirar filtros`.
  While the program makes HD copies, their progress. A new filter shows the first photo.
- **Groups**: `01 · Tomas similares` and, on the right, the number of its photos that are visible.
- **Cards**: picture, tick box to mark the photo at its top left, file name, five stars and the bin. An amber dot shows
  while the changes of the photo are not saved.
- The **active photo** has an amber border of 2 px. It is always a visible photo. If the user discards it or a filter
  hides it, the next photo replaces it.
- If the program cannot read a photo, its card tells this in the language of the window.
- **Bars**: the vertical bar is at the right of the content that it moves. The horizontal bar shares the bottom strip
  with the slider for the size of the photos. The photo on the screen stays when the size changes or groups arrive.
- **Wheel**: it moves smoothly and stops softly. With `Alt` (`Option` on a Mac) it moves sideways.
- A round button with `↓` goes to the next group. It is there only when there is a group below.
- An empty view shows `Esta vista no contiene fotos.` If the filters caused this, the view offers to clear them.

## New album

A card shows these items:

- the folder of the photos
- the option to include subfolders
- the number of photos and their size on the disk
- the name of the album
- the place of the album.

`Crear álbum` waits until there is a name and there are photos. If the folder has an album, the card offers to open it
or to import the folder again.

## Settings and first use

- **Ajustes** has these parts:
  - language
  - look
  - display (HD, the size of its copies from 40 to 100 % and their size on the disk)
  - AI service
  - engine (what draws the window and how much of the processor to use).

  The selected option has an amber border.
- **AI service** opens its own dialog: the service, its key, its model and *Comprobar conexión*. It tells the user what
  it sends. It also tells the user that each photo is a question that can cost money. It shows only the fields that are
  necessary for the service.
- **First use:** before all other dialogs, the user selects the language: system, Spanish or English.

## Meaning

- Similarity starts at **75 %**, and each album holds its own value. It is an index of visual similarity, **not** a
  percentage of equal pixels.
- A photo without some metadata shows `Sin datos`. The user can use that text as a filter.
- Order of the controls in Compare: link views, show a ratio, reset the view.

## macOS

On a Mac the window follows the
[Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines) of Apple, and this section
has priority over the previous sections. The content is the same. The difference is which program draws it.

- **Items that the system draws:** menu bar, toolbar, sidebar material, window buttons, lists (pop-up menus), contextual
  menu of a photo and folder dialog. They change with the version of macOS: on macOS 26 and later they are Liquid Glass.
- **Menu bar:** Apheresis, File, Edit, View, Photo, Window and Help. It has all the functions of the program. An action
  that is not possible at that time is dimmed, never hidden. Use `…` only where the program asks for more data.
- **Title:** what the window shows (album, `Comparar`, `Recortar`), with the count or the file name below it.
- **Toolbar:** sidebar button, back button in Compare and Crop, and few tools. The main action is last and has the
  accent color.
- **Colors:** the accent color that the user selected in System Settings replaces red and amber. Stars and the dot of
  pending changes stay amber. In the dark theme the page is `#1E1E1E`, the panel `#282828` and the card `#323232`. In
  the light theme the system and the program share white and its grays. The theme and the color of Settings also apply
  to the menus, the sidebar and the toolbar.
- **Controls:** buttons of 24 px, sliders, switches and lists with the shape of the system. The pointer stays an arrow.
- **Dialogs** have no cross: their last row has the button to leave and the main button.
- **Settings** is a window (`⌘,`) with boxes of rows: name on the left and control on the right.
- **English titles and buttons** use the capitals of Apple: `Show the Photos in a Ratio`.
- **Icon:** an aperture with an amber center. `native/macos/bundle/icon.m` draws it on the grid of Apple. It does not
  use SF Symbols, because their license does not permit it. Windows and Linux use the same drawing, from `native/icon/`.
