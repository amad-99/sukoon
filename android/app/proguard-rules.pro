# Flutter
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# Deferred components / Play Core (optional; not shipped — silence R8)
-dontwarn com.google.android.play.core.splitcompat.SplitCompatApplication
-dontwarn com.google.android.play.core.splitinstall.SplitInstallException
-dontwarn com.google.android.play.core.splitinstall.SplitInstallManager
-dontwarn com.google.android.play.core.splitinstall.SplitInstallManagerFactory
-dontwarn com.google.android.play.core.splitinstall.SplitInstallRequest$Builder
-dontwarn com.google.android.play.core.splitinstall.SplitInstallRequest
-dontwarn com.google.android.play.core.splitinstall.SplitInstallSessionState
-dontwarn com.google.android.play.core.splitinstall.SplitInstallStateUpdatedListener
-dontwarn com.google.android.play.core.tasks.OnFailureListener
-dontwarn com.google.android.play.core.tasks.OnSuccessListener
-dontwarn com.google.android.play.core.tasks.Task

# Geolocator / Play services
-dontwarn com.google.android.gms.**

# Keep JNI / sqlite for muslim_data
-keep class io.requery.android.** { *; }
-keep class com.jetradarmobile.** { *; }

# Keep all Sukoon native classes (widgets, mute, receivers, services).
-keep class com.example.sukoon.** { *; }

# Native Adhan calculator (widget self-refill)
-keep class com.batoulapps.adhan.** { *; }
-dontwarn com.batoulapps.adhan.**

# shared_preferences_android JNI / DataStore (release minify)
-keep class androidx.datastore.** { *; }
-keepclassmembers class * {
    @androidx.annotation.Keep *;
}
