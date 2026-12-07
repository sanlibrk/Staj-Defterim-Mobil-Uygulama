# Vosk dynamically binds its native symbols via JNA, which uses field names
# and Java class identities at runtime.
-keep class org.vosk.** { *; }
-keep class com.sun.jna.** { *; }
-keepclasseswithmembernames,includedescriptorclasses class * {
    native <methods>;
}
