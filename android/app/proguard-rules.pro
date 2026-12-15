# --- RCX-TV ProGuard Rules ---
# IMPORTANT: the app package is com.nk.nktv. Using the wrong package here
# previously let R8 strip the @Serializable navigation classes, crashing the release build at launch.

# ── kotlinx.serialization ──────────────────────────────────────────────────────
-keepattributes *Annotation*, InnerClasses
-dontnote kotlinx.serialization.AnnotationsKt

# Keep the serialization runtime
-keepclassmembers class kotlinx.serialization.json.** { *** Companion; }
-keepclasseswithmembers class kotlinx.serialization.json.** {
    kotlinx.serialization.KSerializer serializer(...);
}

# Keep @Serializable classes in our package + their generated $$serializer classes.
# The navigation keys (Main/Settings/Login/Player) are serialized by Navigation3 for state saving.
-keep,includedescriptorclasses class com.nk.nktv.**$$serializer { *; }
-keepclassmembers class com.nk.nktv.** {
    *** Companion;
}
-keepclasseswithmembers class com.nk.nktv.** {
    kotlinx.serialization.KSerializer serializer(...);
}
-keep class com.nk.nktv.Main { *; }
-keep class com.nk.nktv.Settings { *; }
-keep class com.nk.nktv.Login { *; }
-keep class com.nk.nktv.Player { *; }

# Data classes used in manual JSON (org.json) parsing — keep names to be safe.
-keep class com.nk.nktv.data.Channel { *; }
-keep class com.nk.nktv.data.JioApiClient$AuthData { *; }
-keep class com.nk.nktv.data.JioApiClient$StreamData { *; }
-keep class com.nk.nktv.data.EpgProgram { *; }

# ── Libraries (Media3, Coil, DataStore, Navigation3) ──────────────────────────
# No package-wide -keep rules: each of these ships its own consumer ProGuard rules inside the AAR
# (Media3 keeps its reflectively-loaded extension renderers / DefaultDataSource lookups, DataStore
# keeps its protobuf-lite fields, Navigation3 needs nothing beyond our @Serializable NavKeys above).
# Blanket keeps here cost ~1.1 MB of APK for nothing.

# ── Release hygiene ───────────────────────────────────────────────────────────
# Drop verbose/debug logging from release builds (plan S13): nothing below warning level ships, so a
# stray Log.d/Log.v that prints a URL or header can never reach a user's logcat.
-assumenosideeffects class android.util.Log {
    public static int v(...);
    public static int d(...);
}
