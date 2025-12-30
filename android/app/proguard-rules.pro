# Flutter
-keep class io.flutter.** { *; }
-dontwarn io.flutter.**

# App classes (IMPORTANT)
-keep class com.pusher.channels_flutter_example.** { *; }

# Google Play Core (FIX FOR R8 ERROR)
-keep class com.google.android.play.core.** { *; }
-dontwarn com.google.android.play.core.**

# Kotlin
-keep class kotlin.** { *; }
-dontwarn kotlin.**

# Gson / JSON (safe)
-keep class com.google.gson.** { *; }
-dontwarn com.google.gson.**