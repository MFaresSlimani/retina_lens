# Retina Lens

On-device retinal vessel segmentation in Flutter. Pick a fundus photo, get a vessel map on top of it and a vessel density score, computed entirely on the phone. Nothing is uploaded.

It runs the U-Net (ResNet-34 encoder) I trained on CHASE_DB1 during my PhD research on retinal vessel segmentation, exported with [fundus-ml-export](https://github.com/MFaresSlimani/fundus-ml-export) and fed by [fundus_preprocess](https://github.com/MFaresSlimani/fundus_preprocess).

> **Not a medical device.** Research and education only. Not for diagnosis or treatment.

## Screenshots

Release build on a Galaxy S23 Ultra, analysing CHASE_DB1 Image_11L.

<p>
  <img src="docs/screenshots/result.png" alt="Vessel map overlaid on a fundus photo, with vessel density 8.1%, sharpness 18.6 and model time" width="250">
  <img src="docs/screenshots/consent.png" alt="Consent screen stating that the app is not a medical device" width="250">
  <img src="docs/screenshots/home_empty.png" alt="Home screen with no analyses yet" width="250">
  <img src="docs/screenshots/settings_de.png" alt="Settings screen in German" width="250">
</p>

## What it does

- **Vessel map**: probability overlay on the photo, adjustable opacity, pinch to zoom
- **Vessel density**: share of the visible retina (field of view) covered by vessels, the biomarker from my imaging-agent research
- **Quality gate**: flags photos too blurry for the density to be meaningful (see below)
- **Encrypted history**: photos, maps and results stored with AES-256-GCM, key in Android Keystore / iOS Keychain
- **Consent first**: explicit "not a diagnosis" consent before anything runs, withdrawable, plus "delete all data"
- **German and English**

## Accuracy, measured, not assumed

The same model, two pipelines, Dice against the expert annotation (1st human observer) inside the field of view:

| CHASE_DB1 test image | Research pipeline (PyTorch, native resolution) | This app's pipeline (960 px letterbox, TFLite fp16) |
|---|---|---|
| Image_11L | 0.836 | 0.833 |
| Image_13R | 0.799 | 0.799 |

Export parity on a real fundus image (`docs/export_report.md`): the fp16 model is half the size (49 MB) and agrees with PyTorch on 100% of mask pixels.

## Engineering decisions

**960 px input, not the usual 512.** The model was trained at CHASE_DB1's native scale (field of view about 920 px wide). Shrinking photos to 512 would halve vessel width and push thin vessels below what the model learned to see. Input size is not a free parameter; it is part of what the model learned.

**Preprocessing is a contract, not code.** `assets/models/preprocess_spec.json` is written by the export pipeline and read by the app. Normalization is inside the model graph, so the app only scales to [0, 1]. `fundus_preprocess` resizes byte-identically to Pillow, so the phone sees what training saw.

**The quality gate uses sharpness, because model uncertainty fails here.** I first flagged photos where many pixels had probabilities near 0.5. Testing on blurred CHASE images showed the opposite of what that assumes: blur makes the model *more* confident that there are no vessels (ambiguous pixels fell from 1.1% to 0.4% while density dropped from 8.2% to 1.9%). Sharpness (variance of the Laplacian of the green channel inside the field of view) separates them cleanly:

| | Image_11L | Image_13R |
|---|---|---|
| clean | 18.4 | 12.0 |
| Gaussian blur r=2 | 2.4 | 1.9 |
| haze + blur | 0.9 | 0.6 |

Threshold: 5. Calibrated on two images only; it needs real poor-quality photos (eyelashes, reflections, small pupils) before anyone should rely on it.

**Inference off the UI thread, model loaded from disk.** The 49 MB model is copied from assets to app storage once; each analysis opens it inside `Isolate.run`. That avoids copying 49 MB through an isolate port and keeps the UI responsive during inference, which takes 1.8 to 2.3 s on a Galaxy S23 Ultra (CPU, 4 threads, 960 x 960 input; 1798 and 1808 ms on Image_11L, 2296 ms on Image_13R).

**Encrypted store with the entry id as associated data.** A file copied or renamed onto another entry fails authentication instead of silently decrypting as the wrong patient's photo. Writes go to a temp file and are renamed, so a crash never leaves half an entry.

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

Riverpod 3 for state, go_router with a consent redirect, Material 3 with light and dark themes.

## Tests

```bash
flutter test
```

Unit tests for the metrics, overlay and crop math, the encrypted store (round trip, tamper detection, id swap, path traversal, wipe), and widget tests for the consent gate, the analysis flow with encrypted persistence, the quality flag and the German UI. TFLite needs a device, so widget tests use a fake segmenter; the model itself is validated by the parity and Dice numbers above.

## Run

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

## License

MIT for the code. Model weights trained on CHASE_DB1, see the dataset's terms.
