# Apheresis

**Apheresis grinding in blood**

[English](#english) · [Español](#español)

## English

Apheresis is for photographers. You copy many photos from a camera or a phone to a folder on your computer. Some
photos show the same scene from the same angle, and it is difficult to select the best one.

Apheresis is an application for Windows, macOS and Linux. It compares photos, puts similar photos in groups and lets you
give stars to them. Then you can find and keep the best photo of each group. You do not have to open a large
application for this step. Apheresis is not a photo editor, but it can crop a photo in many ratios.

Apheresis also shows the photos in the most popular ratios for social networks and professional work. You can use this
preview with all the photos or only with some of them. Apheresis writes your stars and other data in the metadata of the
photos. It also renames groups of photos with patterns, such as `{album} - {year} {month name} {day} - {number}`.

> **The name:** apheresis is the procedure that divides blood into its components to examine them. The application does
> the same with your photos. Its language is [Blood](https://blood-lang.org/).

### See it in action

These recordings show the same steps on Windows and on a Mac. They show the real window at its real speed. The photos are
[public photos of wild animals](docs/media/README.md).

**Import a folder.** Apheresis puts similar photos in groups. You can change the size of the photos. To get more groups,
change the similarity.

<p align="center">
  <img src="docs/media/windows-import.gif" width="800" alt="Windows: 16 photos, 240 MB, in groups after the creation of the album"><br>
  <em>Windows: 16 photos, 240 MB, in groups after the creation of the album</em>
</p>

<p align="center">
  <img src="docs/media/mac-import.gif" width="800" alt="macOS: the same folder, with the toolbar and the sidebar of the system"><br>
  <em>macOS: the same folder, with the toolbar and the sidebar of the system</em>
</p>

**Compare similar shots.** Mark 2 to 4 photos. Zoom in and drag one photo: all the photos move together. Then give stars to
the best photo.

<p align="center">
  <img src="docs/media/windows-compare.gif" width="800" alt="Windows: three shots of the same scene, at the same point and with the same zoom"><br>
  <em>Windows: three shots of the same scene, at the same point and with the same zoom</em>
</p>

<p align="center">
  <img src="docs/media/mac-compare.gif" width="800" alt="macOS: the same comparison"><br>
  <em>macOS: the same comparison</em>
</p>

**See and crop ratios.** See all the photos in 4:5. Then crop one photo in many ratios at the same time. The original does
not change.

<p align="center">
  <img src="docs/media/windows-crop.gif" width="800" alt="Windows: preview in 4:5, then a crop in 1:1, 4:5 and 16:9"><br>
  <em>Windows: preview in 4:5, then a crop in 1:1, 4:5 and 16:9</em>
</p>

<p align="center">
  <img src="docs/media/mac-crop.gif" width="800" alt="macOS: the same steps, from the toolbar and the context menu"><br>
  <em>macOS: the same steps, from the toolbar and the context menu</em>
</p>

**Rate, filter and rename.** Give stars to the photos. Use a filter to see only the photos with stars. Rename a group with a
pattern. The preview shows each new name before the change, and you can undo the change.

<p align="center">
  <img src="docs/media/windows-organise.gif" width="800" alt="Windows: stars, filter and new names from a pattern"><br>
  <em>Windows: stars, filter and new names from a pattern</em>
</p>

<p align="center">
  <img src="docs/media/mac-organise.gif" width="800" alt="macOS: the same steps, with the context menu"><br>
  <em>macOS: the same steps, with the context menu</em>
</p>

**Change the appearance.** Apheresis has a light theme and a dark theme, nine colors and high contrast.

<p align="center">
  <img src="docs/media/windows-settings.gif" width="800" alt="Windows: the settings"><br>
  <em>Windows: the settings</em>
</p>

<p align="center">
  <img src="docs/media/mac-settings.gif" width="800" alt="macOS: the settings in a separate window"><br>
  <em>macOS: the settings in a separate window</em>
</p>

### Status

**Version 0.1.1-alpha (pre-alpha).** Use copies of your photos. This is a test version: it can fail, and it can change
without a notice.

[Download the installer](https://github.com/CodedSpirit-dev/apheresis/releases) for your system:

| System | File | Installation |
| --- | --- | --- |
| Windows 11 | `Apheresis-windows-setup.exe` | Open the file. An administrator is not necessary |
| macOS, Apple silicon | `Apheresis-macos-arm64.pkg` | Open the file |
| Ubuntu and Debian | `apheresis_<version>_amd64.deb` | Open the file with App Center or Software. Then click *Install* |
| Arch Linux, CachyOS and related systems | `Apheresis-arch-installer.tar.gz` | Extract the file. Then run `install-apheresis.sh` |

The installers do not have a paid certificate, and the system shows a warning:

- **Windows:** click *More info → Run anyway*.
- **macOS:** the system blocks the file the first time. Open *System Settings → Privacy & Security* and give permission.

If you uninstall Apheresis, your albums and photos stay on the computer.

| Function | Status |
| --- | --- |
| Import a folder (ARW, NEF, DNG, HEIC/HEIF, JPG/JPEG, PNG, WEBP), with or without subfolders, and group similar photos | Available |
| Develop the RAW for comparison and crop, with the colors of your camera | Available |
| Albums in a `.apheresis` folder adjacent to the photos, and recent albums in *File* | Available |
| Compare 2 to 4 photos, with 0 to 5 stars and discards | Available |
| Save stars and other metadata (XMP), with a button that shows the number of changes to save | Available |
| Filter by stars, camera, lens, ISO, aperture, shutter speed, date and format | Available |
| Workspaces: select the filters that you see, and save that view with a name | Available |
| See ratios on all the photos or only on the marked photos | Available |
| Crop in one or more ratios (JPEG copies) | Available |
| Rename groups with patterns, with a preview and undo | Available |
| Change the size of the photos. Smooth wheel, and `Alt` (`Option`) + wheel to move to the side | Available |
| HD copies in the background, not larger than the cards of your monitor | Available |
| Star suggestions from Claude, Claude Code, OpenAI, Gemini, DeepSeek, OpenRouter, LM Studio or a different compatible server | Available |
| Settings: language (English or Spanish), theme, color, contrast, display and drawing engine | Available |
| On a Mac: menus, toolbar, sidebar and settings of macOS, with your accent color | Available |
| Operation on more than one system | Tested on Windows 11, macOS with Apple silicon, Ubuntu 26.04, Debian 13 and CachyOS |

### Albums

To make an album:

1. Click *File → New album*.
2. Select the folder of your photos. Apheresis shows the number of photos.
3. Write a name for the album.

The album is a folder with the name `<name>.apheresis`. Apheresis puts it adjacent to the photos, or in a different location
that you select. It contains the database, the thumbnails and the HD copies. Apheresis does not move or copy your photos.
If you move the folder of the photos, the album moves with them.

If you import a folder that has an album, Apheresis asks a question. You can open that album, or import the folder again. The
second option makes a new, empty album, and the first album does not change.

The first load reads only the start of each photo, which contains a small image from the camera. During the load, Apheresis
makes the groups. After that, it makes the sharp thumbnails. It starts with the photos on the screen. To make the thumbnails
again, click *File → Regenerate previews*. This does not change photos, stars or edits.

**Save.** The album saves stars, discards and edits immediately. To write them adjacent to each photo, click *Save* (`Ctrl+S`).
Apheresis writes an XMP file with the name `<photo>.<extension>.xmp`. The name contains the extension, thus the RAW and the JPEG
of one shot have different files. Some programs look for `<photo>.xmp`, and possibly cannot read this file.

### Photo formats

- **RAW (ARW, NEF, DNG).** The cards show the JPEG that the camera put in the RAW, because this is fast. For comparison and
  crop, Apheresis develops the data of the sensor. It gets the colors from that JPEG. We tested files from the Sony α1, α7 III
  and α7 IV, from older Nikon cameras, and DNG files from a phone.
- **HEIC and HEIF.** Your system decodes them. On Windows, install two extensions from Microsoft Store: *HEIF Image Extensions*
  and *HEVC Video Extensions*. On Linux, the package installs the necessary files. If a component is missing, the photo shows
  its name.

### HD photos and settings

You can set HD to on or off in *Settings*. The HD copies are only for the cards. A card never uses more than half of the
monitor, and this width is the 100 % value: 1920 pixels on a 4K monitor and 3840 pixels on an 8K monitor. Comparison and crop
always use the original. To save space, you can decrease the size of the copies to a minimum of 40 %. *Settings* shows the
space that the copies use. When HD is off, you can delete them.

On Windows, Direct3D 12 draws the window with the graphics card or with the processor. If you change this setting, close the
application and open it again. Blood does not have Vulkan on Windows. The processor always reads the photos and decreases
their size.

### AI services

An AI service can suggest stars. This function is optional. To connect a service:

1. Open *Settings → AI service*.
2. Select a service.
3. Write its key.
4. Do a check of the connection.

- **Data that the service receives:** measured signals as text, such as sharpness and exposure. It never receives your photos.
- **Your key:** the keyring of your system holds the key, not a file. Apheresis sends it only to that service.
- **Claude Code:** Apheresis uses the program on your computer and your own session. A key is not necessary.
- **LM Studio:** it operates on your computer. A key and an Internet connection are not necessary.
- **Cost:** each photo is one question. Most services charge money for each question, or subtract it from your plan.
- **Your stars:** a suggestion does not change your stars until you accept it.

### Build and test

Install Blood 0.0.29 and LLVM. On Windows, also install the Visual Studio Build Tools. Run all the commands from the root of the
repository.

```powershell
blood check
blood test --release
blood build --release -o out/apheresis.exe
./out/apheresis.exe            # the argument can be a folder or an album
```

- **Windows:** use PowerShell for the first build. The TLS library (AWS-LC) is in a zip file. The `tar` of Git Bash cannot read
  it, but the `tar` of Windows can.
- **macOS:** `native/macos/bundle/make_app.sh out/apheresis out` makes `Apheresis.app` for the Applications folder. The signature
  is only for the Mac that made it. On a different Mac, give permission in *System Settings → Privacy & Security* the first time.
- **Linux:** also install `clang` 19 or later, `wgpu-native`, and `zenity` or `kdialog`. Install the development files of
  `libwayland`, `libxkbcommon`, `libxcb1`, `libxcb-randr0`, `libharfbuzz`, `libfontconfig` and `libfreetype`. Put the headers of
  `wgpu-native` in `/usr/include`. Set `BLOOD_CC` to a script that calls `clang -DUI_LINUX_HAS_WGPU=1 "$@"`.
- **Installers:** use `native/windows/installer/make_installer.sh` (with NSIS and ImageMagick),
  `native/macos/installer/make_pkg.sh` and `native/linux/make_packages.sh`. Each script contains its instructions.

You can also set an AI service with the variables `APHERESIS_DECISION_BASE_URL`, `APHERESIS_DECISION_MODEL` and
`APHERESIS_DECISION_API_KEY`.

### Structure

| Folder | Function |
| --- | --- |
| `src/core/` | Parts that do not use the system: EXIF, XMP, image, similarity, edits, filters |
| `src/logic/` | Files, albums, previews, groups, export, suggestions |
| `src/bridge/` | Messages between the window and the background workers |
| `src/ui/` | The window: texts, state, actions and views |
| `src/main.blood` | Start: connects the parts |
| `native/windows/` | Folder dialog, monitor, language, drawing engine, HEIC and keyring, in C, and the installer |
| `native/linux/` | The same functions for Linux, in C, and the packages |
| `native/macos/` | Menus, toolbar, sidebar, lists, folder dialog, HEIC and keyring of macOS, in Objective-C, the `.app` and the installer |
| `tests/` | Tests, in the same folders as `src/` |

Other documents: [rules for the code and for agents](AGENTS.md), [rules for text](docs/language.md),
[human legibility](docs/human-legibility.md), [visual guide](docs/design/ui-guide.md),
[requirements and evidence](odd/tasks/photo-culling.md), [user tests](odd/qa/user-view.md) and
[test photos](fixtures/README.md).

### Limits

- Apheresis does not develop Nikon HE or HE★ NEF files: it uses the JPEG inside them.
- The development of a RAW has no controls: Apheresis is not an editor.
- An earlier version cannot open an album after you open it with this version.
- Two windows cannot open the same album at the same time.
- Albums from earlier versions stay in the data folder of the application. You can open them.
- The initial name of the program was Frame. At the start, the program moves the old data folder to the new one. It does not
  read the `FRAME_DECISION_*` variables.
- The code contains the backup and the restore of albums, with tests, but the menu does not show them.
- Apheresis does not read Apple photo libraries (`*.photoslibrary`). They contain internal copies, not your folder of photos.
- A different program can edit a photo and not change the small image inside it. Then the first view and the group can show the
  old image.
- On Linux, some icons are simpler, because the system does not have the same symbols.

### License

The license is [PolyForm Shield 1.0.0](LICENSE.md). You can use, change and share Apheresis, also for paid work. You cannot
use it to supply a product that competes with it, even if that product is free. If you share Apheresis, include the license and
the [NOTICE](NOTICE) file. The source is available, but this is not open source. This summary does not replace the license.

---

## Español

Apheresis es para fotógrafos. Un fotógrafo copia muchas fotos de una cámara o de un teléfono a una carpeta de su
computadora. Algunas fotos muestran la misma escena desde el mismo ángulo, y es difícil seleccionar la mejor.

Apheresis es una aplicación para Windows, macOS y Linux. Compara fotos, agrupa las fotos similares y ayuda a calificar las
fotos con estrellas. Después, el usuario puede conservar la mejor foto de cada grupo. No es necesario abrir una aplicación
grande para este paso. Apheresis no es un editor de fotos, pero puede recortar una foto en muchos ratios.

Apheresis también muestra las fotos en los ratios más populares para redes sociales y trabajo profesional. El usuario puede
utilizar esta vista previa con todas las fotos o solo con algunas. Apheresis escribe las estrellas y otros datos en los
metadatos de las fotos. También renombra grupos de fotos con patrones, por ejemplo
`{álbum} - {año} {mes largo} {día} - {número}`.

> **El nombre:** la aféresis es el procedimiento que separa la sangre en sus componentes para examinar cada componente. La
> aplicación hace lo mismo con las fotos. Su lenguaje es [Blood](https://blood-lang.org/).

### Demostración

Estas grabaciones muestran los mismos pasos en Windows y en Mac. Muestran la ventana real a su velocidad real, con los textos
en inglés. Las fotos son [fotos públicas de animales salvajes](docs/media/README.md).

**Importar una carpeta.** Apheresis agrupa las fotos similares. El usuario puede cambiar el tamaño de las fotos. Para tener
más grupos, cambiar la similitud.

<p align="center">
  <img src="docs/media/windows-import.gif" width="800" alt="Windows: 16 fotos, 240 MB, en grupos después de la creación del álbum"><br>
  <em>Windows: 16 fotos, 240 MB, en grupos después de la creación del álbum</em>
</p>

<p align="center">
  <img src="docs/media/mac-import.gif" width="800" alt="macOS: la misma carpeta, con la barra de herramientas y la barra lateral del sistema"><br>
  <em>macOS: la misma carpeta, con la barra de herramientas y la barra lateral del sistema</em>
</p>

**Comparar tomas similares.** Marcar de 2 a 4 fotos. Ampliar y arrastrar una foto: todas las fotos cambian de posición a la vez.
Después, calificar la mejor foto con estrellas.

<p align="center">
  <img src="docs/media/windows-compare.gif" width="800" alt="Windows: tres tomas de la misma escena, en el mismo punto y con la misma ampliación"><br>
  <em>Windows: tres tomas de la misma escena, en el mismo punto y con la misma ampliación</em>
</p>

<p align="center">
  <img src="docs/media/mac-compare.gif" width="800" alt="macOS: la misma comparación"><br>
  <em>macOS: la misma comparación</em>
</p>

**Ver y recortar ratios.** Ver todas las fotos en 4:5. Después, recortar una foto en muchos ratios a la vez. El original no
cambia.

<p align="center">
  <img src="docs/media/windows-crop.gif" width="800" alt="Windows: vista previa en 4:5 y recorte en 1:1, 4:5 y 16:9"><br>
  <em>Windows: vista previa en 4:5 y recorte en 1:1, 4:5 y 16:9</em>
</p>

<p align="center">
  <img src="docs/media/mac-crop.gif" width="800" alt="macOS: los mismos pasos, desde la barra de herramientas y el menú contextual"><br>
  <em>macOS: los mismos pasos, desde la barra de herramientas y el menú contextual</em>
</p>

**Calificar, filtrar y renombrar.** Calificar las fotos con estrellas. Utilizar un filtro para ver solo las fotos con estrellas.
Renombrar un grupo con un patrón. La vista previa muestra cada nombre nuevo antes del cambio, y el usuario puede deshacer el
cambio.

<p align="center">
  <img src="docs/media/windows-organise.gif" width="800" alt="Windows: estrellas, filtro y nombres nuevos con un patrón"><br>
  <em>Windows: estrellas, filtro y nombres nuevos con un patrón</em>
</p>

<p align="center">
  <img src="docs/media/mac-organise.gif" width="800" alt="macOS: los mismos pasos, con el menú contextual"><br>
  <em>macOS: los mismos pasos, con el menú contextual</em>
</p>

**Cambiar la apariencia.** Apheresis tiene un tema claro, un tema oscuro, nueve colores y contraste alto.

<p align="center">
  <img src="docs/media/windows-settings.gif" width="800" alt="Windows: los ajustes"><br>
  <em>Windows: los ajustes</em>
</p>

<p align="center">
  <img src="docs/media/mac-settings.gif" width="800" alt="macOS: los ajustes en una ventana separada"><br>
  <em>macOS: los ajustes en una ventana separada</em>
</p>

### Estado

**Versión 0.1.1-alpha (pre-alfa).** Utilizar copias de las fotos. Esta es una versión de prueba: puede fallar y puede cambiar
sin aviso.

[Descargar el instalador](https://github.com/CodedSpirit-dev/apheresis/releases) para el sistema correcto:

| Sistema | Archivo | Instalación |
| --- | --- | --- |
| Windows 11 | `Apheresis-windows-setup.exe` | Abrir el archivo. Un administrador no es necesario |
| macOS, Apple silicon | `Apheresis-macos-arm64.pkg` | Abrir el archivo |
| Ubuntu y Debian | `apheresis_<versión>_amd64.deb` | Abrir el archivo con App Center o Software. Después, hacer clic en *Instalar* |
| Arch Linux, CachyOS y sistemas relacionados | `Apheresis-arch-installer.tar.gz` | Extraer el archivo. Después, ejecutar `install-apheresis.sh` |

Los instaladores no tienen un certificado de pago, y el sistema muestra un aviso:

- **Windows:** hacer clic en *Más información → Ejecutar de todas formas*.
- **macOS:** el sistema bloquea el archivo la primera vez. Abrir *Ajustes del Sistema → Privacidad y seguridad* y dar el permiso.

Si el usuario desinstala Apheresis, los álbumes y las fotos permanecen en la computadora.

| Función | Estado |
| --- | --- |
| Importar una carpeta (ARW, NEF, DNG, HEIC/HEIF, JPG/JPEG, PNG, WEBP), con o sin subcarpetas, y agrupar fotos similares | Disponible |
| Revelar el RAW para comparar y recortar, con los colores de la cámara | Disponible |
| Álbumes en una carpeta `.apheresis` junto a las fotos, y álbumes recientes en *Archivo* | Disponible |
| Comparar de 2 a 4 fotos, con 0 a 5 estrellas y fotos descartadas | Disponible |
| Guardar estrellas y otros metadatos (XMP), con un botón que muestra el número de cambios pendientes | Disponible |
| Filtrar por estrellas, cámara, lente, ISO, apertura, velocidad, fecha y formato | Disponible |
| Workspaces: seleccionar los filtros visibles y guardar esa vista con un nombre | Disponible |
| Ver ratios en todas las fotos o solo en las fotos marcadas | Disponible |
| Recortar en uno o más ratios (copias JPEG) | Disponible |
| Renombrar grupos con patrones, con vista previa y deshacer | Disponible |
| Cambiar el tamaño de las fotos. Rueda suave, y `Alt` (`Option`) + rueda para el movimiento lateral | Disponible |
| Copias HD en segundo plano, no más grandes que las tarjetas del monitor | Disponible |
| Sugerencias de estrellas con Claude, Claude Code, OpenAI, Gemini, DeepSeek, OpenRouter, LM Studio u otro servidor compatible | Disponible |
| Ajustes: idioma (inglés o español), tema, color, contraste, visualización y motor de dibujo | Disponible |
| En Mac: menús, barra de herramientas, barra lateral y ajustes de macOS, con el color de acento del sistema | Disponible |
| Operación en más de un sistema | Probada en Windows 11, macOS con Apple silicon, Ubuntu 26.04, Debian 13 y CachyOS |

### Álbumes

Para crear un álbum:

1. Hacer clic en *Archivo → Álbum nuevo*.
2. Seleccionar la carpeta de las fotos. Apheresis muestra el número de fotos.
3. Escribir un nombre para el álbum.

El álbum es una carpeta con el nombre `<nombre>.apheresis`. Apheresis pone la carpeta junto a las fotos, o en otro lugar que el
usuario selecciona. Contiene la base de datos, las miniaturas y las copias HD. Apheresis no mueve ni copia las fotos. Si el
usuario mueve la carpeta de las fotos, el álbum está siempre con ellas.

Si el usuario importa una carpeta que tiene un álbum, Apheresis hace una pregunta. El usuario puede abrir ese álbum o importar
la carpeta de nuevo. La segunda opción crea un álbum nuevo y vacío, y el primer álbum no cambia.

La primera carga lee solo el inicio de cada foto, que contiene una imagen pequeña de la cámara. Durante la carga, Apheresis crea
los grupos. Después, crea las miniaturas nítidas. Empieza con las fotos de la pantalla. Para crear las miniaturas de nuevo, hacer
clic en *Archivo → Regenerar vistas previas*. Esta acción no cambia fotos, estrellas ni ediciones.

**Guardar.** El álbum guarda inmediatamente las estrellas, las fotos descartadas y las ediciones. Para escribir estos datos junto a
cada foto, hacer clic en *Guardar* (`Ctrl+S`). Apheresis escribe un archivo XMP con el nombre `<foto>.<extensión>.xmp`. El nombre
contiene la extensión. Por eso, el RAW y el JPEG de una toma tienen archivos diferentes. Algunos programas buscan `<foto>.xmp` y
posiblemente no pueden leer este archivo.

### Formatos de foto

- **RAW (ARW, NEF, DNG).** Las tarjetas muestran el JPEG que la cámara pone en el RAW, porque es rápido. Para comparar y
  recortar, Apheresis revela los datos del sensor. Obtiene los colores de ese JPEG. Las pruebas incluyen archivos de las Sony α1,
  α7 III y α7 IV, de cámaras Nikon anteriores y archivos DNG de un teléfono.
- **HEIC y HEIF.** El sistema decodifica estos archivos. En Windows, instalar dos extensiones de Microsoft Store: *Extensiones de
  imagen HEIF* y *Extensiones de vídeo HEVC*. En Linux, el paquete instala los archivos necesarios. Si falta un componente, la foto
  muestra su nombre.

### Fotos en HD y ajustes

El usuario puede activar o desactivar HD en *Ajustes*. Las copias HD son solo para las tarjetas. Una tarjeta nunca ocupa más de la
mitad del monitor, y ese ancho es el valor del 100 %: 1920 píxeles en un monitor 4K y 3840 píxeles en un monitor 8K. La comparación
y el recorte utilizan siempre el original. Para ahorrar espacio, el usuario puede reducir el tamaño de las copias hasta un mínimo del
40 %. *Ajustes* muestra el espacio que ocupan las copias. Cuando HD está desactivado, el usuario puede borrar las copias.

En Windows, Direct3D 12 dibuja la ventana con la tarjeta gráfica o con el procesador. Si el usuario cambia este ajuste, debe cerrar
la aplicación y abrir la aplicación de nuevo. Blood no tiene Vulkan en Windows. El procesador siempre lee las fotos y reduce su
tamaño.

### Servicios de IA

Un servicio de IA puede sugerir estrellas. Esta función es opcional. Para conectar un servicio:

1. Abrir *Ajustes → Servicio de IA*.
2. Seleccionar un servicio.
3. Escribir su clave.
4. Comprobar la conexión.

- **Datos que recibe el servicio:** señales medidas en texto, por ejemplo la nitidez y la exposición. Nunca recibe las fotos.
- **La clave:** el llavero del sistema guarda la clave, no un archivo. Apheresis envía la clave solo a ese servicio.
- **Claude Code:** Apheresis utiliza el programa de la computadora y la sesión del usuario. Una clave no es necesaria.
- **LM Studio:** funciona en la computadora. Una clave y una conexión a Internet no son necesarias.
- **Costo:** cada foto es una pregunta. La mayoría de los servicios cobra cada pregunta o resta la pregunta del plan.
- **Las estrellas:** una sugerencia no cambia las estrellas si el usuario no acepta la sugerencia.

### Compilar y probar

Instalar Blood 0.0.29 y LLVM. En Windows, instalar también las Build Tools de Visual Studio. Ejecutar todos los comandos desde la raíz
del repositorio.

```powershell
blood check
blood test --release
blood build --release -o out/apheresis.exe
./out/apheresis.exe            # el argumento puede ser una carpeta o un álbum
```

- **Windows:** utilizar PowerShell para la primera compilación. La biblioteca TLS (AWS-LC) está en un archivo zip. El `tar` de Git
  Bash no puede leer ese archivo, pero el `tar` de Windows puede.
- **macOS:** `native/macos/bundle/make_app.sh out/apheresis out` crea `Apheresis.app` para la carpeta Aplicaciones. La firma es solo
  para el Mac que crea la aplicación. En otro Mac, dar el permiso la primera vez en *Ajustes del Sistema → Privacidad y seguridad*.
- **Linux:** instalar también `clang` 19 o posterior, `wgpu-native`, y `zenity` o `kdialog`. Instalar los archivos de desarrollo de
  `libwayland`, `libxkbcommon`, `libxcb1`, `libxcb-randr0`, `libharfbuzz`, `libfontconfig` y `libfreetype`. Poner las cabeceras de
  `wgpu-native` en `/usr/include`. Configurar `BLOOD_CC` con un script que llama a `clang -DUI_LINUX_HAS_WGPU=1 "$@"`.
- **Instaladores:** utilizar `native/windows/installer/make_installer.sh` (con NSIS e ImageMagick),
  `native/macos/installer/make_pkg.sh` y `native/linux/make_packages.sh`. Cada script contiene sus instrucciones.

Las variables `APHERESIS_DECISION_BASE_URL`, `APHERESIS_DECISION_MODEL` y `APHERESIS_DECISION_API_KEY` también pueden configurar un
servicio de IA.

### Estructura

| Carpeta | Función |
| --- | --- |
| `src/core/` | Partes que no utilizan el sistema: EXIF, XMP, imagen, similitud, ediciones, filtros |
| `src/logic/` | Archivos, álbumes, vistas previas, grupos, exportación, sugerencias |
| `src/bridge/` | Mensajes entre la ventana y los procesos en segundo plano |
| `src/ui/` | La ventana: textos, estado, acciones y vistas |
| `src/main.blood` | Inicio: conecta las partes |
| `native/windows/` | Selector de carpetas, monitor, idioma, motor de dibujo, HEIC y llavero, en C, y el instalador |
| `native/linux/` | Las mismas funciones para Linux, en C, y los paquetes |
| `native/macos/` | Menús, barra de herramientas, barra lateral, listas, selector de carpetas, HEIC y llavero de macOS, en Objective-C, la `.app` y el instalador |
| `tests/` | Pruebas, en las mismas carpetas que `src/` |

Otros documentos, en inglés: [reglas del código y para agentes](AGENTS.md), [reglas para los textos](docs/language.md),
[código legible](docs/human-legibility.md), [guía visual](docs/design/ui-guide.md),
[requisitos y evidencia](odd/tasks/photo-culling.md), [pruebas de usuario](odd/qa/user-view.md) y
[fotos de prueba](fixtures/README.md).

### Límites

- Apheresis no revela los NEF HE ni HE★ de Nikon: utiliza su JPEG interno.
- El revelado de un RAW no tiene controles: Apheresis no es un editor.
- Una versión anterior no puede abrir un álbum que esta versión abre.
- Dos ventanas no pueden abrir el mismo álbum a la vez.
- Los álbumes de versiones anteriores permanecen en la carpeta de datos de la aplicación. El usuario puede abrir estos álbumes.
- El nombre inicial del programa es Frame. Al inicio, el programa mueve la carpeta de datos antigua a la carpeta nueva. No lee las
  variables `FRAME_DECISION_*`.
- El código contiene la copia de seguridad y la restauración de álbumes, con pruebas, pero el menú no muestra estas funciones.
- Apheresis no lee las fototecas de Apple (`*.photoslibrary`). Contienen copias internas, no la carpeta de fotos del usuario.
- Otro programa puede editar una foto y no cambiar la imagen pequeña de su interior. En ese caso, la primera vista y el grupo pueden
  mostrar la imagen anterior.
- En Linux, algunos iconos son más simples, porque el sistema no tiene los mismos símbolos.

### Licencia

La licencia es [PolyForm Shield 1.0.0](LICENSE.md). El usuario puede utilizar, modificar y compartir Apheresis, también en trabajos
de pago. No puede ofrecer con Apheresis un producto que compite con ella, incluso si ese producto es gratis. Para compartir
Apheresis, incluir la licencia y el archivo [NOTICE](NOTICE). El código está disponible, pero no es «open source». Este resumen no
sustituye a la licencia.
