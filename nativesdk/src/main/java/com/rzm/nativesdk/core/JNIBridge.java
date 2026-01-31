package com.rzm.nativesdk.core;

public class JNIBridge {
    static {
        try {
            System.loadLibrary("nativesdk");
        } catch (UnsatisfiedLinkError e) {
            throw new RuntimeException("加载Native SDK核心库失败：" + e.getMessage());
        }
    }

    public static native long newInstance(String className, Object javaObj);

    public static native byte[] callNativeMethod(long nativePtr, byte[] commonRequestBytes);

    public static native void releaseInstance(long nativePtr);
}