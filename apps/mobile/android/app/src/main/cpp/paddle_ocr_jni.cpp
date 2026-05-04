#include <jni.h>
#include <string>

namespace {
const char* kStatus = "native bridge stub: CMake/JNI wired, PaddleLite/OpenCV runner not linked yet";
}

extern "C" JNIEXPORT jstring JNICALL
Java_com_example_mobile_ocr_PaddleOcrNativeBridge_getRuntimeStatus(
    JNIEnv* env,
    jobject /* this */) {
  return env->NewStringUTF(kStatus);
}

extern "C" JNIEXPORT jstring JNICALL
Java_com_example_mobile_ocr_PaddleOcrNativeBridge_recognizeText(
    JNIEnv* env,
    jobject /* this */,
    jstring /* image_path */,
    jstring /* asset_root_dir */) {
  return env->NewStringUTF("");
}
