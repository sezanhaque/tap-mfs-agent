# ==============================================================================
# TAP Agent App — R8 rules (com.trustandpay.agentapp)
#
# Keep this file minimal. Already handled elsewhere:
#  * Libraries (AndroidX, Kotlin, Firebase, Play services, Flutter plugins)
#    ship their own consumer rules.
#  * AGP's proguard-android-optimize.txt keeps native method names, enum
#    values()/valueOf(), Parcelable CREATOR, @Keep, @JavascriptInterface.
#  * AAPT2 keeps every class named in AndroidManifest.xml.
#  * The Flutter Gradle plugin adds flutter_proguard_rules.pro; the engine's
#    JNI entry points are @Keep.
# Blanket `-keep class x.** { *; }` rules stop R8 from shrinking and obfuscating,
# so add a rule here only for something R8 provably breaks, and say why.
# If R8 reports missing classes, copy only the needed lines from
# build/app/outputs/mapping/release/missing_rules.txt.
# ==============================================================================

# Crashlytics: line numbers stay readable, original file names do not ship.
# The Crashlytics Gradle plugin uploads mapping.txt for minified builds.
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile

# Move every obfuscated class into the root package (smaller dex, less structure leaked).
-repackageclasses ''

# libtapcodec.so exports Java_com_trustandpay_agentapp_security_TapCodec_*,
# so the package, class and native method names are part of the JNI ABI.
-keep class com.trustandpay.agentapp.security.TapCodec { native <methods>; }

# RootBeer ships no consumer rules; libtoolChecker.so binds
# Java_com_scottyab_rootbeer_RootBeerNative_* by JNI name.
-keep class com.scottyab.rootbeer.RootBeerNative { native <methods>; }

# Release builds carry no android.util.Log calls (or their message strings).
-assumenosideeffects class android.util.Log {
    public static boolean isLoggable(java.lang.String, int);
    public static int v(...);
    public static int d(...);
    public static int i(...);
    public static int w(...);
    public static int e(...);
}
