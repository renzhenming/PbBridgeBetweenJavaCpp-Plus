#ifndef OBJECT_A_H
#define OBJECT_A_H

#include "native_base.h"
#include "../proto/generated/business.pb.h"
#include <string>

class ObjectA : public NativeBase<int> {
public:
    ObjectA(JNIEnv* env, jobject javaObj) : NativeBase<int>(env, javaObj, 0) {}
    std::string callMethod(const std::string& requestBytes) override;

private:
    std::string calculate(const CalculateRequest& request);
    std::string doSomething(const DoSomethingRequest& request);
};

#endif // OBJECT_A_H