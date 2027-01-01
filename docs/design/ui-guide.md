# Guía visual — Apheresis (referencia de UI)

Fuente: maqueta enviada por el usuario el 2026-09-23 ("guía visual de como se debe ver").
Esta maqueta **es la especificación visual** de la interfaz. Donde el documento ODD y la
maqueta pudieran divergir en micro-detalle visual, manda la maqueta; la semántica funcional
la manda `odd/tasks/photo-culling.md`.

## Composición general

- Tema **oscuro, sobrio, centrado en las fotos**. Fondo casi negro, paneles un punto más
  claros, bordes finos grises, esquinas redondeadas moderadas (≈10–12 px tarjetas, ≈8 px
  controles).
- Paleta: fondo página `#0A0A0B` · panel/sidebar `#0E0E10` · tarjeta `#131316` · borde
  `#232327` · texto `#EDEDEF` · texto atenuado `#8A8A93` · **acento ámbar `#E3B341`**
  (estrellas, valor de Similitud, checks activos, borde de foto activa) · botón primario
  blanco `#F5F5F5` con texto oscuro.
- Tipografía sans del sistema (Inter-like). H1 ≈ 30 px semibold; "eyebrow" 11 px en
  mayúsculas y tracking amplio, atenuado; cuerpo 13–14 px.

## Barra superior

- Izquierda: marca (icono circular tipo apertura/globo) + wordmark **APHERESIS** en mayúsculas,
  después los menús **Archivo · Edición · Ver** y el botón **Ajustes** (`Ctrl+,`). El título de la ventana es solo
  `Apheresis`.
- Derecha: etiqueta atenuada `Prototipo interactivo · datos de ejemplo` → en la app real,
  badge visible solo cuando hay datos de demostración, marcados **claramente como demo**.

## Barra lateral (orden exacto, de arriba abajo)

1. **Selector de álbum** (Select shadcn-vue): nombre visible, p. ej. `Milo · tarde en el
   parque`, con chevron. Cambia el álbum activo.
2. **Álbumes** — fila con icono de carpeta y contador (`3`). Abre la gestión de álbumes
   (abrir, añadir, renombrar, cerrar, respaldar, restaurar).
3. **Similitud** — slider shadcn-vue con etiqueta `Similitud`, **valor actual visible a la
   derecha en ámbar** (p. ej. `75 %`), extremos rotulados `0 %` (izq.) y `100 %` (der.)
   debajo del track. Línea de ayuda: `2 grupos · demo` (resultados del agrupamiento actual;
   el sufijo `demo` solo con datos de ejemplo).
4. **Sesión** — vistas de trabajo:
   - `Selección` (icono de cuadrícula) con contador (`8`) y estado activo con caja sutil.
   - `Favoritas` (icono estrella).
   - `Descartadas` (icono de círculo con barra).
5. **Filtros** — sección permanente:
   - Cabecera `Filtros` + acción `Limpiar` a la derecha (`Limpiar filtros` restablece todos
     los filtros, la vista rápida y la carpeta).
   - Ayuda: `Ctrl / ⌘ + clic para varios`.
   - **Siete desplegables, en este orden**: `Cámara`, `Lente`, `ISO`, `Apertura`, `Velocidad de disparo`, `Fecha de
     captura`, `Formato del archivo`. Disparador muestra `Todos`, un valor o el número de
     seleccionados (p. ej. `2 seleccionados`).
   - Los filtros complementarios (selección, revisión, agrupadas, sin grupo, duplicados
     exactos, carpeta de origen) se ofrecen aparte, **sin duplicar los desplegables**.
   - **Estrellas**, siempre visible: `Todas`, `Con ★`, `Sin ★` y de `1★` a `5★`, cada una con su número de fotos.
6. **Metadatos** — panel de edición/lectura (debajo de Filtros, según el requisito).

## Área principal

- Eyebrow en mayúsculas con el álbum activo: `MILO · TARDE EN EL PARQUE`.
- H1 `Revisar sesión` y, a la derecha, botón primario `Comparar (2)` con icono de columnas;
  el contador = fotos marcadas para comparar.
- Subtítulo: `8 fotos visibles`. Con filtros: `2 de 8 fotos`, los filtros activos en ámbar y `Limpiar filtros`.
  Mientras se crean las copias HD, su avance (`HD 136 / 1882`). Al cambiar un filtro se vuelve a la primera foto.
- **Grupos expandibles**: cabecera `01 · Tomas similares` (índice de dos dígitos + título
  del grupo) y, a la derecha, **visibles/total** (`5 de 5 fotos`) — cuando un filtro oculta
  parte de un grupo se muestra esa fracción.
- **Barras visibles**: la vertical a la derecha de lo que mueve (fotos y panel lateral); abajo, la
  horizontal comparte franja con el deslizador del tamaño de las fotos. La foto en pantalla se conserva
  al cambiar el tamaño o llegar grupos nuevos.
- **Cuadrícula de tarjetas** (2 columnas en el ancho de la maqueta; responsiva y
  virtualizada en la app):
  - Imagen arriba (miniatura).
  - **Check cuadrado superpuesto arriba a la izquierda** de la imagen: selección para
    comparar. Activo = relleno ámbar con check.
  - Pie de tarjeta: nombre de archivo (`DSC0842.ARW`) + pequeño indicador a la derecha
    (interpretación: estado de escritura de metadatos — pendiente/conflicto/error — con
    tooltip; nunca decorativo).
  - **Fila de estrellas siempre visible**: 5 iconos, llenos en ámbar según la calificación
    del usuario (0–5) y vacíos después. Ejemplos de la maqueta: 3★, 5★, 3★, 2★, 1★.
- **Foto activa**: borde ámbar de 2 px alrededor de la tarjeta (p. ej. `DSC0843.ARW`).
- Se muestran los cinco formatos con su extensión real: `.ARW`, `.JPG`, `.NEF`, `.PNG` (y
  `.WEBP`).
- Botón circular flotante inferior-centro con flecha ↓: avance al siguiente grupo/porción de
  la cuadrícula (afordancia de scroll, sutil).

## Ajustes y primer uso

- **Ajustes** es un diálogo con tres partes: Idioma, Visualización (interruptor HD, límite del 40 al 100 % y espacio
  ocupado) y Motor y rendimiento (quién dibuja la ventana y uso del procesador). La opción elegida lleva borde ámbar.
- **Primer uso:** antes de cualquier otro diálogo se elige idioma: sistema, español o inglés.

## Estados y semántica visibles

- `Similitud` inicial **75 %**, guardada por álbum; 0–100 % con respuesta durante el
  arrastre. Es un índice de similitud visual, **no** porcentaje de píxeles iguales ni
  probabilidad de JEV.
- Sin datos de un metadato → `Sin datos`, filtrable.
- El badge `datos de ejemplo` solo aparece con datos demo; nunca confundir con fotografías
  reales.
- Orden de controles en la barra superior de Comparar (fuera de esta maqueta, ver T09/T10):
  enlazar vistas → visualizar recorte → restablecer vista.
