package com.salect.salect

interface Platform {
    val name: String
}

expect fun getPlatform(): Platform