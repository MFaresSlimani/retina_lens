| backend | size MB | max abs diff | mask agreement | p50 ms | p90 ms | parity |
|---|---|---|---|---|---|---|
| torch | - | 0.00e+00 | 1.0000 | 1012.9 | 1012.9 | ok |
| onnx | 97.748 | 7.54e-06 | 1.0000 | 866.7 | 866.7 | ok |
| tflite_fp32 | 97.739 | 1.07e-05 | 1.0000 | 2688.9 | 2688.9 | ok |
| tflite_fp16 | 48.901 | 5.46e-03 | 1.0000 | 2712.5 | 2712.5 | ok |
