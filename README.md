# Frequency Domain Noise Analysis and Filtering for Video Signals

MATLAB implementation and report analyzing low-light noise in the frequency domain and evaluating low-pass filtering on video frames (`23/ENG/064`)[cite: 3, 4, 23].

## Overview

This project investigates frequency-domain noise characteristics and low-pass filtering on a low-light indoor video captured with a **Samsung A36 5G** camera (`Original_video.mp4`, **10.02 s**, **24.36 fps**, **1280×720** pixels)[cite: 6, 23]. Five frames are sampled between **15%** and **85%** of the video duration, and **Frames 2, 3, and 5** are converted to grayscale (`double` precision) and transformed to the frequency domain via `fft2` and `fftshift` to compare **Ideal Low-Pass Filtering (ILPF)** and **Gaussian Low-Pass Filtering (GLPF)** (`D0 = 50, 70, 90`)[cite: 5, 8, 9, 23].

## Key Findings

* **Spectral Distribution:** Magnitude spectra show strong low-frequency energy near the center, horizontal/vertical cross-like structures from room/window edges and brightness transitions, and broader high-frequency energy associated with low-light grain and sensor noise[cite: 10, 11].
* **ILPF vs. GLPF:** Both filters reduce high-frequency noise, but **GLPF** produces smoother, more natural reconstructions with fewer harsh edge artifacts than the abrupt cutoff of **ILPF**[cite: 16, 19].
* **Cutoff Selection (`D0 = 50, 70, 90`):** Lower cutoffs (`D0 = 50`) smooth more strongly with greater detail loss, higher cutoffs (`D0 = 90`) retain more detail with less denoising, and **`D0 = 70`** provides the most balanced trade-off for the selected frames[cite: 15, 19].

## Repository Structure

```text
.
├── Figures/
│   ├── FFT Analysis of Selected Frames.png
│   ├── Filtering Results - Frame 2.png
│   ├── Filtering Results - Frame 3.png
│   ├── Filtering Results - Frame 5.png
│   ├── Five Extracted Frames.png
│   ├── Gaussian LPF Comparison - Frame 2.png
│   ├── Gaussian LPF Comparison - Frame 3.png
│   └── Gaussian LPF Comparison - Frame 5.png
├── video_frequency_filtering.m
├── Original_video.mp4
└── Frequency_Domain_Noise_Analysis_Report.pdf
```
[cite: 1, 23]

## How to Run

1. Place `Original_video.mp4` in the working directory (the script creates a `results/` folder automatically for exported images)[cite: 23].
2. Open `video_frequency_filtering.m` in MATLAB (requires Image Processing Toolbox functions such as `rgb2gray`, `im2double`, and `mat2gray`)[cite: 23].
3. Run the script to extract the 5 frames (`1.50 s` to `8.51 s`), generate magnitude spectra (`log(1 + abs(F_shifted))`), run ILPF and GLPF at `D0 = 70`, and compare GLPF outputs across `D0 = [50, 70, 90]`[cite: 7, 8, 23].

## Report & Attribution

* **Report:** `Frequency_Domain_Noise_Analysis_Report.pdf` (Submission Date: `09/07/2026`, Index No: `23/ENG/064`)[cite: 3]
* **Note:** Confirm collaborator/course permissions before publishing any shared assignment files or personal/academic identifiers publicly.
