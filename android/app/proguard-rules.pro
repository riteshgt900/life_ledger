# Flutter Wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# ML Kit Keep Rules
-keep class com.google.mlkit.** { *; }
-dontwarn com.google.mlkit.**

# Play Core Keep Rules
-keep class com.google.android.play.core.** { *; }
-dontwarn com.google.android.play.core.**
