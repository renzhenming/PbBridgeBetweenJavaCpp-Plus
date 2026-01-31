package com.rzm.nativesdk.core;

import android.util.Log;

import com.google.protobuf.MessageLite;
import com.rzm.nativesdk.proto.generated.CommonRequest;
import com.rzm.nativesdk.proto.generated.CommonResponse;

public class ProtobufUtils {
    private static final ProtobufUtils INSTANCE = new ProtobufUtils();

    private ProtobufUtils() {
    }

    public static ProtobufUtils getInstance() {
        return INSTANCE;
    }

    public CommonRequest buildCommonRequest(String methodName, MessageLite param) {
        CommonRequest.Builder builder = CommonRequest.newBuilder();
        builder.setMethodName(methodName);
        if (param != null) {
            builder.setParamData(param.toByteString());
        }
        return builder.build();
    }

    public CommonResponse parseCommonResponse(byte[] data) {
        try {
            return CommonResponse.parseFrom(data);
        } catch (Exception e) {
            Log.d("exception:", "e:" + e.getMessage());
        }
        return null;
    }
}