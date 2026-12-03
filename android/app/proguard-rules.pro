# Keep app entrypoints and MethodChannel bridge methods.
-keep class dev.kurogiri.aspilos.** { *; }

# Keep Dart JNI / sqlite3 / path_provider_android interop classes.
-keep class com.github.dart_lang.jni.** { *; }
-dontwarn com.github.dart_lang.jni.**
