package com.salect.salect.logging

internal actual fun logError(tag: String, message: String) {
    System.err.println("$tag: $message")
}
