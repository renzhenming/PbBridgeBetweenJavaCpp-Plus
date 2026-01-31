package com.rzm.nativesdk;

import com.rzm.nativesdk.core.JNIBridge;
import com.rzm.nativesdk.core.ProtobufUtils;
import com.rzm.nativesdk.model.Result;
import com.rzm.nativesdk.proto.generated.CommonRequest;
import com.rzm.nativesdk.proto.generated.CommonResponse;
import com.rzm.nativesdk.proto.generated.ErrorCode;
import com.rzm.nativesdk.proto.generated.GetUserInfoRequest;
import com.rzm.nativesdk.proto.generated.UserInfo;

public class ObjectB implements AutoCloseable {
    private final ProtobufUtils protoUtils = ProtobufUtils.getInstance();
    private long nativePtr;

    public ObjectB() {
        this.nativePtr = JNIBridge.newInstance("ObjectB", this);
        if (nativePtr == 0) {
            throw new RuntimeException("创建ObjectB Native实例失败");
        }
    }

    public Result<UserInfo> getUserInfo(String userId) {
        try {
            GetUserInfoRequest request = GetUserInfoRequest.newBuilder()
                    .setUserId(userId)
                    .build();

            CommonRequest commonRequest = protoUtils.buildCommonRequest("getUserInfo", request);
            byte[] requestBytes = commonRequest.toByteArray();
            byte[] responseBytes = JNIBridge.callNativeMethod(nativePtr, requestBytes);

            CommonResponse commonResponse = protoUtils.parseCommonResponse(responseBytes);
            if (commonResponse.getError().getCode() != ErrorCode.SUCCESS) {
                return Result.fail(commonResponse.getError().getCode(), commonResponse.getError().getMsg());
            }
            UserInfo userInfo = UserInfo.parseFrom(commonResponse.getData().toByteArray());
            return Result.success(userInfo);
        } catch (Exception e) {
            return Result.fail(ErrorCode.BUSINESS_ERROR, "getUserInfo调用失败：" + e.getMessage());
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