# Prototypes

How the method was worked out before the app in `PhotosSelector/` existed. The four folders are snapshots of source files only: no images, binaries, project files or build output. Each source file is an exact copy of the prototype's own file as it was left in 2016. The working log kept at the time is here too (see Development notes below).

| Folder | When | What it is |
| ------ | ---- | ---------- |
| `01-python-2016-02/` | Feb 2016 | First experiments in Python with OpenCV: ECC and feature-based alignment (SIFT with FLANN, ORB), then `utils.py` with the first average image and max-difference composite. |
| `02-cpp-command-line-2016-02/` | From 28 Feb 2016 | The same pipeline rewritten in C++ as a command line tool. Brute-force matching with the ratio test, RANSAC homography, canvas sizing, average and max-difference images, CLAHE pre-processing. `utilities.cpp` is the ancestor of `PhotosSelector/stamping.cpp`. |
| `03-core-image-kernels-2016-04/` | Apr 2016 | First custom Core Image kernels (invert, average, count non-black), written to see whether the per-pixel stages could move to the GPU. |
| `04-swift-ios-2016-04/` | Apr to May 2016 | First version on a phone: a Swift app built on the foundry OpenCVSwiftStitch example, with the OpenCV pipeline behind an Objective-C++ wrapper and the first `TS*Filter` kernels. Memory limits here led to the Objective-C rewrite that became the app. |

## Development notes

`development-notes-2016.txt` is the working log kept alongside these prototypes, February to April 2016. It records the reasoning behind choices that are still in the shipped code: brute-force matching with a ratio test around 0.5, a low RANSAC reprojection threshold, CLAHE before feature detection, the average that ignores black pixels, the decision not to use OpenCV's stitcher, and the move to Objective-C after the first run on a phone hit memory limits.

It is the original text, except that three personal passages were replaced with a bracketed marker saying what was removed, and one line of informal language was removed and marked.

## Third-party files

`04-swift-ios-2016-04/` contains files from foundry's OpenCVSwiftStitch (`CVWrapper.*`, `UIImage+OpenCV.*`, `UIImage+Rotate.*`, `stitching.*`, `AppDelegate.swift`, `SwViewController.swift` and the bridging header started from that project). Its licence is included as `LICENSE-foundry-OpenCVSwiftStitch`. See also `NOTICE.md` at the repository root.
