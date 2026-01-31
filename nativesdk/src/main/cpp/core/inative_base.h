#ifndef INATIVE_BASE_H
#define INATIVE_BASE_H

#include <jni.h>
#include <string>
#include "../proto/generated/common.pb.h"

class INativeBase {
public:
    virtual ~INativeBase() = default;
    virtual std::string callMethod(const std::string& requestBytes) = 0;
    virtual void setJavaObj(JNIEnv* env, jobject javaObj) = 0;
};

#endif // INATIVE_BASE_H