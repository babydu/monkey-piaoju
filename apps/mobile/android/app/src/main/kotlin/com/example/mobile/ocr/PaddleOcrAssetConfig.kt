package com.example.mobile.ocr

import com.example.mobile.BuildConfig

object PaddleOcrAssetConfig {
    const val detectorDirName = "models/ch_PP-OCRv3_det_infer"
    const val recognizerDirName = "models/ch_PP-OCRv3_rec_infer"
    const val classifierDirName = "models/ch_ppocr_mobile_v2.0_cls_infer"
    const val labelFileName = "labels/ppocr_keys_v1.txt"

    val assetsEnabled: Boolean
        get() = BuildConfig.PADDLE_OCR_ASSETS_ENABLED

    val nativeEnabled: Boolean
        get() = BuildConfig.PADDLE_OCR_NATIVE_ENABLED

    val assetRootDir: String
        get() = BuildConfig.PADDLE_OCR_ASSET_DIR
}
