# Apheresis

**Apheresis grinding in blood**

Eres fotógrafo y has extraído múltiples fotos de tu cámara o tu celular a tu computadora, en una
carpeta. Tienes múltiples tomas del mismo ángulo y no sabes por cuál decidirte. Este es el proyecto
para ti.

Apheresis es una aplicación multiplataforma dedicada a comparar imágenes, agruparlas por similitud y
que tú califiques esas imágenes, de forma que te vayas quedando solo con la mejor copia de cada una.
La intención es facilitarte este proceso sin que tengas que entrar a aplicaciones grandes. No
pretende ser un editor de fotos, aunque puede recortar la imagen en múltiples ratios.

También permite previsualizar cómo se verían las imágenes que selecciones, todas o solo algunas, en
distintos ratios visuales: los más populares para redes sociales y producción profesional.
Finalmente, podrás escribir en los metadatos de estas fotos, por ejemplo, la cantidad de estrellas
que les hayas puesto, y también renombrarlas en grupo:

- basándote en distintos patrones regex, como día-mes-año o año-mes-día, mencionando solo patrones
  numéricos;
- replicando el mismo patrón múltiples veces, por ejemplo:
  `foto de la boda - año mes largo día - número de la foto`;
- eligiendo entre múltiples patrones.

> **El nombre:** la aféresis es el procedimiento de separar la sangre en sus distintos componentes
> para su observación. La aplicación hace lo mismo con tus fotos, y está escrita en
> [Blood](https://blood-lang.org/).

## Estado

**Versión 0.0.1-alpha (pre-alfa).** Está en pruebas: puede fallar y cambiar sin aviso. Trabaja con copias de tus fotos.

| Función | Hoy |
| --- | --- |
| Importar una carpeta (ARW, NEF, JPG/JPEG, PNG, WEBP) y agrupar por similitud | Disponible |
| Comparar de 2 a 4 fotos, con estrellas 0–5 y descartes | Disponible |
| Escribir estrellas y otros metadatos (XMP) | Disponible |
| Previsualizar ratios en todas las fotos o solo en las marcadas | Disponible |
| Recortar en uno o varios ratios (copias JPEG) | Disponible |
| Renombrar en grupo con patrones, con vista previa y deshacer | Disponible |
| Cambiar el tamaño de las fotos y barras de desplazamiento visibles | Disponible |
| Copias HD en segundo plano, con límite de calidad del 40 al 100 % | Disponible |
| Filtrar por estrellas: con, sin o una cantidad exacta | Disponible |
| Ajustes: idioma, visualización y motor de dibujo | Disponible |
| Multiplataforma | Windows y Linux probados; macOS está preparado, sin probar. HD, Ajustes y el filtro de estrellas solo se han probado en Windows |

Los patrones de nombre se escriben con piezas entre llaves, no con expresiones regulares completas:
`{álbum} - {año} {mes largo} {día} - {número}`.

## Compilar y probar

Requisitos en Windows: Blood 0.0.26, LLVM y las Build Tools de Visual Studio. Todo se ejecuta
desde la raíz del repositorio.

```powershell
blood check
blood test --release
blood build --release -o out/apheresis.exe
./out/apheresis.exe            # admite una carpeta como argumento
```

En Linux hacen falta además `wgpu-native`, las bibliotecas de desarrollo de Wayland y `zenity` o `kdialog`
para elegir carpetas. Las cabeceras de `wgpu-native` deben estar en `/usr/include`, y `BLOOD_CC` debe apuntar a un
script que llame a `clang -DUI_LINUX_HAS_WGPU=1 "$@"`.

Las sugerencias de estrellas usan `APHERESIS_DECISION_BASE_URL`, `APHERESIS_DECISION_MODEL` y
`APHERESIS_DECISION_API_KEY`. Blood no tiene auditada su capa TLS: conviene un servidor local antes
que una clave en un servicio remoto.

## Estructura

| Carpeta | Función |
| --- | --- |
| `src/core/` | Lo reutilizable, sin tocar el sistema: EXIF, XMP, imagen, similitud, edición, filtros |
| `src/logic/` | La lógica de atrás: archivos, álbumes, vistas previas, grupos, exportación, sugerencias |
| `src/bridge/` | La conexión: mensajes entre la ventana y los trabajadores en segundo plano |
| `src/ui/` | La ventana: textos, estado, acciones y vistas |
| `src/main.blood` | Entrada: une las partes |
| `native/windows/` | Selector de carpetas, tamaño del monitor, idioma del sistema y motor de dibujo, en C |
| `tests/` | Pruebas, con las mismas carpetas que `src/` |

Las reglas de cada parte están en [AGENTS.md](AGENTS.md), y las de cómo escribir código legible en
[Human Legibility](docs/human-legibility.md).

## Vistas previas

Al abrir una carpeta por primera vez, Apheresis pregunta el nombre del álbum y dónde guardar su archivo
de vistas previas, `<álbum>.apheresis`. La siguiente vez las fotos salen de ahí y solo se buscan los
cambios. Si ese archivo ya no está, vuelve a preguntar.

La primera carga lee solo el principio de cada foto, donde la cámara guarda una imagen pequeña, y va
agrupando mientras avanza. Las miniaturas nítidas llegan después, empezando por las que están en
pantalla. *Archivo → Regenerar vistas previas* las crea de nuevo sin tocar fotos, estrellas ni ediciones.

## Fotos en HD y ajustes

En *Ajustes* se activa o desactiva HD y se elige la calidad máxima. Es un límite: ninguna copia supera la
resolución del monitor. Las copias se guardan junto al archivo del álbum, en `<álbum>.apheresis-hd`, y ocupan
alrededor de 1 MB por foto (medido con 338 fotos, monitor de 2560 px y límite del 50 %). Ajustes muestra cuánto
ocupan y permite borrarlas al desactivar HD.

En Windows, la ventana se dibuja con Direct3D 12 en la tarjeta gráfica o en el procesador; el cambio se aplica al
volver a abrir. Blood no ofrece Vulkan en Windows. Leer y reducir las fotos usa siempre el procesador.

Otros documentos
: [plan y evidencia](odd/tasks/photo-culling.md),
[guía visual](docs/design/ui-guide.md), [fotos de prueba](fixtures/README.md) y
[reglas para agentes](AGENTS.md).

La versión anterior (Tauri, Vue y Rust) se retiró; su código no está en este repositorio.

## Limitaciones y diferencias con la versión anterior

- El programa se llamaba Frame. Al arrancar, mueve la carpeta de datos anterior
  (terminada en `.frame` o `.apheresis`) a la nueva, `apheresis`, con álbumes y estrellas. Las variables `FRAME_DECISION_*` ya no
  se leen: ahora son `APHERESIS_DECISION_*`.
- No hay revelado RAW: se usa el JPEG embebido (la versión anterior tampoco lo activaba por defecto).
- El bloqueo del álbum es otro archivo (`.album.sqlite.lock`): no abras el mismo álbum a la vez con una
  copia instalada de la versión anterior.
- El menú no muestra abrir álbum, copia de seguridad ni restaurar. La copia y la restauración sí
  existen en `src/logic/album/album.blood`, con pruebas.
- El selector local de la mejor foto existe (`best_of_burst` en `src/core/image/signals.blood`), pero la
  ventana no lo usa; la versión anterior tampoco lo ofrecía.
- Sin datos de demostración; el encabezado de la cuadrícula queda fijo al desplazarse.
- Los descriptores de similitud no se comparten entre versiones: Blood los recalcula.
- macOS está sin probar. En Linux los iconos son más simples: el sistema no trae los mismos símbolos.
- Las fototecas de Apple (`*.photoslibrary`) se saltan: contienen copias internas, no la carpeta de fotos.
- Si otro programa edita una foto sin actualizar la imagen pequeña que lleva dentro, la primera vista y el
  grupo pueden salir con la imagen anterior.

## Licencia

[PolyForm Shield 1.0.0](LICENSE.md). Puedes usar, modificar y compartir Apheresis, también en trabajos
pagados, pero no para ofrecer un producto que compita con ella, ni siquiera gratis. Si la compartes,
incluye la licencia y el archivo [NOTICE](NOTICE). El código está disponible, pero no es «open source».
Este resumen no sustituye a la licencia.
