<div align="center">

<img src="assets/icon/icon.png" alt="Retina Lens icon" width="112">

# Retina Lens

**Retinal vessel segmentation that runs entirely on the phone.**
Pick a fundus photo, get a vessel map and a vessel density score in about two seconds. Nothing is uploaded.

[![CI](https://github.com/MFaresSlimani/retina_lens/actions/workflows/ci.yml/badge.svg)](https://github.com/MFaresSlimani/retina_lens/actions/workflows/ci.yml)
![Flutter](https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter&logoColor=white)
![LiteRT](https://img.shields.io/badge/LiteRT-fp16-FF6F00?logo=tensorflow&logoColor=white)
![PyTorch](https://img.shields.io/badge/trained%20in-PyTorch-EE4C2C?logo=pytorch&logoColor=white)
![Platform](https://img.shields.io/badge/platform-Android-3DDC84?logo=android&logoColor=white)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

[![Download APK](https://img.shields.io/badge/Download-APK%20%28Android%208%2B%2C%20arm64%29-29E0FF?style=for-the-badge&logo=android&logoColor=white)](https://github.com/MFaresSlimani/retina_lens/releases/latest)

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/result.png" alt="Vessel map on CHASE_DB1 Image_11L, vessel density 8.1%" width="200"><br><sub><b>Image_11L: 8.1%</b></sub></td>
    <td align="center"><img src="docs/screenshots/result_13r.png" alt="Vessel map on CHASE_DB1 Image_13R, vessel density 9.0%" width="200"><br><sub><b>Image_13R: 9.0%</b></sub></td>
    <td align="center"><img src="docs/screenshots/home.png" alt="Home screen listing three saved analyses" width="200"><br><sub><b>Encrypted history</b></sub></td>
    <td align="center"><img src="docs/screenshots/settings_de.png" alt="Settings screen in German" width="200"><br><sub><b>English + German</b></sub></td>
  </tr>
</table>

<sub>Release build on a Galaxy S23 Ultra, CHASE_DB1 test images.</sub>

</div>

## At a glance

| | |
|---|---|
| **Accuracy kept on device** | Dice **0.833** on the phone pipeline vs **0.836** in the PyTorch research pipeline (CHASE_DB1 Image_11L) |
| **Desktop vs phone** | Vessel density **8.2% vs 8.1%** and **9.0% vs 9.0%** on the two test images ([details](#desktop-vs-phone)) |
| **Speed** | **1.8 to 2.3 s** per photo on a Galaxy S23 Ultra, CPU only, 960 x 960 input |
| **Model size** | **49 MB** fp16, half the fp32 size, **100%** mask agreement with PyTorch |
| **Privacy** | The release build has **no internet permission**; saved results are encrypted with AES-256-GCM, key in the hardware keystore |
| **CI** | Format, analyze and 24 tests on every push |

## Why I built it

I trained this U-Net during my PhD on retinal vessel segmentation. Research models usually stop at a notebook and a Dice score; I wanted to see this one run on a phone, offline, with the same accuracy it had on my workstation. Retinal photos are health data, so the app has no network access at all: photos and results never leave the device.

That took three pieces, each its own repo: [fundus-ml-export](https://github.com/MFaresSlimani/fundus-ml-export) converts the PyTorch model to TFLite and checks parity, [fundus_preprocess](https://github.com/MFaresSlimani/fundus_preprocess) reproduces the training-time resize in Dart, and this app puts it in front of a user.

## How it works

```mermaid
flowchart LR
    A["PyTorch U-Net<br/>ResNet-34 encoder<br/>trained on CHASE_DB1"] -->|fundus-ml-export| B["TFLite fp16<br/>+ preprocess_spec.json"]
    B --> C["Retina Lens<br/>(Flutter)"]
    D["fundus_preprocess<br/>Pillow-identical resize"] --> C
    C --> E["Vessel map<br/>density, sharpness"]
    E --> F[("Encrypted store<br/>AES-256-GCM")]
```

1. The photo is letterboxed to 960 x 960 with the same resize the model saw in training.
2. The model runs in a background isolate, so the UI never freezes.
3. The probability map is cropped back to the photo, masked to the visible retina, and turned into an overlay and metrics.
4. Photo, overlay and results are encrypted before they touch the disk.

## Features

- **Vessel map**: probability overlay on the photo, adjustable opacity, pinch to zoom
- **Vessel density**: share of the visible retina (field of view) covered by vessels, the biomarker from my imaging-agent research
- **Quality gate**: flags photos too blurry for the density to be meaningful (see below)
- **Encrypted history**: photos, maps and results stored with AES-256-GCM, key in Android Keystore / iOS Keychain
- **English and German**

## Accuracy

The same model, two pipelines, Dice against the expert annotation (1st human observer) inside the field of view:

| CHASE_DB1 test image | Research pipeline (PyTorch, native resolution) | This app's pipeline (960 px letterbox, TFLite fp16) |
|---|---|---|
| Image_11L | 0.836 | 0.833 |
| Image_13R | 0.799 | 0.799 |

Export parity on a real fundus image ([docs/export_report.md](docs/export_report.md)): the fp16 model is half the size (49 MB) and agrees with PyTorch on 100% of mask pixels.

### Desktop vs phone

The same metrics computed by the Python desktop pipeline and by the release app on a Galaxy S23 Ultra:

| | Desktop (Python) | Galaxy S23 Ultra |
|---|---|---|
| Image_11L vessel density | 8.2% | 8.1% |
| Image_11L sharpness | 18.4 | 18.6 |
| Image_13R vessel density | 9.0% | 9.0% |
| Image_13R sharpness | 12.0 | 12.0 |

The whole pipeline (resize, model, field-of-view mask, metrics) holds up on a real device.

## Engineering decisions

**960 px input, not the usual 512.** The model was trained at CHASE_DB1's native scale (field of view about 920 px wide). Shrinking photos to 512 would halve vessel width and push thin vessels below what the model learned to see. Input size is not a free parameter; it is part of what the model learned.

**Preprocessing is a contract, not code.** `assets/models/preprocess_spec.json` is written by the export pipeline and read by the app. Normalization is inside the model graph, so the app only scales to [0, 1]. `fundus_preprocess` resizes byte-identically to Pillow, so the phone sees what training saw.

**The quality gate uses sharpness, because model uncertainty fails here.** I first flagged photos where many pixels had probabilities near 0.5. Testing on blurred CHASE images showed the opposite of what that assumes: blur makes the model *more* confident that there are no vessels (ambiguous pixels fell from 1.1% to 0.4% while density dropped from 8.2% to 1.9%). Sharpness (variance of the Laplacian of the green channel inside the field of view) separates them cleanly:

| | Image_11L | Image_13R |
|---|---|---|
| clean | 18.4 | 12.0 |
| Gaussian blur r=2 | 2.4 | 1.9 |
| haze + blur | 0.9 | 0.6 |

Threshold: 5. Calibrated on two images only; it needs real poor-quality photos (eyelashes, reflections, small pupils) to be tuned properly.

**Inference off the UI thread, model loaded from disk.** The 49 MB model is copied from assets to app storage once; each analysis opens it inside `Isolate.run`. That avoids copying 49 MB through an isolate port and keeps the UI responsive during inference, which takes 1.8 to 2.3 s on a Galaxy S23 Ultra (CPU, 4 threads, 960 x 960 input; 1798 and 1808 ms on Image_11L, 2296 ms on Image_13R).

**Encrypted store with the entry id as associated data.** A file copied or renamed onto another entry fails authentication instead of silently decrypting as the wrong photo. Writes go to a temp file and are renamed, so a crash never leaves half an entry.

## Architecture

```
lib/
  core/
    storage/encrypted_store.dart     AES-GCM blob store, key in secure storage
    settings/                        app settings and language
  features/
    analysis/
      domain/                        Analysis, metrics, pure image math (tested)
      data/vessel_segmenter.dart     TFLite in a background isolate
      data/analysis_repository.dart  encrypted photo + overlay + metadata
      application/                   AnalyzeController (Riverpod Notifier)
      presentation/                  analyze + result screens
    consent/  home/  settings/
  l10n/                              ARB files, EN + DE
```

**Stack:** Flutter 3.44 · Riverpod 3 · go_router · tflite_flutter (LiteRT) · cryptography (AES-GCM) · flutter_secure_storage · Material 3, light and dark

## Tests

```bash
flutter test
```

Unit tests for the metrics, overlay and crop math, and the encrypted store (round trip, tamper detection, id swap, path traversal, wipe). Widget tests cover the analysis flow with encrypted persistence, the quality flag and the German UI. TFLite needs a device, so widget tests use a fake segmenter; the model itself is validated by the parity and Dice numbers above and by the on-device run in the screenshots.

## Run it

Install the APK from the [latest release](https://github.com/MFaresSlimani/retina_lens/releases/latest) (Android 8+, 64-bit ARM; allow installs from your browser or file manager), or build it yourself:

```bash
flutter pub get
flutter run
```

Android minSdk 26. The model ships in `assets/models/`.

## Limits

- CHASE_DB1 is 28 images of children's eyes from one hospital. Accuracy on adult eyes, other cameras and phone-adapter photos is not established.
- The FOV mask is a red-channel threshold; it can include glare.
- Density depends on image scale; compare photos from the same camera.

## Roadmap

- [ ] int8 quantization (target under 15 MB)
- [ ] GPU / NNAPI delegate benchmarks on real phones
- [ ] Follow-up comparison between two visits, with the repeatability limit from my imaging-agent work
- [ ] Extract `encrypted_store` as a standalone package

## Author

**Mohamed El Fares Slimani**, Mobile Engineer at ICOSNET, where I ship Flutter apps for telecom, fintech and identity verification (NFC, MRZ, KYC), and PhD student in Artificial Intelligence at Boumerdès University, where I work on retinal vessel segmentation. Before that, 15+ Flutter apps as a freelancer.

I'm looking for a role in **Germany** in Flutter development, applied AI or medical imaging. I speak German (B2, ECL certificate), English and French.

[Website](https://mfaresslimani.github.io) · [LinkedIn](https://www.linkedin.com/in/faresslimani01) · [GitHub](https://github.com/MFaresSlimani)

### Auf Deutsch

Retina Lens segmentiert die Blutgefäße der Netzhaut direkt auf dem Smartphone, ohne Internetverbindung. Das U-Net habe ich in meiner Promotion trainiert; die App erreicht auf dem Gerät dieselbe Genauigkeit wie die Forschungspipeline (Dice 0,833 gegenüber 0,836) und braucht auf einem Galaxy S23 Ultra etwa zwei Sekunden pro Bild. Ich suche eine Stelle in Deutschland in der Flutter-Entwicklung, im Bereich KI oder in der medizinischen Bildverarbeitung.

## License

MIT. The model was trained on the [CHASE_DB1](https://blogs.kingston.ac.uk/retinal/chasedb1/) dataset.
