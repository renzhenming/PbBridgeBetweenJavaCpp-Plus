package com.rzm.nativesdk;

import com.rzm.nativesdk.core.JNIBridge;
import com.rzm.nativesdk.core.ProtobufUtils;
import com.rzm.nativesdk.model.Result;
import com.rzm.nativesdk.proto.generated.CalculateRequest;
import com.rzm.nativesdk.proto.generated.CalculateResponse;
import com.rzm.nativesdk.proto.generated.CommonRequest;
import com.rzm.nativesdk.proto.generated.CommonResponse;
import com.rzm.nativesdk.proto.generated.ErrorCode;

public class ObjectA implements AutoCloseable {
    private long nativePtr;

    public ObjectA() {
        this.nativePtr = JNIBridge.newInstance("ObjectA", this);
        if (nativePtr == 0) {
            throw new RuntimeException("创建ObjectA Native实例失败");
        }
    }

    public Result<Integer> calculate(int a, int b, boolean isAdd) {
        try {
            CalculateRequest request = CalculateRequest.newBuilder()
                    .setA(a)
                    .setB(b)
                    .setIsAdd(isAdd)
                    .build();

            CommonRequest commonRequest = ProtobufUtils.getInstance().buildCommonRequest("calculate", request);
            byte[] responseBytes = JNIBridge.callNativeMethod(nativePtr, commonRequest.toByteArray());
            CommonResponse commonResponse = ProtobufUtils.getInstance().parseCommonResponse(responseBytes);
            if (commonResponse.getError().getCode() != ErrorCode.SUCCESS) {
                return Result.fail(commonResponse.getError().getCode(), commonResponse.getError().getMsg());
            }
            CalculateResponse response = CalculateResponse.parseFrom(commonResponse.getData().toByteArray());
            return Result.success(response.getResult());
        } catch (Exception e) {
            return Result.fail(ErrorCode.BUSINESS_ERROR, "calculate调用失败：" + e.getMessage());
        }
    }

    @Override
    public void close() {
        if (nativePtr != 0) {
            JNIBridge.releaseInstance(nativePtr);
            nativePtr = 0;
        }
    }

    @Override
    protected void finalize() throws Throwable {
        close();
        super.finalize();
    }
}