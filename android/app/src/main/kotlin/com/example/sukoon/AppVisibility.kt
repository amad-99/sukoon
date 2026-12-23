package com.example.sukoon

/** Tracks whether Sukoon is on screen, so the guard notification can stay hidden. */
object AppVisibility {
    @Volatile
    var inForeground: Boolean = false
}
