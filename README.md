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
photos in groups with patterns such as `{album} - {year} {month name} {day} - {number}`.

> **The name:** apheresis is the procedure that separates blood into its components to observe them. The
> application does the same with your photos, and it is written in [Blood](https://blood-lang.org/).

### See it in action

The same steps on Windows and on a Mac, recorded at real speed in the real window. The photos are
[public wildlife photos](docs/media/README.md).

**Import a folder.** The photos appear grouped by similarity. Change their size, or lower the similarity to get
more groups.

<p align="center">
  <img src="docs/media/windows-import.gif" width="800" alt="Windows: 16 photos, 240 MB, grouped after creating the album"><br>
  <em>Windows: 16 photos, 240 MB, grouped after creating the album</em>
</p>

<p align="center">
  <img src="docs/media/mac-import.gif" width="800" alt="macOS: the same folder, with the toolbar and the sidebar of the system"><br>
  <em>macOS: the same folder, with the toolbar and the sidebar of the system</em>
</p>

**Compare similar shots.** Mark 2 to 4 photos, zoom in and drag one: they all move together. Keep the best one and
give it stars.

<p align="center">
  <img src="docs/media/windows-compare.gif" width="800" alt="Windows: three shots of the same scene, at the same point and zoom"><br>
  <em>Windows: three shots of the same scene, at the same point and zoom</em>
</p>

<p align="center">
  <img src="docs/media/mac-compare.gif" width="800" alt="macOS: the same comparison"><br>
  <em>macOS: the same comparison</em>
</p>

**See and crop ratios.** See all the photos in 4:5, then crop one in several ratios at the same time. The original
does not change.

<p align="center">
  <img src="docs/media/windows-crop.gif" width="800" alt="Windows: preview in 4:5, then a crop in 1:1, 4:5 and 16:9"><br>
  <em>Windows: preview in 4:5, then a crop in 1:1, 4:5 and 16:9</em>
</p>

<p align="center">
  <img src="docs/media/mac-crop.gif" width="800" alt="macOS: the same, from the toolbar and the context menu"><br>
  <em>macOS: the same, from the toolbar and the context menu</em>
</p>

**Rate, filter and rename.** Give stars, see only the photos that have them, and rename a group with a pattern.
The preview shows each name before the change, and you can undo it.

<p align="center">
  <img src="docs/media/windows-organise.gif" width="800" alt="Windows: stars, filter and rename with a pattern"><br>
  <em>Windows: stars, filter and rename with a pattern</em>
</p>

<p align="center">
  <img src="docs/media/mac-organise.gif" width="800" alt="macOS: the same, with the context menu"><br>
  <em>macOS: the same, with the context menu</em>
</p>

**Make it yours.** Light or dark theme, nine colours and high contrast.

<p align="center">
  <img src="docs/media/windows-settings.gif" width="800" alt="Windows: the settings"><br>
  <em>Windows: the settings</em>
</p>

<p align="center">
  <img src="docs/media/mac-settings.gif" width="800" alt="macOS: the settings in their own window"><br>
  <em>macOS: the settings in their own window</em>
</p>

### Status

**Version 0.1.1-alpha (pre-alpha).** It is being tested: it can fail, and it can change without notice. Work with
copies of your photos.

[Download the installer](https://github.com/CodedSpirit-dev/apheresis/releases) of your system:

| System | File | How to install it |
| --- | --- | --- |
| Windows 11 | `Apheresis-windows-setup.exe` | Open it. It does not need an administrator |
| macOS, Apple silicon | `Apheresis-macos-arm64.pkg` | Open it |
| Ubuntu and Debian | `apheresis_<version>_amd64.deb` | Open it with App Center or Software, and choose *Install* |
| Arch Linux, CachyOS and family | `Apheresis-arch-installer.tar.gz` | Extract it and run `install-apheresis.sh` |

The installers are not signed with a paid certificate. Windows shows *More info → Run anyway*. macOS blocks the file
the first time, and you allow it in *System Settings → Privacy & Security*. Uninstalling keeps your albums and photos.

| Feature | Today |
| --- | --- |
| Import a folder (ARW, NEF, DNG, HEIC/HEIF, JPG/JPEG, PNG, WEBP), with or without subfolders, and group by similarity | Available |
| Develop the RAW to compare and crop it, with the colours of your camera | Available |
| Albums kept in a `.apheresis` folder beside the photos, and recent albums in *File* | Available |
| Compare 2 to 4 photos, with 0 to 5 stars and discards | Available |
| Save stars and other metadata (XMP), with a button that shows how many changes are waiting | Available |
| Filter by stars, camera, lens, ISO, aperture, shutter speed, date and format | Available |
| Workspaces: choose which filters you see, and save that view with a name | Available |
| See ratios on all the photos or only on the marked ones | Available |
| Crop in one or several ratios (JPEG copies) | Available |
| Rename in groups with patterns, with a preview and undo | Available |
| Change the size of the photos; smooth wheel, and `Alt` (`Option`) + wheel to move sideways | Available |
| HD copies in the background, no larger than the cards of your monitor | Available |
| Star suggestions from Claude, Claude Code, OpenAI, Gemini, DeepSeek, OpenRouter, LM Studio or another compatible server | Available |
| Settings: language (English or Spanish), theme, colour, contrast, display and drawing engine | Available |
| On a Mac, menus, toolbar, sidebar and settings of macOS, with the accent colour you chose | Available |
| Multiplatform | Tested on Windows 11, macOS with Apple silicon, Ubuntu 26.04, Debian 13 and CachyOS |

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

### Photo formats

- **RAW (ARW, NEF, DNG).** The cards show the JPEG that your camera left inside the RAW, which is fast. When you compare or
  crop, Apheresis develops the data of the sensor and learns the colours from that JPEG. Tested with files of the Sony
  α1, α7 III and α7 IV, of the Nikon Z 8 and older Nikon cameras, and with DNG files of a phone. NEF files with *High Efficiency*
  compression are not developed: their JPEG is used.
- **HEIC and HEIF.** Your system decodes them. On Windows you need two extensions of Microsoft Store: *HEIF Image Extensions*
  and *HEVC Video Extensions*. On Linux the package brings what is needed. If something is missing, the photo says what to install.

### HD photos and settings

HD can be turned on or off in *Settings*. The copies are only for the cards, and a card never takes more than half of
your monitor, so that is their 100 %: 1920 pixels on a 4K monitor and 3840 on an 8K one. Compare and crop always use
the original photo. You can make the copies smaller, down to 40 %, to save space. Settings shows the space they take and can delete
them when HD is off.

On Windows the window is drawn with Direct3D 12 by the graphics card or by the processor; a change applies the
next time you open it. Blood does not offer Vulkan on Windows. Reading and reducing photos always uses the
processor.

### AI services

An AI service can suggest stars. It is optional: in *Settings → AI service*, choose one, write its key and check the
connection.

- **What it receives:** measured signals, such as sharpness and exposure, as text. It never receives your photos.
- **Your key** is kept in the keyring of your system, not in a file, and is sent only to that service.
- **Claude Code** uses the program that you already installed, with your own session, and needs no key.
- **LM Studio** works on your computer, without a key and without the Internet.
- Each photo is one question. Most of the services charge for it, or count it against your plan.
- A suggestion changes no star until you accept it.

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
- **Linux:** you also need `clang` 19 or later, `wgpu-native`, `zenity` or `kdialog`, and the development files of
  `libwayland`, `libxkbcommon`, `libxcb1`, `libxcb-randr0`, `libharfbuzz`, `libfontconfig` and `libfreetype`. The headers of
  `wgpu-native` must be in `/usr/include`, and `BLOOD_CC` must point to a script that calls
  `clang -DUI_LINUX_HAS_WGPU=1 "$@"`.
- **Installers:** `native/windows/installer/make_installer.sh` (needs NSIS and ImageMagick),
  `native/macos/installer/make_pkg.sh` and `native/linux/make_packages.sh`. Each one says how to use it.

The variables `APHERESIS_DECISION_BASE_URL`, `APHERESIS_DECISION_MODEL` and `APHERESIS_DECISION_API_KEY` also set an AI
service.

### Structure

| Folder | Function |
| --- | --- |
| `src/core/` | What can be reused and never touches the system: EXIF, XMP, image, similarity, editing, filters |
| `src/logic/` | Files, albums, previews, groups, export, suggestions |
| `src/bridge/` | Messages between the window and the workers in the background |
| `src/ui/` | The window: texts, state, actions and views |
| `src/main.blood` | Start: joins the parts |
| `native/windows/` | Folder dialog, monitor, language, drawing engine, HEIC and keyring, in C, and the installer |
| `native/linux/` | The same for Linux, in C, and the packages |
| `native/macos/` | Menus, toolbar, sidebar, lists, folder dialog, HEIC and keyring of macOS, in Objective-C, the `.app` and the installer |
| `tests/` | Tests, in the same folders as `src/` |

Other documents: [rules for the code and for agents](AGENTS.md), [human legibility](docs/human-legibility.md),
[visual guide](docs/design/ui-guide.md), [requirements and evidence](odd/tasks/photo-culling.md),
[user tests](odd/qa/user-view.md) and [test photos](fixtures/README.md).

### Limits

- RAW development has no controls: Apheresis is not an editor.
- An album opened with this version does not open with an earlier one.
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

### Cómo se ve

Los mismos pasos en Windows y en Mac, grabados a velocidad real en la ventana real, con los textos en inglés. Las
fotos son [fotos públicas de fauna](docs/media/README.md).

**Importar una carpeta.** Las fotos aparecen agrupadas por similitud. Cambia su tamaño, o baja la similitud para
tener más grupos.

<p align="center">
  <img src="docs/media/windows-import.gif" width="800" alt="Windows: 16 fotos, 240 MB, agrupadas al crear el álbum"><br>
  <em>Windows: 16 fotos, 240 MB, agrupadas al crear el álbum</em>
</p>

<p align="center">
  <img src="docs/media/mac-import.gif" width="800" alt="macOS: la misma carpeta, con la barra de herramientas y la barra lateral del sistema"><br>
  <em>macOS: la misma carpeta, con la barra de herramientas y la barra lateral del sistema</em>
</p>

**Comparar tomas parecidas.** Marca de 2 a 4 fotos, acércate y arrastra una: todas se mueven juntas. Quédate con la
mejor y ponle estrellas.

<p align="center">
  <img src="docs/media/windows-compare.gif" width="800" alt="Windows: tres tomas de la misma escena, en el mismo punto y con el mismo zoom"><br>
  <em>Windows: tres tomas de la misma escena, en el mismo punto y con el mismo zoom</em>
</p>

<p align="center">
  <img src="docs/media/mac-compare.gif" width="800" alt="macOS: la misma comparación"><br>
  <em>macOS: la misma comparación</em>
</p>

**Ver y recortar ratios.** Mira todas las fotos en 4:5 y recorta una en varios ratios a la vez. La original no
cambia.

<p align="center">
  <img src="docs/media/windows-crop.gif" width="800" alt="Windows: vista en 4:5 y recorte en 1:1, 4:5 y 16:9"><br>
  <em>Windows: vista en 4:5 y recorte en 1:1, 4:5 y 16:9</em>
</p>

<p align="center">
  <img src="docs/media/mac-crop.gif" width="800" alt="macOS: lo mismo, desde la barra de herramientas y el menú contextual"><br>
  <em>macOS: lo mismo, desde la barra de herramientas y el menú contextual</em>
</p>

**Calificar, filtrar y renombrar.** Pon estrellas, mira solo las fotos que las tienen y renombra un grupo con un
patrón. La vista previa enseña cada nombre antes del cambio, y se puede deshacer.

<p align="center">
  <img src="docs/media/windows-organise.gif" width="800" alt="Windows: estrellas, filtro y renombrado con un patrón"><br>
  <em>Windows: estrellas, filtro y renombrado con un patrón</em>
</p>

<p align="center">
  <img src="docs/media/mac-organise.gif" width="800" alt="macOS: lo mismo, con el menú contextual"><br>
  <em>macOS: lo mismo, con el menú contextual</em>
</p>

**A tu gusto.** Tema claro u oscuro, nueve colores y contraste alto.

<p align="center">
  <img src="docs/media/windows-settings.gif" width="800" alt="Windows: los ajustes"><br>
  <em>Windows: los ajustes</em>
</p>

<p align="center">
  <img src="docs/media/mac-settings.gif" width="800" alt="macOS: los ajustes en su propia ventana"><br>
  <em>macOS: los ajustes en su propia ventana</em>
</p>

### Estado

**Versión 0.1.1-alpha (pre-alfa).** Está en pruebas: puede fallar y cambiar sin aviso. Trabaja con copias de tus
fotos.

[Descarga el instalador](https://github.com/CodedSpirit-dev/apheresis/releases) de tu sistema:

| Sistema | Archivo | Cómo se instala |
| --- | --- | --- |
| Windows 11 | `Apheresis-windows-setup.exe` | Ábrelo. No necesita administrador |
| macOS, Apple silicon | `Apheresis-macos-arm64.pkg` | Ábrelo |
| Ubuntu y Debian | `apheresis_<versión>_amd64.deb` | Ábrelo con App Center o Software y elige *Instalar* |
| Arch Linux, CachyOS y familia | `Apheresis-arch-installer.tar.gz` | Extráelo y ejecuta `install-apheresis.sh` |

Los instaladores no están firmados con un certificado de pago. Windows muestra *Más información → Ejecutar de todas
formas*. macOS bloquea el archivo la primera vez, y lo permites en *Ajustes del Sistema → Privacidad y seguridad*.
Al desinstalar, tus álbumes y fotos se quedan.

| Función | Hoy |
| --- | --- |
| Importar una carpeta (ARW, NEF, DNG, HEIC/HEIF, JPG/JPEG, PNG, WEBP), con o sin subcarpetas, y agrupar por similitud | Disponible |
| Revelar el RAW para compararlo y recortarlo, con los colores de tu cámara | Disponible |
| Álbumes en una carpeta `.apheresis` junto a las fotos, y álbumes recientes en *Archivo* | Disponible |
| Comparar de 2 a 4 fotos, con 0 a 5 estrellas y descartes | Disponible |
| Guardar estrellas y otros metadatos (XMP), con un botón que dice cuántos cambios faltan | Disponible |
| Filtrar por estrellas, cámara, lente, ISO, apertura, velocidad, fecha y formato | Disponible |
| Workspaces: elegir qué filtros ves y guardar esa vista con un nombre | Disponible |
| Ver ratios en todas las fotos o solo en las marcadas | Disponible |
| Recortar en uno o varios ratios (copias JPEG) | Disponible |
| Renombrar en grupo con patrones, con vista previa y deshacer | Disponible |
| Cambiar el tamaño de las fotos; rueda suave, y `Alt` (`Option`) + rueda para moverse de lado | Disponible |
| Copias HD en segundo plano, nunca mayores que las tarjetas de tu monitor | Disponible |
| Sugerencias de estrellas con Claude, Claude Code, OpenAI, Gemini, DeepSeek, OpenRouter, LM Studio u otro servidor compatible | Disponible |
| Ajustes: idioma (inglés o español), tema, color, contraste, visualización y motor de dibujo | Disponible |
| En Mac, menús, barra de herramientas, barra lateral y ajustes de macOS, con tu color de acento | Disponible |
| Multiplataforma | Probada en Windows 11, macOS con Apple silicon, Ubuntu 26.04, Debian 13 y CachyOS |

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

### Formatos de foto

- **RAW (ARW, NEF, DNG).** Las tarjetas muestran el JPEG que tu cámara dejó dentro del RAW, que es rápido. Al comparar o
  recortar, Apheresis revela los datos del sensor y aprende los colores de ese JPEG. Probado con archivos de las Sony α1,
  α7 III y α7 IV, de la Nikon Z 8 y de cámaras Nikon anteriores, y con DNG de un teléfono. Los NEF con compresión *High Efficiency*
  no se revelan: se usa su JPEG.
- **HEIC y HEIF.** Los decodifica tu sistema. En Windows hacen falta dos extensiones de Microsoft Store: *Extensiones de
  imagen HEIF* y *Extensiones de vídeo HEVC*. En Linux, el paquete trae lo necesario. Si falta algo, la foto dice qué instalar.

### Fotos en HD y ajustes

En *Ajustes* se activa o desactiva HD. Las copias son solo para las tarjetas, y una tarjeta nunca ocupa más de la mitad
de tu monitor, así que ese es su 100 %: 1920 píxeles en un monitor 4K y 3840 en uno 8K. Comparar y recortar usan
siempre la foto original. Puedes hacer las copias más pequeñas, hasta el 40 %, para ahorrar espacio. Ajustes muestra cuánto ocupan y
permite borrarlas al desactivar HD.

En Windows, la ventana se dibuja con Direct3D 12 en la tarjeta gráfica o en el procesador; el cambio se aplica al
volver a abrir. Blood no ofrece Vulkan en Windows. Leer y reducir las fotos usa siempre el procesador.

### Servicios de IA

Un servicio de IA puede sugerir estrellas. Es opcional: en *Ajustes → Servicio de IA*, elige uno, escribe su clave y
comprueba la conexión.

- **Qué recibe:** señales medidas, como nitidez y exposición, en texto. Nunca recibe tus fotos.
- **Tu clave** se guarda en el llavero de tu sistema, no en un archivo, y solo se envía a ese servicio.
- **Claude Code** usa el programa que ya tienes instalado, con tu propia sesión, y no necesita clave.
- **LM Studio** funciona en tu computadora, sin clave y sin Internet.
- Cada foto es una pregunta. La mayoría de los servicios la cobran o la descuentan de tu plan.
- Una sugerencia no cambia ninguna estrella hasta que la aceptas.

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
- **Linux:** hacen falta además `clang` 19 o posterior, `wgpu-native`, `zenity` o `kdialog`, y los archivos de desarrollo de
  `libwayland`, `libxkbcommon`, `libxcb1`, `libxcb-randr0`, `libharfbuzz`, `libfontconfig` y `libfreetype`. Las cabeceras de
  `wgpu-native` deben estar en `/usr/include`, y `BLOOD_CC` debe apuntar a un script que llame a
  `clang -DUI_LINUX_HAS_WGPU=1 "$@"`.
- **Instaladores:** `native/windows/installer/make_installer.sh` (necesita NSIS e ImageMagick),
  `native/macos/installer/make_pkg.sh` y `native/linux/make_packages.sh`. Cada uno dice cómo se usa.

Las variables `APHERESIS_DECISION_BASE_URL`, `APHERESIS_DECISION_MODEL` y `APHERESIS_DECISION_API_KEY` también configuran
un servicio de IA.

### Estructura

| Carpeta | Función |
| --- | --- |
| `src/core/` | Lo reutilizable, sin tocar el sistema: EXIF, XMP, imagen, similitud, edición, filtros |
| `src/logic/` | Archivos, álbumes, vistas previas, grupos, exportación, sugerencias |
| `src/bridge/` | Mensajes entre la ventana y los trabajadores en segundo plano |
| `src/ui/` | La ventana: textos, estado, acciones y vistas |
| `src/main.blood` | Entrada: une las partes |
| `native/windows/` | Selector de carpetas, monitor, idioma, motor de dibujo, HEIC y llavero, en C, y el instalador |
| `native/linux/` | Lo mismo para Linux, en C, y los paquetes |
| `native/macos/` | Menús, barra de herramientas, barra lateral, listas, selector de carpetas, HEIC y llavero de macOS, en Objective-C, la `.app` y el instalador |
| `tests/` | Pruebas, con las mismas carpetas que `src/` |

Otros documentos, en inglés: [reglas del código y para agentes](AGENTS.md),
[código legible](docs/human-legibility.md), [guía visual](docs/design/ui-guide.md),
[requisitos y evidencia](odd/tasks/photo-culling.md), [pruebas de usuario](odd/qa/user-view.md) y
[fotos de prueba](fixtures/README.md).

### Límites

- El revelado RAW no tiene controles: Apheresis no es un editor.
- Un álbum abierto con esta versión no se abre con una anterior.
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
