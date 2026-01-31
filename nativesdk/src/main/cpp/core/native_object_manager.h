#ifndef NATIVE_OBJECT_MANAGER_H
#define NATIVE_OBJECT_MANAGER_H

#include <mutex>
#include <unordered_map>
#include <memory>
#include "inative_base.h"

class NativeObjectManager {
public:
    static NativeObjectManager& getInstance();
    NativeObjectManager(const NativeObjectManager&) = delete;
    NativeObjectManager& operator=(const NativeObjectManager&) = delete;

    jlong addObject(std::unique_ptr<INativeBase> obj);
    INativeBase* getObject(jlong ptrId);
    void removeObject(jlong ptrId);

private:
    NativeObjectManager() = default;
    ~NativeObjectManager() = default;

    std::mutex mutex_;
    std::unordered_map<jlong, std::unique_ptr<INativeBase>> objects_;
    jlong next_ptr_id_ = 1;
};

#endif // NATIVE_OBJECT_MANAGER_H