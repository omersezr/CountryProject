# Cüzdanım - ProGuard Rules
# Security-focused obfuscation configuration

# Keep Flutter classes
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.**

# Keep Isar models (required for reflection)
-keep class com.example.cuzdanim.models.** { *; }
-keep class isar.** { *; }
-dontwarn isar.**

# Aggressive obfuscation
-repackageclasses
-allowaccessmodification
-optimizationpasses 5

# Remove logging in production
-assumenosideeffects class android.util.Log {
    public static *** d(...);
    public static *** v(...);
    public static *** i(...);
    public static *** w(...);
    public static *** e(...);
}

# Remove debug prints
-assumenosideeffects class java.io.PrintStream {
    public void println(%);
    public void println(**);
}

# Obfuscate strings (helps hide sensitive string literals)
-adaptclassstrings

# Keep native methods
-keepclasseswithmembernames class * {
    native <methods>;
}

# Keep Google Mobile Ads
-keep class com.google.android.gms.ads.** { *; }
-dontwarn com.google.android.gms.**

# Keep Play Services
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.android.gms.**

# Keep RevenueCat (if using)
-keep class com.revenuecat.purchases.** { *; }
-dontwarn com.revenuecat.purchases.**

# Keep Firebase
-keep class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**

# Keep Crashlytics
-keepattributes SourceFile,LineNumberTable
-keep class com.google.firebase.crashlytics.** { *; }
-dontwarn com.google.firebase.crashlytics.**

# Security: Remove stack traces from exceptions (optional, for extra security)
# -assumenosideeffects class java.lang.Throwable {
#     public void printStackTrace();
# }

# Keep serialization classes
-keepclassmembers class * implements java.io.Serializable {
    static final long serialVersionUID;
    private static final java.io.ObjectStreamField[] serialPersistentFields;
    private void writeObject(java.io.ObjectOutputStream);
    private void readObject(java.io.ObjectInputStream);
    java.lang.Object writeReplace();
    java.lang.Object readResolve();
}

# Keep Gson (if using for JSON)
-keepattributes Signature
-keepattributes *Annotation*
-keep class com.google.gson.** { *; }
-keep class sun.misc.Unsafe { *; }

# Optimization
-dontpreverify
-optimizations !code/simplification/arithmetic,!code/simplification/cast,!field/*,!class/merging/*

# Keep annotation for debugging (remove in production)
-keepattributes *Annotation*,Signature,Exception

# Warning suppression
-dontwarn javax.annotation.**
-dontwarn kotlin.**
-dontwarn org.conscrypt.**
-dontwarn org.bouncycastle.**
-dontwarn org.openjsse.**

