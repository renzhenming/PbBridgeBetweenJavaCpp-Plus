# Add project specific ProGuard rules here.
# You can control the set of applied configuration files using the
# proguardFiles setting in build.gradle.
#
# For more details, see
#   http://developer.android.com/guide/developing/tools/proguard.html

# If your project uses WebView with JS, uncomment the following
# and specify the fully qualified class name to the JavaScript interface
# class:
#-keepclassmembers class fqcn.of.javascript.interface.for.webview {
#   public *;
#}

# Uncomment this to preserve the line number information for
# debugging stack traces.
#-keepattributes SourceFile,LineNumberTable

# If you keep the line number information, uncomment this to
# hide the original source file name.
#-renamesourcefileattribute SourceFile
# Protobuf相关混淆规则
-keep class com.rzm.nativesdk.proto.** { *; }
-keep class com.google.protobuf.** { *; }
-keepattributes Signature
-keepattributes *Annotation*

# SDK核心类不混淆
-keep class com.rzm.nativesdk.** { *; }

# 保留JNI方法
-keepclasseswithmembernames class * {
    native <methods>;
}

# 保留自动生成的PB解析方法
-keepclassmembers class * extends com.google.protobuf.MessageLite {
    public static <fields>;
    public static com.google.protobuf.Parser parser();
    public byte[] toByteArray();
    public static * parseFrom(byte[]);
}

# 避免泛型擦除导致的反序列化失败
-keepattributes Signature
-keep class * extends java.lang.Enum { *; }