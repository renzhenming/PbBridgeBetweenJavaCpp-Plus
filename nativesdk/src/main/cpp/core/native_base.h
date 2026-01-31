#ifndef NATIVE_BASE_H
#define NATIVE_BASE_H

#include "inative_base.h"
#include <jni.h>
#include <string>
#include "../proto/generated/common.pb.h"

template <typename T>
class NativeBase : public INativeBase {
public:
    NativeBase(JNIEnv* env, jobject javaObj, T initData)
            : env_(env), java_obj_(nullptr), init_data_(initData) {
        if (javaObj != nullptr) {
            java_obj_ = env_->NewGlobalRef(javaObj);
        }
    }

    ~NativeBase() override {
        if (env_ != nullptr && java_obj_ != nullptr) {
            env_->DeleteGlobalRef(java_obj_);
            java_obj_ = nullptr;
        }
    }

    void setJavaObj(JNIEnv* env, jobject javaObj) override {
        if (java_obj_ != nullptr) {
            env->DeleteGlobalRef(java_obj_);
        }
        java_obj_ = env->NewGlobalRef(java_obj_);
        env_ = env;
    }

protected:
    JNIEnv* env_;
    jobject java_obj_;
    T init_data_;

    std::string buildErrorResponse(ErrorCode code, const std::string& msg) {
        CommonResponse response;
        auto* error = response.mutable_error();
        error->set_code(code);
        error->set_msg(msg);
        error->set_request_id(std::to_string(time(nullptr)) + "_" + std::to_string(rand() % 1000));
        return response.SerializeAsString();
    }

private:
    NativeBase(const NativeBase&) = delete;
    NativeBase& operator=(const NativeBase&) = delete;
};

#endif // NATIVE_BASE_H