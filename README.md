# Apheresis

**Apheresis grinding in blood**

[English](#english) · [Español](#español)

## English

You are a photographer, and you have copied many photos from your camera or your phone to a folder on your
computer. You have several shots from the same angle and cannot decide which one to keep. This project is for
you.

Apheresis is a multiplatform application to compare photos, group them by similarity and rate them, so that only
the best copy of each one remains. Its purpose is to make that step easy without opening a large application. It
is not a photo editor, although it can crop a photo in several ratios.

It also shows how the photos you choose, all or only some, would look in the most popular ratios for social
networks and professional work. It writes your stars and other data in the metadata of the photos, and it renames
photos in groups with patterns such as `{álbum} - {año} {mes largo} {día} - {número}`. The names of the pieces are
in Spanish for now.

> **The name:** apheresis is the procedure that separates blood into its components to observe them. The
> application does the same with your photos, and it is written in [Blood](https://blood-lang.org/).

### Status

**Version 0.0.1-alpha (pre-alpha).** It is being tested: it can fail, and it can change without notice. Work with
copies of your photos.

| Feature | Today |
| --- | --- |
| Import a folder (ARW, NEF, JPG/JPEG, PNG, WEBP), with or without subfolders, and group by similarity | Available |
| Albums kept in a `.apheresis` folder beside the photos, and recent albums in *File* | Available |
| Compare 2 to 4 photos, with 0 to 5 stars and discards | Available |
| Save stars and other metadata (XMP), with a button that shows how many changes are waiting | Available |
| Filter by stars, camera, lens, ISO, aperture, shutter speed, date and format | Available |
| Workspaces: choose which filters you see, and save that view with a name | Available |
| See ratios on all the photos or only on the marked ones | Available |
| Crop in one or several ratios (JPEG copies) | Available |
| Rename in groups with patterns, with a preview and undo | Available |
| Change the size of the photos; smooth wheel, and `Alt` (`Option`) + wheel to move sideways | Available |
| HD copies in the background, with a quality limit from 40 to 100 % | Available |
| Settings: language (English or Spanish), theme, colour, contrast, display and drawing engine | Available |
| On a Mac, menus, toolbar, sidebar and settings of macOS, with the accent colour you chose | Available |
| Multiplatform | This version is tested on Windows 11 and on macOS with Apple silicon. An earlier one was tested on Linux |

### Albums

*File → New album* asks for the folder of your photos, shows how many it has, and asks for a name. The album is a
folder, `<name>.apheresis`, which is created beside the photos unless you choose another place. It holds the
database, the thumbnails and the HD copies. Your photos are not moved or copied. If you move the folder of the
photos, the album goes with them.

When you import a folder that already has an album, Apheresis asks whether to open it or to import the folder
again. The second option makes another album that starts from nothing, and the first one does not change.

The first load reads only the beginning of each photo, where the camera keeps a small picture, and groups the
photos while it advances. Sharp thumbnails come later, starting with the photos on screen. *File → Regenerate
previews* builds them again without touching photos, stars or edits.

**Saving.** Stars, discards and edits are kept in the album at once. The *Save* button (`Ctrl+S`) writes them
beside each photo, in an XMP file named `<photo>.<extension>.xmp`. The extension is part of the name so that the
RAW and the JPEG of a shot never share a file. Some programs look for `<photo>.xmp` instead and may not read it.

### HD photos and settings

HD can be turned on or off in *Settings*, with a maximum quality. It is a limit: no copy is larger than your
monitor. The copies take about 1 MB per photo (measured with 338 photos, a 2560 px monitor and a limit of 50 %).
Settings shows the space they take and can delete them when HD is off.

On Windows the window is drawn with Direct3D 12 by the graphics card or by the processor; a change applies the
next time you open it. Blood does not offer Vulkan on Windows. Reading and reducing photos always uses the
processor.

### Build and test

You need Blood 0.0.29, LLVM and, on Windows, the Visual Studio Build Tools. Run everything from the root of the
repository.

```powershell
blood check
blood test --release
blood build --release -o out/apheresis.exe
./out/apheresis.exe            # accepts a folder or an album as its argument
```

- **Windows:** use PowerShell for the first build. The TLS library (AWS-LC) comes in a zip file that the `tar` of
  Git Bash cannot read; the one of Windows can.
- **macOS:** `native/macos/bundle/make_app.sh out/apheresis out` makes `Apheresis.app`, ready for the Applications
  folder. It is signed only for the Mac that made it: on another one, macOS asks for permission in *System Settings →
  Privacy & Security* the first time.
- **Linux:** you also need `wgpu-native`, the Wayland development libraries, and `zenity` or `kdialog` to choose
  folders. The headers of `wgpu-native` must be in `/usr/include`, and `BLOOD_CC` must point to a script that
  calls `clang -DUI_LINUX_HAS_WGPU=1 "$@"`.

Star suggestions use `APHERESIS_DECISION_BASE_URL`, `APHERESIS_DECISION_MODEL` and `APHERESIS_DECISION_API_KEY`.
Without them everything else works. A local server is safer than a key for a remote service.

### Structure

| Folder | Function |
| --- | --- |
| `src/core/` | What can be reused and never touches the system: EXIF, XMP, image, similarity, editing, filters |
| `src/logic/` | Files, albums, previews, groups, export, suggestions |
| `src/bridge/` | Messages between the window and the workers in the background |
| `src/ui/` | The window: texts, state, actions and views |
| `src/main.blood` | Start: joins the parts |
| `native/windows/` | Folder dialog, size of the monitor, language of the system and drawing engine, in C |
| `native/macos/` | Menus, toolbar, sidebar, lists and folder dialog of macOS, in Objective-C, and the `.app` |
| `tests/` | Tests, in the same folders as `src/` |

Other documents: [rules for the code and for agents](AGENTS.md), [human legibility](docs/human-legibility.md),
[visual guide](docs/design/ui-guide.md), [requirements and evidence](odd/tasks/photo-culling.md),
[user tests](odd/qa/user-view.md) and [test photos](fixtures/README.md).

### Limits

- There is no RAW development: the JPEG inside the RAW is used. When that JPEG is small, the photo looks soft at 100 %.
- The same album cannot be open in two windows.
- Albums made by earlier versions stay where they were, in the data folder of the application, and still open.
- The program was called Frame. At the start it moves the earlier data folder to the new one. The
  `FRAME_DECISION_*` variables are no longer read.
- The backup and restore of albums exist in the code, with tests, but the menu does not offer them.
- Apple photo libraries (`*.photoslibrary`) are skipped: they hold internal copies, not your folder of photos.
- If another program edits a photo and does not update the small picture inside it, the first view and the group
  can show the earlier picture.
- On Linux some icons are simpler, because the system does not have the same symbols.

### License

[PolyForm Shield 1.0.0](LICENSE.md). You can use, change and share Apheresis, also in paid work, but not to offer
a product that competes with it, not even a free one. If you share it, include the license and the
[NOTICE](NOTICE) file. The source is available, but this is not open source. This summary does not replace the
license.

---

## Español

Eres fotógrafo y has copiado muchas fotos de tu cámara o de tu celular a una carpeta de tu computadora. Tienes
varias tomas del mismo ángulo y no sabes por cuál decidirte. Este proyecto es para ti.

Apheresis es una aplicación multiplataforma para comparar fotos, agruparlas por similitud y calificarlas, de forma
que te quedes solo con la mejor copia de cada una. La intención es facilitarte ese paso sin entrar a una
aplicación grande. No es un editor de fotos, aunque puede recortarlas en varios ratios.

También muestra cómo se verían las fotos que elijas, todas o solo algunas, en los ratios más populares para redes
sociales y producción profesional. Escribe tus estrellas y otros datos en los metadatos de las fotos, y las
renombra en grupo con patrones como `{álbum} - {año} {mes largo} {día} - {número}`.

> **El nombre:** la aféresis es el procedimiento que separa la sangre en sus componentes para observarlos. La
> aplicación hace lo mismo con tus fotos, y está escrita en [Blood](https://blood-lang.org/).

### Estado

**Versión 0.0.1-alpha (pre-alfa).** Está en pruebas: puede fallar y cambiar sin aviso. Trabaja con copias de tus
fotos.

| Función | Hoy |
| --- | --- |
| Importar una carpeta (ARW, NEF, JPG/JPEG, PNG, WEBP), con o sin subcarpetas, y agrupar por similitud | Disponible |
| Álbumes en una carpeta `.apheresis` junto a las fotos, y álbumes recientes en *Archivo* | Disponible |
| Comparar de 2 a 4 fotos, con 0 a 5 estrellas y descartes | Disponible |
| Guardar estrellas y otros metadatos (XMP), con un botón que dice cuántos cambios faltan | Disponible |
| Filtrar por estrellas, cámara, lente, ISO, apertura, velocidad, fecha y formato | Disponible |
| Workspaces: elegir qué filtros ves y guardar esa vista con un nombre | Disponible |
| Ver ratios en todas las fotos o solo en las marcadas | Disponible |
| Recortar en uno o varios ratios (copias JPEG) | Disponible |
| Renombrar en grupo con patrones, con vista previa y deshacer | Disponible |
| Cambiar el tamaño de las fotos; rueda suave, y `Alt` (`Option`) + rueda para moverse de lado | Disponible |
| Copias HD en segundo plano, con límite de calidad del 40 al 100 % | Disponible |
| Ajustes: idioma (inglés o español), tema, color, contraste, visualización y motor de dibujo | Disponible |
| En Mac, menús, barra de herramientas, barra lateral y ajustes de macOS, con tu color de acento | Disponible |
| Multiplataforma | Esta versión está probada en Windows 11 y en macOS con Apple silicon. Una anterior se probó en Linux |

### Álbumes

*Archivo → Álbum nuevo* pide la carpeta de tus fotos, muestra cuántas tiene y pide un nombre. El álbum es una
carpeta, `<nombre>.apheresis`, que se crea junto a las fotos salvo que elijas otro lugar. Dentro están la base de
datos, las miniaturas y las copias HD. Tus fotos no se mueven ni se copian. Si mueves la carpeta de las fotos, el
álbum va con ellas.

Si importas una carpeta que ya tiene un álbum, Apheresis pregunta si quieres abrirlo o importar la carpeta otra
vez. La segunda opción crea otro álbum que empieza de cero, y el primero no cambia.

La primera carga lee solo el principio de cada foto, donde la cámara guarda una imagen pequeña, y va agrupando
mientras avanza. Las miniaturas nítidas llegan después, empezando por las que están en pantalla. *Archivo →
Regenerar vistas previas* las crea de nuevo sin tocar fotos, estrellas ni ediciones.

**Guardar.** Las estrellas, los descartes y las ediciones quedan en el álbum al momento. El botón *Guardar*
(`Ctrl+S`) los escribe junto a cada foto, en un archivo XMP llamado `<foto>.<extensión>.xmp`. La extensión forma
parte del nombre para que el RAW y el JPEG de una toma nunca compartan archivo. Algunos programas buscan
`<foto>.xmp` y quizá no lo lean.

### Fotos en HD y ajustes

En *Ajustes* se activa o desactiva HD y se elige la calidad máxima. Es un límite: ninguna copia supera el tamaño
de tu monitor. Las copias ocupan alrededor de 1 MB por foto (medido con 338 fotos, un monitor de 2560 px y un
límite del 50 %). Ajustes muestra cuánto ocupan y permite borrarlas al desactivar HD.

En Windows, la ventana se dibuja con Direct3D 12 en la tarjeta gráfica o en el procesador; el cambio se aplica al
volver a abrir. Blood no ofrece Vulkan en Windows. Leer y reducir las fotos usa siempre el procesador.

### Compilar y probar

Hacen falta Blood 0.0.29, LLVM y, en Windows, las Build Tools de Visual Studio. Todo se ejecuta desde la raíz del
repositorio.

```powershell
blood check
blood test --release
blood build --release -o out/apheresis.exe
./out/apheresis.exe            # admite una carpeta o un álbum como argumento
```

- **Windows:** usa PowerShell para la primera compilación. La biblioteca TLS (AWS-LC) viene en un zip que el `tar`
  de Git Bash no sabe leer; el de Windows sí.
- **macOS:** `native/macos/bundle/make_app.sh out/apheresis out` crea `Apheresis.app`, lista para la carpeta
  Aplicaciones. Solo está firmada para el Mac que la creó: en otro, macOS pide permiso la primera vez, en *Ajustes del
  Sistema → Privacidad y seguridad*.
- **Linux:** hacen falta además `wgpu-native`, las bibliotecas de desarrollo de Wayland y `zenity` o `kdialog` para
  elegir carpetas. Las cabeceras de `wgpu-native` deben estar en `/usr/include`, y `BLOOD_CC` debe apuntar a un
  script que llame a `clang -DUI_LINUX_HAS_WGPU=1 "$@"`.

Las sugerencias de estrellas usan `APHERESIS_DECISION_BASE_URL`, `APHERESIS_DECISION_MODEL` y
`APHERESIS_DECISION_API_KEY`. Sin ellas, todo lo demás funciona. Un servidor local es más seguro que una clave para
un servicio remoto.

### Estructura

| Carpeta | Función |
| --- | --- |
| `src/core/` | Lo reutilizable, sin tocar el sistema: EXIF, XMP, imagen, similitud, edición, filtros |
| `src/logic/` | Archivos, álbumes, vistas previas, grupos, exportación, sugerencias |
| `src/bridge/` | Mensajes entre la ventana y los trabajadores en segundo plano |
| `src/ui/` | La ventana: textos, estado, acciones y vistas |
| `src/main.blood` | Entrada: une las partes |
| `native/windows/` | Selector de carpetas, tamaño del monitor, idioma del sistema y motor de dibujo, en C |
| `native/macos/` | Menús, barra de herramientas, barra lateral, listas y selector de carpetas de macOS, en Objective-C, y la `.app` |
| `tests/` | Pruebas, con las mismas carpetas que `src/` |

Otros documentos, en inglés: [reglas del código y para agentes](AGENTS.md),
[código legible](docs/human-legibility.md), [guía visual](docs/design/ui-guide.md),
[requisitos y evidencia](odd/tasks/photo-culling.md), [pruebas de usuario](odd/qa/user-view.md) y
[fotos de prueba](fixtures/README.md).

### Límites

- No hay revelado RAW: se usa el JPEG que lleva dentro. Si ese JPEG es pequeño, la foto se ve suave al 100 %.
- El mismo álbum no puede estar abierto en dos ventanas.
- Los álbumes de versiones anteriores siguen donde estaban, en la carpeta de datos de la aplicación, y se abren.
- El programa se llamaba Frame. Al arrancar, mueve la carpeta de datos anterior a la nueva. Las variables
  `FRAME_DECISION_*` ya no se leen.
- La copia de seguridad y la restauración de álbumes existen en el código, con pruebas, pero el menú no las ofrece.
- Las fototecas de Apple (`*.photoslibrary`) se saltan: contienen copias internas, no tu carpeta de fotos.
- Si otro programa edita una foto sin actualizar la imagen pequeña que lleva dentro, la primera vista y el grupo
  pueden salir con la imagen anterior.
- En Linux algunos iconos son más simples, porque el sistema no trae los mismos símbolos.

### Licencia

[PolyForm Shield 1.0.0](LICENSE.md). Puedes usar, modificar y compartir Apheresis, también en trabajos pagados,
pero no para ofrecer un producto que compita con ella, ni siquiera gratis. Si la compartes, incluye la licencia y
el archivo [NOTICE](NOTICE). El código está disponible, pero no es «open source». Este resumen no sustituye a la
licencia.
