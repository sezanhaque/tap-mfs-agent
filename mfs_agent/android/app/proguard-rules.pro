# Note: This file is not required for flutter_local_notifications v19 and higher

# Remove source file names and lines from the bytecode
-renamesourcefileattribute SourceFile
#-keepattributes SourceFile,LineNumberTable

# Flatten the package hierarchy into a single anonymous package
-repackageclasses ''

# JNI: the native symbol Java_com_trustandpay_agentapp_security_TapCodec_fmt encodes
# this exact class FQN — renaming/repackaging it would break the pin check in release.
-keep class com.trustandpay.agentapp.security.TapCodec { *; }

## Gson rules
# Gson uses generic type information stored in a class file when working with fields. Proguard
# removes such information by default, so configure it to keep all of it.
-keepattributes Signature

# For using GSON @Expose annotation
-keepattributes *Annotation*

# Gson specific classes
-dontwarn sun.misc.**
#-keep class com.google.gson.stream.** { *; }

# Remove source file names and lines from the bytecode
-renamesourcefileattribute SourceFile
#-keepattributes SourceFile,LineNumberTable

# Flatten the package hierarchy into a single anonymous package
-repackageclasses ''

# Prevent proguard from stripping interface information from TypeAdapter, TypeAdapterFactory,
# JsonSerializer, JsonDeserializer instances (so they can be used in @JsonAdapter)
-keep class * extends com.google.gson.TypeAdapter
-keep class * implements com.google.gson.TypeAdapterFactory
-keep class * implements com.google.gson.JsonSerializer
-keep class * implements com.google.gson.JsonDeserializer


# Prevent R8 from leaving Data object members always null
-keepclassmembers,allowobfuscation class * {
  @com.google.gson.annotations.SerializedName <fields>;
}

# Retain generic signatures of TypeToken and its subclasses with R8 version 3.0 and higher.
-keep,allowobfuscation,allowshrinking class com.google.gson.reflect.TypeToken
-keep,allowobfuscation,allowshrinking class * extends com.google.gson.reflect.TypeToken

#Flutter Wrapper
# -keep class io.flutter.app.** { *; }
# -keep class io.flutter.plugin.**  { *; }
# -keep class io.flutter.util.**  { *; }
# -keep class io.flutter.view.**  { *; }
# -keep class io.flutter.**  { *; }
# -keep class io.flutter.plugins.**  { *; }
# -keep class io.flutter.plugin.editing.** { *; }

-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.app.FlutterApplication { *; }
# -keep class io.flutter.app.FlutterPlayStoreSplitApplication { *; }


#Firebase
-keep class com.google.firebase.** { *; }
-keep class com.firebase.** { *; }
-keep class org.apache.** { *; }
-keepnames class com.fasterxml.jackson.** { *; }
-keepnames class javax.servlet.** { *; }
-keepnames class org.ietf.jgss.** { *; }
-dontwarn org.w3c.dom.**
-dontwarn org.joda.time.**
-dontwarn org.shaded.apache.**
-dontwarn org.ietf.jgss.**
-keepattributes Signature
-keepattributes *Annotation*
-keepattributes EnclosingMethod
-keepattributes InnerClasses
-keep class androidx.lifecycle.DefaultLifecycleObserver

# Play Core
-keep class com.google.android.play.core.** { *; }
-dontwarn com.google.android.play.core.**

# Flutter SplitCompat
-keep class io.flutter.app.FlutterPlayStoreSplitApplication { *; }
-keep class io.flutter.embedding.engine.deferredcomponents.** { *; }
-dontwarn io.flutter.embedding.engine.deferredcomponents.**
-dontwarn com.google.android.play.core.splitinstall.**
-dontwarn java.awt.**
-dontwarn javax.imageio.ImageIO

# Strip standard Android platform logs
-assumenosideeffects class android.util.Log {
    public static boolean isLoggable(java.lang.String, int);
    public static int v(...);
    public static int d(...);
    public static int i(...);
    public static int w(...);
    public static int e(...);
}