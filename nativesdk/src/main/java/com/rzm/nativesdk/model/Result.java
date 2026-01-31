package com.rzm.nativesdk.model;

import com.rzm.nativesdk.proto.generated.ErrorCode;

public class Result<T> {
    private ErrorCode code;
    private String msg;
    private String requestId;
    private T data;

    private Result(ErrorCode code, String msg, String requestId, T data) {
        this.code = code;
        this.msg = msg;
        this.requestId = requestId;
        this.data = data;
    }

    public static <T> Result<T> success(T data) {
        return new Result<>(ErrorCode.SUCCESS, "success", generateRequestId(), data);
    }

    public static <T> Result<T> fail(ErrorCode code, String msg) {
        return new Result<>(code, msg, generateRequestId(), null);
    }

    private static String generateRequestId() {
        return System.currentTimeMillis() + "_" + (int) (Math.random() * 1000);
    }

    // Getter
    public ErrorCode getCode() { return code; }
    public String getMsg() { return msg; }
    public String getRequestId() { return requestId; }
    public T getData() { return data; }
    public boolean isSuccess() { return code == ErrorCode.SUCCESS; }
}