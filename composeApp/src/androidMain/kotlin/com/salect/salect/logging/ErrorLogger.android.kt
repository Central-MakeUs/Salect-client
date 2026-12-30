package com.salect.salect.logging

import android.util.Log

internal actual fun logError(tag: String, message: String) {
    Log.e(tag, message)
}
