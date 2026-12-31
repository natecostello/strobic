# Third-party code in this repository

Most of the source was written for Strobic. The files below came from elsewhere. Each keeps the notice it arrived with, in its header.

## Files from foundry / OpenCVSwiftStitch

Strobic's first prototype started from the foundry OpenCVSwiftStitch example project (the Swift version of foundry's OpenCVStitch). These files in the tree come from it:

| File | Notice in the file header |
| ---- | ------------------------- |
| `PhotosSelector/UIImage+OpenCV.h`, `PhotosSelector/UIImage+OpenCV.mm` | Copyright 2012 Washe / Foundry, with its own permission notice: free use in any project, provided redistributed source keeps the copyright and permission notice. |
| `PhotosSelector/UIImage+Rotate.h`, `PhotosSelector/UIImage+Rotate.m` | Copyright (c) 2013 Foundry. No licence text in the file. |
| `PhotosSelector/stitching.h` | Copyright (c) 2013 Foundry. No licence text in the file. |
| `PhotosSelector/stitching.cpp` | Adapted by Foundry from the stitching sample distributed with OpenCV. Carries the OpenCV licence (Intel Corporation, Willow Garage) in full. |
| `PhotosSelector/SwiftStitch-Bridging-Header.h` | No notice. A one-line header left over from the example project. |

`CVWrapper.h` and `CVWrapper.mm`, also from that project, appear in the early history of `PhotosSelector/` and were later removed from it. A copy survives under `prototypes/04-swift-ios-2016-04/` (see below).

The upstream repository as a whole is distributed under the MIT licence below. That is the licence of the repository the files were taken from; it does not replace the per-file notices above.

> The MIT License (MIT)
>
> Copyright (c) 2015 foundry
>
> Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:
>
> The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.
>
> THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

## Prototypes

`prototypes/04-swift-ios-2016-04/` holds an earlier copy of the same foundry files, plus `CVWrapper.*`, `AppDelegate.swift` and `SwViewController.swift`, which carry Foundry copyright headers (2013 and 2014) and were modified, relative to upstream, for the prototype. The upstream licence file is included there as `LICENSE-foundry-OpenCVSwiftStitch`.

## Apple sample code

Four files in `PhotosSelector/` are from Apple sample code and are not covered by the MIT licence in `LICENSE`:

- `NSIndexSet+Convenience.h`, `NSIndexSet+Convenience.m`
- `UICollectionView+Convenience.h`, `UICollectionView+Convenience.m`

Each carries the header "Copyright (C) 2015 Apple Inc. All Rights Reserved. See LICENSE.txt for this sample's licensing information". The `LICENSE.txt` that header refers to belonged to Apple's sample project and was never copied into this one, so it is not in this repository. The files remain Apple's, under the terms of that sample licence.

## Images and video

The photographs, screenshots and video under `docs/img/`, and the demo photographs under `PhotosSelector/Assets.xcassets/DemoImages/`, are not covered by the MIT licence in `LICENSE`. They are included to show what the app did. All rights are reserved by the author, except that the preview video's voice-over and music were made by others and remain theirs.

## Dependencies (not included)

OpenCV 3.1 (BSD 3-clause), JDFTooltips, Fabric and Crashlytics were pulled in through CocoaPods. Their code is not in this repository.
