This directory is the future PaddleOCR native runner entry.

Current state:
- `CMakeLists.txt` wires a minimal JNI shared library.
- `paddle_ocr_jni.cpp` is a stub that lets Kotlin/Flutter call into JNI.
- PaddleLite and OpenCV are not linked yet.

Next step:
- Replace the stub with a minimized adaptation of PaddleOCR Android demo native runner.
- Link PaddleLite and OpenCV from `apps/mobile/android/app/PaddleLite` and `apps/mobile/android/app/OpenCV`.
- Keep ABI limited to `arm64-v8a` unless the product explicitly needs more.
