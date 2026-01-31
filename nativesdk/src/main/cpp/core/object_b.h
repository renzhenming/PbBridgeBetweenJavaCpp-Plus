#ifndef OBJECT_B_H
#define OBJECT_B_H

#include "native_base.h"
#include "../proto/generated/business.pb.h"
#include <string>

class ObjectB : public NativeBase<std::string> {
public:
    ObjectB(JNIEnv* env, jobject javaObj) : NativeBase<std::string>(env, javaObj, "ObjectB_Init") {}
    std::string callMethod(const std::string& requestBytes) override;

private:
    std::string getUserInfo(const GetUserInfoRequest& request);
    std::string checkPermission(const CheckPermissionRequest& request);
};

#endif // OBJECT_B_H