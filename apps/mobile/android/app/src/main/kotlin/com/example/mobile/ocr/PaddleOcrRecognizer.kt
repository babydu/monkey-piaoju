package com.example.mobile.ocr

import android.graphics.BitmapFactory
import java.io.File

data class PaddleOcrResponse(
    val text: String,
    val engine: String = "paddleocr",
)

class PaddleOcrRecognizer {
    fun recognizeText(imagePath: String): PaddleOcrResponse {
        val imageFile = File(imagePath)
        if (!imageFile.exists() || !imageFile.isFile) {
            throw PaddleOcrException(
                code = "image_not_found",
                message = "未找到待识别图片，请重新导入后再试",
            )
        }

        if (BitmapFactory.decodeFile(imagePath) == null) {
            throw PaddleOcrException(
                code = "image_decode_failed",
                message = "当前图片无法解码，暂时无法执行本地 OCR",
            )
        }

        if (!PaddleOcrAssetConfig.assetsEnabled) {
            throw PaddleOcrException(
                code = "paddleocr_assets_disabled",
                message = "Android 端 PaddleOCR 资源尚未启用。请在 gradle.properties 中打开 paddleOcrDownloadAssets，再重新构建应用。",
            )
        }

        if (!PaddleOcrAssetConfig.nativeEnabled) {
            throw PaddleOcrException(
                code = "paddleocr_native_disabled",
                message = "PaddleOCR native runner 尚未启用。请在 gradle.properties 中打开 paddleOcrEnableNative 后重新构建。",
            )
        }

        val runtimeStatus = PaddleOcrNativeBridge.getRuntimeStatus()
        if (runtimeStatus != "ready") {
            throw PaddleOcrException(
                code = "paddleocr_native_not_ready",
                message = "PaddleOCR native runner 当前不可用：${runtimeStatus}",
            )
        }

        val text = PaddleOcrNativeBridge
            .recognizeText(imagePath, PaddleOcrAssetConfig.assetRootDir)
            .trim()
        if (text.isEmpty()) {
            throw PaddleOcrException(
                code = "paddleocr_empty_result",
                message = "PaddleOCR 未返回可用文本，请重试或手动录入",
            )
        }

        return PaddleOcrResponse(text = text)
    }
}
