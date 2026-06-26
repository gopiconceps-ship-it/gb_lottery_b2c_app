############################################
# Flutter
############################################

-keep class io.flutter.embedding.android.FlutterActivity { *; }
-keep class io.flutter.embedding.engine.FlutterEngine { *; }
-keep class io.flutter.plugin.common.MethodChannel { *; }

############################################
# Keep annotations (important for Gson / Retrofit / etc)
############################################

-keepattributes Signature
-keepattributes *Annotation*

############################################
# Your app models (SAFE FIX)
############################################

-keep class com.example.gb_lottery.models.** { *; }

############################################
# Gson (if used)
############################################

-keep class com.google.gson.** { *; }
-dontwarn com.google.gson.**

############################################
# Firebase (only if used)
############################################

-dontwarn com.google.firebase.**
-keep class com.google.firebase.** { *; }

############################################
# Google Play Services (only if used)
############################################

-dontwarn com.google.android.gms.**
-keep class com.google.android.gms.** { *; }

############################################
# Remove warnings (safe for Flutter builds)
############################################

-dontwarn io.flutter.embedding.**