package com.example.mobile.ocr

class PaddleOcrException(
    val code: String,
    override val message: String,
) : RuntimeException(message)
