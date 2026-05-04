PaddleOCR Android assets live under this directory.

To enable automatic downloads during build, set `paddleOcrDownloadAssets=true`
in `apps/mobile/android/gradle.properties` or pass `-PpaddleOcrDownloadAssets=true`
to Gradle.

Expected layout:
- `models/ch_PP-OCRv3_det_infer/`
- `models/ch_PP-OCRv3_rec_infer/`
- `models/ch_ppocr_mobile_v2.0_cls_infer/`
- `labels/ppocr_keys_v1.txt`

The current branch only prepares the asset pipeline and Flutter MethodChannel.
Native PaddleLite/OpenCV runtime wiring still needs to be added.

If you also want the JNI runner scaffolding enabled during build, set:
- `paddleOcrEnableNative=true`

Recommended current local test flags:
- `paddleOcrDownloadAssets=true`
- `paddleOcrEnableNative=true`
- `paddleOcrAbiFilters=arm64-v8a`
