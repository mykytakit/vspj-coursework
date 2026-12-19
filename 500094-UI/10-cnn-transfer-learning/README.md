# 10 – CNN transfer learning (SqueezeNet)

**Semester:** summer 2025/26 · **Tech:** MATLAB Deep Learning Toolbox, SqueezeNet, TensorFlow Flowers dataset

Image classification with a pretrained CNN, then **transfer learning** to a new dataset, followed by error analysis and a look inside the network.

## pretrained/
SqueezeNet (ImageNet) classifies 10 images, a mix of ImageNet categories, objects outside ImageNet and my own phone photos. It prints top-5 predictions and timing, and [ANALYZA_PRETRAINED.txt](pretrained/ANALYZA_PRETRAINED.txt) discusses where and why it fails. > **Note:** the test images aren't included in the repo. Add your own images (.jpg/.png, at least 200×200 px) to `pretrained/obrazky_test/` before running.

**Run:** `klasifikace_pretrained`

## transfer-learning/
SqueezeNet adapted to **5 flower classes** (daisy, dandelion, roses, sunflowers, tulips). Setup:
- The last 1×1 conv and classifier are replaced, the rest is used as a feature extractor.
- SGDM, 10 epochs, mini-batch 16, learning rate 1e-4 (10× for the new layers).
- Augmentation: ±15° rotation, horizontal flip, ±10 px shifts.

| Class | Accuracy |
|---|---|
| daisy | 85.8 % |
| dandelion | 93.3 % |
| roses | 83.6 % |
| sunflowers | 91.4 % |
| tulips | 87.5 % |
| **overall (735 test images)** | **88.71 %** |

Training took 39 minutes on CPU: MATLAB didn't use the RTX 3070 without the Parallel Computing Toolbox. Inference takes about 7 ms per image. The interpretation is in [VYSLEDKY.txt](transfer-learning/VYSLEDKY.txt).

![Confusion matrix](transfer-learning/confusion_matrix.png)

**Run, in order:** `stahni_dataset` (downloads Flowers into `dataset/`), `priprava_dat` (80/20 split, `rng(42)`), `transfer_learning`, `vyhodnoceni`.

## error-analysis/
Top-5 predictions for all 83 errors ([top5_chyby.txt](error-analysis/top5_chyby.txt)):
- **roses ↔ tulips** is the main confusion, with 24 of 83 errors. I had expected daisy ↔ dandelion to dominate, but it came third.
- In 79 of 83 errors the true class was still in the top 3, and in all 83 it was in the top 5.
- 43 errors were "confident" (top-1 above 80 %), so the network often doesn't know that it doesn't know.

[analyza_chyb.txt](error-analysis/analyza_chyb.txt) has the discussion and ideas for improving the model.

## webcam/
Real-time classification from a webcam using the trained network. It needs the *MATLAB Support Package for USB Webcams*. **Run:** `realtime_webcam`

> **Note:** no screenshot or recording is included, because this needs a live camera. To see it working, run the script yourself and point the camera at a picture of a flower.

## activations/
Feature maps from the first, middle and last conv layers. Early layers respond to edges and colours, later layers to flower parts, and the final layer has one sparse map per class.

![conv1 activations](activations/aktivace_conv1.png)

**Run:** `vizualizace_aktivaci`

Also completed: MATLAB Deep Learning Onramp.
