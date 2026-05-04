package com.example.mobile.ocr

import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class LocalOcrMethodHandler : MethodChannel.MethodCallHandler {
    private val paddleOcrRecognizer = PaddleOcrRecognizer()

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "recognizeText" -> handleRecognizeText(call, result)
            else -> result.notImplemented()
        }
    }

    private fun handleRecognizeText(call: MethodCall, result: MethodChannel.Result) {
        val imagePath = call.argument<String>("imagePath")?.trim().orEmpty()
        val engine = call.argument<String>("engine")?.trim().orEmpty()

        if (engine != "paddleocr") {
            result.error(
                "unsupported_engine",
                "当前仅支持 paddleocr 引擎",
                null,
            )
            return
        }

        if (imagePath.isEmpty()) {
            result.error(
                "invalid_arguments",
                "缺少 imagePath，无法执行本地 OCR",
                null,
            )
            return
        }

        try {
            val response = paddleOcrRecognizer.recognizeText(imagePath)
            result.success(
                mapOf(
                    "text" to response.text,
                    "engine" to response.engine,
                ),
            )
        } catch (error: PaddleOcrException) {
            result.error(error.code, error.message, null)
        } catch (error: Throwable) {
            result.error("paddleocr_runtime_error", error.message, null)
        }
    }
}
