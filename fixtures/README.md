# Test photos

Material for the tests of the project. **The originals of the user are never moved or deleted**: only sample
copies live here.

- The **bytes of the photos are not versioned** in git (`.gitignore`): they weigh about 30 MB each. This file
  keeps their hashes.
- The tests `tests/core/exif_real_tests.blood` and `tests/core/preview_tests.blood` use them. Without the files,
  those tests are skipped with a notice.
- Synthetic photos are made by the code of each test.

## `nef/nikon-z8/`: real NEF of a NIKON Z 8 (checked 2026-09-23)

| File | SHA-256 |
| --- | --- |
| `sesion-003/PHT_0002.NEF` | `53600c9302e6249cb3acd6c821303212e4e99e2f614c521651bde71b7419edac` |
| `sesion-003/PHT_0057.NEF` | `3b011832249cc80bb6a5ebda27d6f6aa30a9e757d56e1a9effb041880447c254` |
| `sesion-007/PHT_2046.NEF` | `dbec36d6756b4248e1d53282abc02226cc14593932f5154e733745bbda0c443a` |

Camera checked: `NIKON CORPORATION` / `NIKON Z 8`, NEF TIFF/EP of 29 to 30 MB, 5504×8256 depending on the orientation.

## `arw/<model>/`: real ARW of Sony (raw.pixls.us, 2026-10-27)

Public samples of [raw.pixls.us](https://raw.pixls.us/data/Sony/), published as CC0 (they are not in its list of
samples with another license).

| File | Camera | SHA-256 |
| --- | --- | --- |
| `ILCE-1/A1_full_compressed.ARW` | Sony α1 (ILCE-1), compressed | `ddb72880da333b46a4c13286f78473dacc11377ea874bc3656e64e30a8122a88` |
| `ILCE-7M3/_DSC0009.ARW` | Sony α7 III (ILCE-7M3) | `250784580ea527442c09004417bb0eead484f2bf3ee8f9121a776ac65bb50d0f` |
| `ILCE-7M4/ILCE-7M4_DSC06674_FullFrame-LossLess-Compressed-Large.ARW` | Sony α7 IV (ILCE-7M4), lossless | `851b43c2116c4139104a5036f83ac3b6a148789b2142214dd7192c13972b25b6` |
| `ILCE-7M4/ILCE-7M4_DSC06677_FullFrame-Raw-Compressed.ARW` | Sony α7 IV (ILCE-7M4), compressed | `73c79fd9fbd73dff89548b611aaedc3c5a7e3412ec190c23881ea8434ff2214c` |

Download: `curl -L -o fixtures/arw/<model>/<file> https://raw.pixls.us/data/Sony/<model>/<file>`.

## Missing

- JPEG files of the camera that go with the NEF, to test RAW and JPEG pairs (T07.5).
