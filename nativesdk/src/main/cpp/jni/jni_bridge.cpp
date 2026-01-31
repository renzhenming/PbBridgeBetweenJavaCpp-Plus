#include <jni.h>
#include <string>
#include "../core/native_object_manager.h"
#include "../core/object_a.h"
#include "../core/object_b.h"
#include "../core/inative_base.h"
#include "common.pb.h"

extern "C" JNIEXPORT jlong JNICALL
Java_com_rzm_nativesdk_core_JNIBridge_newInstance(
        JNIEnv *env,
        jclass clazz,
        jstring className,
        jobject javaObj) {

    if (className == nullptr) return 0;

    const char *cClassName = env->GetStringUTFChars(className, nullptr);
    std::string classNameStr(cClassName);
    env->ReleaseStringUTFChars(className, cClassName);

    std::unique_ptr<INativeBase> nativeObj;
    if (classNameStr == "ObjectA") {
        nativeObj = std::unique_ptr<ObjectA>(new ObjectA(env, javaObj));
    } else if (classNameStr == "ObjectB") {
        nativeObj = std::unique_ptr<ObjectB>(new ObjectB(env, javaObj));
    } else {
        return 0;
    }

    return NativeObjectManager::getInstance().addObject(std::move(nativeObj));
}

extern "C" JNIEXPORT jbyteArray JNICALL
Java_com_rzm_nativesdk_core_JNIBridge_callNativeMethod(
        JNIEnv *env,
        jclass clazz,
        jlong nativePtr,
        jbyteArray requestBytes) {

    if (nativePtr == 0 || requestBytes == nullptr) {
        CommonResponse response;
        auto *error = response.mutable_error();
        error->set_code(PARAM_ERROR);
        error->set_msg("nativePtr为空或requestBytes为空");
        error->set_request_id(std::to_string(time(nullptr)) + "_" + std::to_string(rand() % 1000));
        std::string responseStr = response.SerializeAsString();
        jbyteArray result = env->NewByteArray(responseStr.size());
        env->SetByteArrayRegion(result, 0, responseStr.size(), (jbyte *) responseStr.data());
        return result;
    }

    INativeBase *nativeObj = NativeObjectManager::getInstance().getObject(nativePtr);
    if (nativeObj == nullptr) {
        CommonResponse response;
        auto *error = response.mutable_error();
        error->set_code(NATIVE_INSTANCE_ERROR);
        error->set_msg("Native对象不存在或已释放");
        error->set_request_id(std::to_string(time(nullptr)) + "_" + std::to_string(rand() % 1000));
        std::string responseStr = response.SerializeAsString();
        jbyteArray result = env->NewByteArray(responseStr.size());
        env->SetByteArrayRegion(result, 0, responseStr.size(), (jbyte *) responseStr.data());
        return result;
    }

    jbyte *requestData = env->GetByteArrayElements(requestBytes, nullptr);
    jsize requestLen = env->GetArrayLength(requestBytes);
    std::string requestStr((char *) requestData, requestLen);
    env->ReleaseByteArrayElements(requestBytes, requestData, JNI_ABORT);

    std::string responseStr = nativeObj->callMethod(requestStr);

    jbyteArray result = env->NewByteArray(responseStr.size());
    env->SetByteArrayRegion(result, 0, responseStr.size(), (jbyte *) responseStr.data());
    return result;
}

extern "C" JNIEXPORT void JNICALL
Java_com_rzm_nativesdk_core_JNIBridge_releaseInstance(
        JNIEnv *env,
        jclass clazz,
        jlong nativePtr) {

    if (nativePtr != 0) {
        NativeObjectManager::getInstance().removeObject(nativePtr);
    }
}