<div align="center">

# Retina Lens

**Retinal vessel segmentation that runs entirely on the phone.**
Pick a fundus photo, get a vessel map and a vessel density score in about two seconds. Nothing is uploaded.

[![CI](https://github.com/MFaresSlimani/retina_lens/actions/workflows/ci.yml/badge.svg)](https://github.com/MFaresSlimani/retina_lens/actions/workflows/ci.yml)
![Flutter](https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter&logoColor=white)
![LiteRT](https://img.shields.io/badge/LiteRT-fp16-FF6F00?logo=tensorflow&logoColor=white)
![PyTorch](https://img.shields.io/badge/trained%20in-PyTorch-EE4C2C?logo=pytorch&logoColor=white)
![Platform](https://img.shields.io/badge/platform-Android-3DDC84?logo=android&logoColor=white)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/result.png" alt="Vessel map overlaid on a fundus photo, with vessel density 8.1%, sharpness 18.6 and model time" width="210"><br><sub><b>Vessel map + metrics</b></sub></td>
    <td align="center"><img src="docs/screenshots/consent.png" alt="Consent screen stating that the app is not a medical device" width="210"><br><sub><b>Consent first</b></sub></td>
    <td align="center"><img src="docs/screenshots/home_empty.png" alt="Home screen with no analyses yet" width="210"><br><sub><b>Home</b></sub></td>
    <td align="center"><img src="docs/screenshots/settings_de.png" alt="Settings screen in German" width="210"><br><sub><b>English + German</b></sub></td>
  </tr>
</table>

<sub>Release build on a Galaxy S23 Ultra, analysing CHASE_DB1 Image_11L.</sub>

</div>

> [!IMPORTANT]
> **Not a medical device.** Research and education only. Not for diagnosis or treatment.

## At a glance

| | |
|---|---|
| **Accuracy kept on device** | Dice **0.833** on the phone pipeline vs **0.836** in the PyTorch research pipeline (CHASE_DB1 Image_11L) |
| **Desktop vs phone** | Vessel density **8.2% vs 8.1%** and **9.0% vs 9.0%** on the two test images ([details](#desktop-vs-phone)) |
| **Speed** | **1.8 to 2.3 s** per photo on a Galaxy S23 Ultra, CPU only, 960 x 960 input |
| **Model size** | **49 MB** fp16, half the fp32 size, **100%** mask agreement with PyTorch |
| **Privacy** | The release build has **no internet permission**, so photos cannot leave the phone; history encrypted with AES-256-GCM, key in the hardware keystore |
| **Quality** | 24 automated tests, format + analyze + test gated in CI |

## What this project shows

I trained this model during my PhD research on retinal vessel segmentation. Retina Lens is the last step: taking a research model all the way to a phone, and proving at every step that nothing was lost on the way.

- **End-to-end ML ownership**: training (PyTorch), export and validation ([fundus-ml-export](https://github.com/MFaresSlimani/fundus-ml-export)), a preprocessing library ([fundus_preprocess](https://github.com/MFaresSlimani/fundus_preprocess)), and the mobile app. Three public repos, each with green CI.
- **Measured, not assumed**: export parity, on-device Dice and inference time are all measured and written down, including where the numbers are weak.
- **Privacy by design**: on-device inference, authenticated encryption, explicit and withdrawable consent, one-tap data deletion.
- **Production Flutter**: Riverpod 3, go_router, background isolates, localization, light and dark Material 3 themes.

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
- **Consent first**: explicit "not a diagnosis" consent before anything runs, withdrawable, plus "delete all data"
- **German and English**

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

<details open>
<summary><b>960 px input, not the usual 512</b></summary>

The model was trained at CHASE_DB1's native scale (field of view about 920 px wide). Shrinking photos to 512 would halve vessel width and push thin vessels below what the model learned to see. Input size is not a free parameter; it is part of what the model learned.
</details>

<details open>
<summary><b>Preprocessing is a contract, not code</b></summary>

`assets/models/preprocess_spec.json` is written by the export pipeline and read by the app. Normalization is inside the model graph, so the app only scales to [0, 1]. `fundus_preprocess` resizes byte-identically to Pillow, so the phone sees what training saw.
</details>

<details open>
<summary><b>The quality gate uses sharpness, because model uncertainty fails here</b></summary>

I first flagged photos where many pixels had probabilities near 0.5. Testing on blurred CHASE images showed the opposite of what that assumes: blur makes the model *more* confident that there are no vessels (ambiguous pixels fell from 1.1% to 0.4% while density dropped from 8.2% to 1.9%). Sharpness (variance of the Laplacian of the green channel inside the field of view) separates them cleanly:

| | Image_11L | Image_13R |
|---|---|---|
| clean | 18.4 | 12.0 |
| Gaussian blur r=2 | 2.4 | 1.9 |
| haze + blur | 0.9 | 0.6 |

Threshold: 5. Calibrated on two images only; it needs real poor-quality photos (eyelashes, reflections, small pupils) before anyone should rely on it.
</details>

<details open>
<summary><b>Inference off the UI thread, model loaded from disk</b></summary>

The 49 MB model is copied from assets to app storage once; each analysis opens it inside `Isolate.run`. That avoids copying 49 MB through an isolate port and keeps the UI responsive during inference, which takes 1.8 to 2.3 s on a Galaxy S23 Ultra (CPU, 4 threads, 960 x 960 input; 1798 and 1808 ms on Image_11L, 2296 ms on Image_13R).
</details>

<details open>
<summary><b>Encrypted store with the entry id as associated data</b></summary>

A file copied or renamed onto another entry fails authentication instead of silently decrypting as the wrong patient's photo. Writes go to a temp file and are renamed, so a crash never leaves half an entry.
</details>

## Architecture

```
lib/
  core/
    storage/encrypted_store.dart     AES-GCM blob store, key in secure storage
    settings/                        consent + language (non-sensitive only)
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

**Stack:** Flutter 3.44 · Riverpod 3 · go_router (consent redirect) · tflite_flutter (LiteRT) · cryptography (AES-GCM) · flutter_secure_storage · Material 3, light and dark

## Tests

```bash
flutter test
```

Unit tests for the metrics, overlay and crop math, the encrypted store (round trip, tamper detection, id swap, path traversal, wipe), and widget tests for the consent gate, the analysis flow with encrypted persistence, the quality flag and the German UI. TFLite needs a device, so widget tests use a fake segmenter; the model itself is validated by the parity and Dice numbers above and by the on-device run shown in the screenshots.

## Run it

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
- [ ] Extract `encrypted_store` and the consent flow as standalone packages

## Author

**Mohamed Fares Slimani**: PhD research in retinal vessel segmentation, building ML that ships.
More on GitHub: [@MFaresSlimani](https://github.com/MFaresSlimani)

## License

MIT for the code. Model weights trained on CHASE_DB1, see the dataset's terms.
