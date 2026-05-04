package com.example.mobile.ocr

object PaddleOcrNativeBridge {
    init {
        if (PaddleOcrAssetConfig.nativeEnabled) {
            System.loadLibrary("ticket_manager_ocr")
        }
    }

    external fun getRuntimeStatus(): String

    external fun recognizeText(
        imagePath: String,
        assetRootDir: String,
    ): String
}
