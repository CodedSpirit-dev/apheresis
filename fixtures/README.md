# Fixtures fotográficos

Material de prueba del proyecto. **Los originales del usuario nunca se mueven ni se
borran**: aquí viven solo copias de muestra.

## Disponible hoy (verificado 2026-09-23)

### `fixtures/nef/nikon-z8/` — NEF reales de NIKON Z 8

| Archivo | SHA-256 |
| --- | --- |
| `sesion-003/PHT_0002.NEF` | `53600c9302e6249cb3acd6c821303212e4e99e2f614c521651bde71b7419edac` |
| `sesion-003/PHT_0057.NEF` | `3b011832249cc80bb6a5ebda27d6f6aa30a9e757d56e1a9effb041880447c254` |
| `sesion-007/PHT_2046.NEF` | `dbec36d6756b4248e1d53282abc02226cc14593932f5154e733745bbda0c443a` |

- **Cámara concreta verificada:** NIKON Z 8 (`NIKON CORPORATION` / `NIKON Z 8`), NEF
  TIFF/EP de ~29–30 MB, 5504×8256 según la orientación de la toma.
- Se usan en las pruebas `tests/core/exif_real_tests.blood` y `tests/core/preview_tests.blood`
  (se omite con aviso si no están presentes).

## Política de versionado de fixtures

- Los **bytes de imagen no se versionan** en git (`*.NEF` ignorados): son material del
  usuario y pesan ~30 MB por archivo. Este README guarda sus hashes.
- Los fixtures sintéticos se generan en el código de las propias pruebas (`tests/`).

## Pendiente de material

- JPEG de cámara asociados a los NEF, para probar parejas RAW+JPEG (T07.5).

### `fixtures/arw/<modelo>/` — ARW reales de Sony (raw.pixls.us, 2026-10-27)

Muestras públicas de [raw.pixls.us](https://raw.pixls.us/data/Sony/), publicadas como CC0
(no figuran en su lista de muestras no-CC0). Sus bytes no se versionan (`.gitignore`).

| Archivo | Cámara | SHA-256 |
| --- | --- | --- |
| `ILCE-1/A1_full_compressed.ARW` | Sony α1 (ILCE-1), comprimido | `ddb72880da333b46a4c13286f78473dacc11377ea874bc3656e64e30a8122a88` |
| `ILCE-7M3/_DSC0009.ARW` | Sony α7 III (ILCE-7M3) | `250784580ea527442c09004417bb0eead484f2bf3ee8f9121a776ac65bb50d0f` |
| `ILCE-7M4/ILCE-7M4_DSC06674_FullFrame-LossLess-Compressed-Large.ARW` | Sony α7 IV (ILCE-7M4), sin pérdida | `851b43c2116c4139104a5036f83ac3b6a148789b2142214dd7192c13972b25b6` |
| `ILCE-7M4/ILCE-7M4_DSC06677_FullFrame-Raw-Compressed.ARW` | Sony α7 IV (ILCE-7M4), comprimido | `73c79fd9fbd73dff89548b611aaedc3c5a7e3412ec190c23881ea8434ff2214c` |

Descarga: `curl -L -o fixtures/arw/<modelo>/<archivo> https://raw.pixls.us/data/Sony/<modelo>/<archivo>`.
Verificación: `tests/core/preview_tests.blood`.
