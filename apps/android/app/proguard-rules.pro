# Flutter registers plugins reflectively when the Android host uses an AAR.
-keep class io.flutter.plugins.GeneratedPluginRegistrant { *; }

# Retain the shared_preferences Android and legacy Pigeon channels in release builds.
-keep class io.flutter.plugins.sharedpreferences.** { *; }
