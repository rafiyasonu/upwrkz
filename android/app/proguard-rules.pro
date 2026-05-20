####################################
# Flutter
####################################
-keep class io.flutter.** { *; }
-dontwarn io.flutter.**

####################################
# App classes (IMPORTANT)
####################################
-keep class com.osplupwork.upwrkz.** { *; }

####################################
# OkHttp (REQUIRED for uCrop)
####################################
-keep class okhttp3.** { *; }
-dontwarn okhttp3.**

####################################
# uCrop (image_picker dependency)
####################################
-keep class com.yalantis.ucrop.** { *; }
-dontwarn com.yalantis.ucrop.**

####################################
# Google Play Core
####################################
-keep class com.google.android.play.core.** { *; }
-dontwarn com.google.android.play.core.**

####################################
# Kotlin
####################################
-keep class kotlin.** { *; }
-dontwarn kotlin.**

####################################
# Gson / JSON
####################################
-keep class com.google.gson.** { *; }
-dontwarn com.google.gson.**

####################################
# SLF4J
####################################
-keep class org.slf4j.** { *; }
-dontwarn org.slf4j.**