package dev.uplang.android;

public final class UpBridge {
    static {
        System.loadLibrary("upapp");
    }

    public static native String nativeInit();
    public static native String nativeRender();
    public static native String nativeDispatch(String action, String payload);
    public static native long nativeMemLive();
}
