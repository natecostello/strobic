# Strobic

Strobic was an iOS app that took a burst of photos (or any series of related photos) and composited them into a single action-sequence image, on the device, in about a second per frame on an iPhone 7.

It was designed, built and shipped by one person. It was on the App Store from April 2017 until it was withdrawn in October 2019. This repository is an archive of the source with its full commit history. It is not maintained and will not build today (see "Build status").

## How the image pipeline works

Everything below lives in `PhotosSelector/`. The coordinating class is `TFSUtility.mm`. Registration runs on the CPU and uses OpenCV for the feature detection, matching and homography fit. Everything after that runs on the GPU as Core Image kernels written for this app (`*.cikernel`, each wrapped by a `TS*Filter` class).

1. **Load.** The user picks a burst or album through the Photos framework. `TFSPhotoStore` hands frames to the pipeline as `CIImage` objects at whatever scale a stage asks for.

2. **Pick working resolutions.** `computeScaleFactors` derives three scale factors from the key frame's pixel count: one for alignment (0.6 megapixels), one for the on-screen preview (0.6 megapixels), one for the output image (2 megapixels by default). The key frame is the middle frame of the series.

3. **Register each frame to the key frame.** `computeWarpedCorners` does this per frame, at the reduced alignment resolution:
   - convert to grayscale, then CLAHE contrast equalisation (OpenCV; a switch the app always turns on)
   - AKAZE keypoints and descriptors (OpenCV)
   - brute-force Hamming matching, two nearest neighbours, ratio test at 0.5 (OpenCV `BFMatcher`; helpers in `stamping.cpp`)
   - `findHomography` with RANSAC, reprojection threshold 0.9 (OpenCV)
   - scale the homography back up to full size

   The algorithms in that list are OpenCV's implementations, called as a library. What is specific to this app is the arrangement around them: registering at reduced resolution and rescaling the homography, and the corner-point representation described next.

   The result is stored as the four warped corner points of each frame, not as a matrix. That lets the actual warp run later on the GPU (`CIPerspectiveTransform`) at any resolution. If a frame has too few matches, or no homography is found, the app reports the photos as unrelated and stops.

4. **Build the average image.** `averageAllImagesForOutputResolution` makes two passes with a `CIImageAccumulator`:
   - Pass one (`countNonBlack.cikernel`) counts, per pixel, how many warped frames actually cover that pixel, and keeps the reciprocal. Frames do not overlap perfectly after alignment, so a plain divide-by-N would darken the edges.
   - Pass two multiplies each warped frame by that reciprocal and adds it to the accumulator (`multiplyImages`, `addImages`). The frames pass through a transfer-function kernel on the way in and the inverse on the way out (`linearToSRGB`, `sRGBToLinear`).

   With enough frames the moving subject averages away, so this image stands in for the empty background.

5. **Composite the action.** `computeMaxDifferenceForOutputResolution` starts the accumulator with the average image, then walks the selected frames in order. For each frame, `filteredMaxDifferenceTran.cikernel` decides per pixel:
   - how far the frame is from the average (sum of absolute RGB differences, measured on Gaussian-blurred copies to suppress noise)
   - how far the composite so far is from the average
   - if the frame beats the composite by more than the threshold, mix the frame's pixel in at this frame's opacity. Otherwise leave the composite alone.

   Pixels outside the frame's warped footprint are skipped. Opacity ramps linearly from the start value to the end value across the series, which gives the fade (ghost) effect.

6. **Preview and output.** The shipped app runs the pipeline once, at output resolution (`createOutputResolutionImage`). The on-screen preview is that result scaled down. Display- and full-resolution variants of the stages are still in `TFSUtility.mm`, but under `#pragma mark - Unused Functions`. Each stage has a validity flag, so changing the threshold or opacity reruns only the compositing stage, and changing the frame selection reruns averaging and compositing but not registration.

The user controls are the frame selection, the threshold, and the start and end opacity.

### Which kernels are used

The shipped pipeline runs six custom kernels: `countNonBlack`, `multiplyImages`, `addImages`, `linearToSRGB`, `sRGBToLinear` and `filteredMaxDifferenceTran`. The other `.cikernel` files in `PhotosSelector/` are not part of it: an unblurred alternative to the compositing kernel that the code never selects, an earlier compositing kernel, and kernels written for a back-end rewrite tried in January 2017 that did not ship.

## Known limits

From the App Store description: anything that appears to move (shadows, parallax, reflections, trees in the wind, other people) gets classified as action. It worked best with limited camera movement, limited overlap between positions, and a subject that contrasts with the background.

## Repository layout

- `PhotosSelector/` - app source (Objective-C, Objective-C++, C++, Core Image kernels, xibs, assets)
- `PhotosSelector/TFSUtility.mm` - the pipeline described above
- `PhotosSelector/stamping.cpp` - registration helpers, and the original all-OpenCV version of the pipeline from the command line prototype
- `PhotosSelector/TFS*ViewController.*` - source list, photo and burst grids, editor, final display
- `cqwnc.xcodeproj`, `cqwnc.xcworkspace` - Xcode project
- `Podfile`, `Podfile.lock` - dependencies (OpenCV 3.1, JDFTooltips, Fabric, Crashlytics)
- `docs/` - the archive page (GitHub Pages)
- `archive/` - text notes from the time: App Store description, preview script, submission checklist, Core Image tuning notes
- `prototypes/` - source snapshots of the Python, C++, Core Image and Swift prototypes that came before the app, with the working log from that period

## How this archive was made

The archive around the original code was prepared in December 2026 with AI coding assistant aid, under the author's direction: this README, `NOTICE.md`, the page in `docs/`, the folder READMEs, and the history clean-up described below.

## About the history

The original development is 376 commits, July 2016 to March 2017, on 16 branches. The `itunes_submittal_*` branches mark builds sent to Apple. The earlier ones went out for beta testing through TestFlight, which began in January 2017. The last, from 27 March 2017, is version 1.1 build 4, the final code before the app went on sale in April 2017. The archive material (README, page, licence, notices, prototypes, text notes in `archive/`) was added in December 2026 as a single commit on top.

The history was rewritten before it was published here, so commit IDs differ from the original local repository:

- `Pods/` and an earlier vendored `opencv2.framework/` were removed. They held third-party binaries over GitHub's 100 MB file limit. The Podfile and its lock file remain as the record of what was used.
- Two Fabric (Crashlytics) keys were replaced with `FABRIC_KEY_REMOVED`. Fabric has been shut down.
- Per-user Xcode state (`xcuserdata`) was removed.
- The developer's personal email address was replaced: with a GitHub noreply address in commit metadata, and with `EMAIL_REMOVED` where the app's "email the developer" feature had it in source.
- Metadata (camera details, capture time and location) was stripped from every image. The pixels are unchanged.
- An absolute path to the developer's home folder in the Xcode workspace file was replaced with a relative one.

Nothing else was changed in the original commits. Their messages, dates and order are as written.

## Build status

This is an archive. The project targets iOS 9, depends on the OpenCV 3.1 pod and on Fabric (discontinued), and has not been updated for current Xcode. No attempt has been made to modernise it.

## Licence

The original code is released under the MIT licence. See [LICENSE](LICENSE). Many source files still carry the "All rights reserved" header Xcode generated at the time, under the names TunaFishSandwich, tunafish and ellipsis.com. Those were the author's own labels, and the LICENSE file is what applies now.

Files that came from other projects keep their own notices and are not covered by that licence. Neither are the images and video. See [NOTICE.md](NOTICE.md).
