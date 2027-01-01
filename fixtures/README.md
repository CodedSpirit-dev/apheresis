# Test photos

This folder has the material for the tests of the project. **Never move or delete the originals of the user.** Only
sample copies are here.

- The **bytes of the photos are not versioned** in git (`.gitignore`), because the size of each photo is approximately
  30 MB. This file holds their hashes.
- The tests `tests/core/exif_real_tests.blood` and `tests/core/preview_tests.blood` use them. Without the files,
  the program skips those tests and shows a notice.
- The code of each test makes its synthetic photos.

## `nef/nikon-z8/`: real NEF of a NIKON Z 8 (check on 2026-09-23)

| File | SHA-256 |
| --- | --- |
| `sesion-003/PHT_0002.NEF` | `53600c9302e6249cb3acd6c821303212e4e99e2f614c521651bde71b7419edac` |
| `sesion-003/PHT_0057.NEF` | `3b011832249cc80bb6a5ebda27d6f6aa30a9e757d56e1a9effb041880447c254` |
| `sesion-007/PHT_2046.NEF` | `dbec36d6756b4248e1d53282abc02226cc14593932f5154e733745bbda0c443a` |

Camera in the check: `NIKON CORPORATION` / `NIKON Z 8`, NEF TIFF/EP of 29 to 30 MB. The size is 5504×8256, and the
orientation can change it.

## `arw/<model>/`: real ARW of Sony (raw.pixls.us, 2026-10-27)

These files are public samples of [raw.pixls.us](https://raw.pixls.us/data/Sony/), with the CC0 license. They are not
in its list of samples with a different license.

| File | Camera | SHA-256 |
| --- | --- | --- |
| `ILCE-1/A1_full_compressed.ARW` | Sony α1 (ILCE-1), compressed | `ddb72880da333b46a4c13286f78473dacc11377ea874bc3656e64e30a8122a88` |
| `ILCE-7M3/_DSC0009.ARW` | Sony α7 III (ILCE-7M3) | `250784580ea527442c09004417bb0eead484f2bf3ee8f9121a776ac65bb50d0f` |
| `ILCE-7M4/ILCE-7M4_DSC06674_FullFrame-LossLess-Compressed-Large.ARW` | Sony α7 IV (ILCE-7M4), lossless | `851b43c2116c4139104a5036f83ac3b6a148789b2142214dd7192c13972b25b6` |
| `ILCE-7M4/ILCE-7M4_DSC06677_FullFrame-Raw-Compressed.ARW` | Sony α7 IV (ILCE-7M4), compressed | `73c79fd9fbd73dff89548b611aaedc3c5a7e3412ec190c23881ea8434ff2214c` |

Download: `curl -L -o fixtures/arw/<model>/<file> https://raw.pixls.us/data/Sony/<model>/<file>`.

## `dng/`, `nef/nasa-iss/` and `heic/` (2026-12-31)

| File | Source | SHA-256 |
| --- | --- | --- |
| `dng/hdrplus_0006_163256.dng` | Google HDR+ dataset, CC BY-SA | `e518867737fd282bec79705154fcd79917ab9a53e42be4ba81e9da3567b4e0f0` |
| `dng/hdrplus_0006_170707.dng` | Google HDR+ dataset, CC BY-SA | `13a71d01ebcadd384e32c06da0cf435001d28d9c60bbcbbac176008bd910eea2` |
| `nef/nasa-iss/iss030e122639.NEF` | NASA, public domain, from the tests of `letmaik/rawpy` | `5922721d13f11795557d97fdeb0a60b900086c402bc82a848ff280d15b99ffd4` |
| `nef/nasa-iss/iss042e297200.NEF` | NASA, public domain, from the tests of `letmaik/rawpy` | `b21e9752aaf8e678fe4d8138986bc9819aa89b7b969a28d43c619af3bd6d58c1` |
| `heic/upright.heic` | Made on a Mac | `a2db030b6cb9dc5f8e78d59786d7a06fb358117b51387ecb8cfed6be3846f4a8` |
| `heic/turned.heic` | Made on a Mac | `361d801eb7bd43af6c8042c13c6d135a44caa948a84e7ae755b1d07e8c64cbde` |

- The two HEIC files come from one public photo of Wikimedia Commons, "Great blue heron (54538679337)". Its size was
  decreased to 3000×2000. The second file contains an orientation. Thus the program must show it turned.

## Missing

- JPEG files of the camera that are the pairs of the NEF files, to test RAW and JPEG pairs (T07.5).
